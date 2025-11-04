import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../brick_breaker.dart';
import '../config.dart';
import '../services/score_service.dart';
import 'name_dialog.dart';
import 'overlay_screen.dart';
import 'score_card.dart';
import 'scores_screen.dart';

class GameApp extends StatefulWidget {                          // Modify this line
  const GameApp({super.key});

  @override                                                     // Add from here...
  State<GameApp> createState() => _GameAppState();
}

class _GameAppState extends State<GameApp> {
  late final BrickBreaker game;
  ScoreService? scoreService;
  List<GameScore> topScores = [];
  bool isLoadingScores = true;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    game = BrickBreaker();
    _initializeSupabase();
    _setupScoreListener();
  }

  void _initializeSupabase() async {
    try {
      print('=== INICIALIZANDO SUPABASE ===');
      
      // Verificar que Supabase esté inicializado
      try {
        final client = Supabase.instance.client;
        print('✅ Cliente de Supabase obtenido');
        scoreService = ScoreService(client);
        print('✅ ScoreService creado');
      } catch (e) {
        print('❌ Error al obtener cliente de Supabase: $e');
        print('⚠️ Intentando continuar de todas formas...');
        // Intentar de todas formas
        scoreService = ScoreService(Supabase.instance.client);
      }
      
      // Probar la conexión (pero no fallar si hay error, solo advertir)
      try {
        final testConnection = await scoreService!.testConnection();
        if (testConnection) {
          print('✅ Conexión con Supabase exitosa');
          
          // Eliminar registros de prueba (test) al iniciar
          try {
            await scoreService!.deleteTestScores();
          } catch (e) {
            print('⚠️ No se pudieron eliminar registros de prueba: $e');
          }
          
          _loadTopScores();
        } else {
          print('⚠️ La conexión con Supabase falló, pero se intentará guardar scores de todas formas');
          // NO establecer scoreService = null, dejar que intente guardar
        }
      } catch (e) {
        print('⚠️ Error al probar conexión: $e');
        print('⚠️ Se intentará guardar scores de todas formas');
        // NO establecer scoreService = null
      }
    } catch (e, stackTrace) {
      print('❌ Error crítico al inicializar ScoreService: $e');
      print('Stack trace: $stackTrace');
      // Intentar crear ScoreService de todas formas
      try {
        scoreService = ScoreService(Supabase.instance.client);
        print('✅ ScoreService creado después del error');
      } catch (e2) {
        print('❌ No se pudo crear ScoreService: $e2');
        scoreService = null;
      }
    }
  }

  void _loadTopScores() async {
    if (!mounted || scoreService == null) {
      print('No se puede cargar scores: mounted=$mounted, scoreService=${scoreService != null}');
      return;
    }
    
    print('=== CARGANDO TOP SCORES ===');
    setState(() {
      isLoadingScores = true;
    });
    
    try {
      final scores = await scoreService!.getTopScores();
      print('Scores obtenidos: ${scores.length}');
      for (var i = 0; i < scores.length; i++) {
        print('  ${i + 1}. ${scores[i].playerName} - ${scores[i].score}');
      }
      
      if (mounted) {
        setState(() {
          topScores = scores;
          isLoadingScores = false;
        });
        print('Top scores actualizados en la UI');
      }
    } catch (e, stackTrace) {
      print('ERROR al cargar scores: $e');
      print('Stack trace: $stackTrace');
      if (mounted) {
        setState(() {
          isLoadingScores = false;
          topScores = []; // Limpiar en caso de error
        });
      }
    }
  }

  void _setupScoreListener() {
    game.shouldCheckScore.addListener(() {
      if (game.shouldCheckScore.value) {
        // Esperar un momento para que el overlay se muestre antes de mostrar el diálogo
        WidgetsBinding.instance.addPostFrameCallback((_) {
          // Esperar más tiempo para asegurar que el overlay esté completamente visible
          Future.delayed(const Duration(milliseconds: 1000), () {
            _checkAndSaveScore();
          });
        });
        game.shouldCheckScore.value = false;
      }
    });
  }

  Future<void> _checkAndSaveScore() async {
    if (!mounted) {
      print('Widget no está montado');
      return;
    }
    
    try {
      final currentScore = game.score.value;
      print('=== VERIFICANDO SCORE ===');
      print('Score actual: $currentScore');
      
      if (currentScore == 0) {
        print('Score es 0, no se muestra diálogo');
        return;
      }

      // SIEMPRE mostrar el diálogo si hay un score > 0
      // Luego verificaremos si puede entrar al top 5 antes de guardar
      print('✅ Mostrando diálogo para score: $currentScore');
      
      // Esperar un momento adicional para asegurar que el contexto esté listo
      await Future.delayed(const Duration(milliseconds: 800));
      
      if (!mounted) {
        print('Widget desmontado antes de mostrar diálogo');
        return;
      }
      
      // Usar el Navigator key para mostrar el diálogo
      final navigator = _navigatorKey.currentState;
      if (navigator == null || _navigatorKey.currentContext == null) {
        print('❌ Navigator no está disponible');
        // Intentar de nuevo después de un momento
        await Future.delayed(const Duration(milliseconds: 500));
        if (_navigatorKey.currentContext != null) {
          print('✅ Navigator disponible después del retry');
        } else {
          print('❌ Navigator sigue sin estar disponible');
          return;
        }
      }
      
      print('✅ Mostrando diálogo...');
      // Mostrar diálogo para pedir nombre - usar useRootNavigator para que aparezca sobre todo
      final name = await showDialog<String>(
        context: _navigatorKey.currentContext!,
        barrierDismissible: false,
        useRootNavigator: true,
        builder: (dialogContext) => NameDialog(score: currentScore),
      );

      if (name == null || name.isEmpty) {
        print('Nombre no ingresado o cancelado');
        return;
      }
      
      if (!mounted) {
        print('Widget desmontado después del diálogo');
        return;
      }

      // Intentar crear ScoreService si no existe
      if (scoreService == null) {
        print('⚠️ ScoreService es null, intentando crear...');
        try {
          scoreService = ScoreService(Supabase.instance.client);
          print('✅ ScoreService creado exitosamente');
        } catch (e) {
          print('❌ No se pudo crear ScoreService: $e');
          if (mounted && _navigatorKey.currentContext != null) {
            ScaffoldMessenger.of(_navigatorKey.currentContext!).showSnackBar(
              SnackBar(
                content: Text('❌ Error: No se pudo conectar con Supabase. Error: $e'),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 8),
              ),
            );
          }
          return;
        }
      }

      // Verificar si puede entrar al top 5 antes de guardar
      print('Verificando si puede entrar al Top 5...');
      final canEnter = await scoreService!.canEnterTop5(currentScore);
      print('¿Puede entrar al Top 5? $canEnter');
      
      if (!canEnter) {
        print('Score no es lo suficientemente alto para entrar al Top 5');
        if (mounted && _navigatorKey.currentContext != null) {
          ScaffoldMessenger.of(_navigatorKey.currentContext!).showSnackBar(
            SnackBar(
              content: Text('Tu score ($currentScore) no es lo suficientemente alto para entrar al Top 5.'),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 4),
            ),
          );
        }
        return;
      }

      // Guardar el score
      print('✅ Guardando score: $name - $currentScore');
      
      // Mostrar loading mientras guarda
      if (mounted && _navigatorKey.currentContext != null) {
        ScaffoldMessenger.of(_navigatorKey.currentContext!).showSnackBar(
          const SnackBar(
            content: Text('Guardando score...'),
            duration: Duration(seconds: 1),
          ),
        );
      }
      
      final result = await scoreService!.addScoreWithMessage(name, currentScore);
      final success = result['success'] as bool;
      final message = result['message'] as String;
      
      if (success) {
        print('✅ Score guardado exitosamente');
        if (mounted && _navigatorKey.currentContext != null) {
          ScaffoldMessenger.of(_navigatorKey.currentContext!).showSnackBar(
            SnackBar(
              content: Text('¡Score guardado! $name: $currentScore'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
        }
        // Esperar un momento antes de recargar para asegurar que Supabase procese el insert
        await Future.delayed(const Duration(milliseconds: 500));
        _loadTopScores(); // Recargar top scores para mostrar el nuevo score
      } else {
        print('❌ Error al guardar: $message');
        if (mounted && _navigatorKey.currentContext != null) {
          ScaffoldMessenger.of(_navigatorKey.currentContext!).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 8),
              action: SnackBarAction(
                label: 'OK',
                textColor: Colors.white,
                onPressed: () {},
              ),
            ),
          );
        }
      }
    } catch (e, stackTrace) {
      print('❌ Error al verificar y guardar score: $e');
      print('Stack trace: $stackTrace');
      if (mounted && _navigatorKey.currentContext != null) {
        ScaffoldMessenger.of(_navigatorKey.currentContext!).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
      theme: ThemeData(
        textTheme: GoogleFonts.pressStart2pTextTheme().apply(
          bodyColor: const Color(0xff184e77),
          displayColor: const Color(0xff184e77),
        ),
      ),
      home: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xffa9d6e5), Color(0xfff2e8cf)],
            ),
          ),
          child: LayoutBuilder(
                builder: (context, constraints) {
                  // En pantallas pequeñas, usar columna, en grandes usar fila
                  final isMobile = constraints.maxWidth < 800;
                  
                  // Obtener el tamaño de la pantalla
                  final screenWidth = constraints.maxWidth;
                  final screenHeight = constraints.maxHeight;
                  
                  // Calcular el tamaño del juego para que ocupe toda la pantalla
                  final aspectRatio = gameWidth / gameHeight;
                  double gameDisplayWidth;
                  double gameDisplayHeight;
                  
                  if (screenWidth / screenHeight > aspectRatio) {
                    // La pantalla es más ancha, ajustar por altura
                    gameDisplayHeight = screenHeight;
                    gameDisplayWidth = gameDisplayHeight * aspectRatio;
                  } else {
                    // La pantalla es más alta, ajustar por ancho
                    gameDisplayWidth = screenWidth;
                    gameDisplayHeight = gameDisplayWidth / aspectRatio;
                  }
                  
                  if (isMobile) {
                    return Stack(
                      children: [
                        // Juego ocupando toda la pantalla
                        Positioned.fill(
                          child: FittedBox(
                            fit: BoxFit.cover,
                            child: SizedBox(
                              width: gameWidth,
                              height: gameHeight,
                              child: GameWidget(
                                game: game,
                                overlayBuilderMap: {
                                  PlayState.welcome.name: (context, game) =>
                                      const OverlayScreen(
                                        title: 'TAP TO PLAY',
                                        subtitle: 'Use arrow keys or swipe',
                                      ),
                                  PlayState.gameOver.name: (context, game) =>
                                      const OverlayScreen(
                                        title: 'G A M E   O V E R',
                                        subtitle: 'Tap to Play Again',
                                      ),
                                  PlayState.won.name: (context, game) =>
                                      const OverlayScreen(
                                        title: 'Y O U   W O N ! ! !',
                                        subtitle: 'Tap to Play Again',
                                      ),
                                },
                              ),
                            ),
                          ),
                        ),
                        // Score actual justo antes de los ladrillos
                        Positioned(
                          top: 60,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: ScoreCard(score: game.score),
                          ),
                        ),
                        // Botón flotante para ver scores
                        Positioned(
                          top: 8,
                          right: 8,
                          child: FloatingActionButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ScoresScreen(
                                    scoreService: scoreService,
                                    currentScore: game.score,
                                  ),
                                ),
                              ).then((_) {
                                // Recargar scores cuando vuelvas de la pantalla de scores
                                _loadTopScores();
                              });
                            },
                            backgroundColor: const Color(0xff184e77),
                            child: const Icon(Icons.leaderboard, color: Colors.white),
                            mini: true,
                          ),
                        ),
                      ],
                    );
                  } else {
                    return Stack(
                      children: [
                        // Juego ocupando toda la pantalla
                        Positioned.fill(
                          child: FittedBox(
                            fit: BoxFit.cover,
                            child: SizedBox(
                              width: gameWidth,
                              height: gameHeight,
                              child: GameWidget(
                                game: game,
                                overlayBuilderMap: {
                                  PlayState.welcome.name: (context, game) =>
                                      const OverlayScreen(
                                        title: 'TAP TO PLAY',
                                        subtitle: 'Use arrow keys or swipe',
                                      ),
                                  PlayState.gameOver.name: (context, game) =>
                                      const OverlayScreen(
                                        title: 'G A M E   O V E R',
                                        subtitle: 'Tap to Play Again',
                                      ),
                                  PlayState.won.name: (context, game) =>
                                      const OverlayScreen(
                                        title: 'Y O U   W O N ! ! !',
                                        subtitle: 'Tap to Play Again',
                                      ),
                                },
                              ),
                            ),
                          ),
                        ),
                        // Score actual justo antes de los ladrillos
                        Positioned(
                          top: 80,
                          left: 16,
                          child: ScoreCard(score: game.score),
                        ),
                        // Botón flotante para ver scores
                        Positioned(
                          top: 16,
                          right: 16,
                          child: FloatingActionButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ScoresScreen(
                                    scoreService: scoreService,
                                    currentScore: game.score,
                                  ),
                                ),
                              ).then((_) {
                                // Recargar scores cuando vuelvas de la pantalla de scores
                                _loadTopScores();
                              });
                            },
                            backgroundColor: const Color(0xff184e77),
                            child: const Icon(Icons.leaderboard, color: Colors.white),
                          ),
                        ),
                      ],
                    );
                  }
                },
              ),
        ),
      ),
    );
  }
}