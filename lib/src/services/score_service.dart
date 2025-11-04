import 'package:supabase_flutter/supabase_flutter.dart';

class GameScore {
  final String id;
  final String playerName;
  final int score;
  final DateTime createdAt;

  GameScore({
    required this.id,
    required this.playerName,
    required this.score,
    required this.createdAt,
  });

  factory GameScore.fromJson(Map<String, dynamic> json) {
    return GameScore(
      id: json['id'] as String,
      playerName: json['player_name'] as String,
      score: json['score'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

class ScoreService {
  final SupabaseClient _supabase;

  ScoreService(this._supabase);

  // Método para probar la conexión con Supabase
  Future<bool> testConnection() async {
    try {
      print('=== PROBANDO CONEXIÓN CON SUPABASE ===');
      
      // Intentar hacer una consulta simple - solo contar registros
      final response = await _supabase
          .from('game_scores')
          .select('id')
          .limit(1);
      
      print('✅ Conexión exitosa con Supabase');
      print('   Respuesta: ${response.length} registros encontrados');
      return true;
    } catch (e) {
      print('❌ ERROR en conexión con Supabase:');
      print('   Error: $e');
      print('   Tipo: ${e.runtimeType}');
      
      // Verificar si es error de API key
      final errorStr = e.toString().toLowerCase();
      if (errorStr.contains('invalid api key') || 
          errorStr.contains('401') ||
          errorStr.contains('unauthorized') ||
          errorStr.contains('jwt') ||
          errorStr.contains('api key')) {
        print('');
        print('🔴 PROBLEMA: API Key inválida');
        print('   Solución:');
        print('   1. Ve a Supabase → Settings → API');
        print('   2. Copia la "anon public" key actual');
        print('   3. Actualiza la key en lib/main.dart');
      } else if (errorStr.contains('permission denied') || 
                 errorStr.contains('row-level security') ||
                 errorStr.contains('rls')) {
        print('');
        print('🔴 PROBLEMA: Permisos RLS denegados');
        print('   Solución: Ejecuta el script SOLUCION_FINAL_RLS.sql en Supabase');
      } else if (errorStr.contains('relation') && errorStr.contains('does not exist')) {
        print('');
        print('🔴 PROBLEMA: La tabla game_scores no existe');
        print('   Solución: Ejecuta el script SQL para crear la tabla en Supabase');
      }
      
      // NO retornar false aquí - dejar que se intente guardar de todas formas
      print('⚠️ Continuando de todas formas - se intentará guardar scores');
      return false; // Retornar false pero no bloquear el guardado
    }
  }

  // Obtener el top 5 de scores
  Future<List<GameScore>> getTopScores() async {
    try {
      print('Consultando top scores desde Supabase...');
      final response = await _supabase
          .from('game_scores')
          .select()
          .order('score', ascending: false)
          .order('created_at', ascending: true)
          .limit(5);

      print('Respuesta de Supabase: ${response.length} registros');
      
      if (response.isEmpty) {
        print('No hay scores en la base de datos');
        return [];
      }
      
      final scores = (response as List)
          .map((json) {
            print('Procesando score: ${json['player_name']} - ${json['score']}');
            return GameScore.fromJson(json);
          })
          .toList();
      
      print('Top scores procesados: ${scores.length}');
      return scores;
    } catch (e, stackTrace) {
      print('ERROR al obtener top scores: $e');
      print('Stack trace: $stackTrace');
      return [];
    }
  }

  // Obtener el score mínimo del top 5
  Future<int> getMinTopScore() async {
    try {
      final topScores = await getTopScores();
      if (topScores.isEmpty) {
        return 0;
      }
      // Si hay menos de 5 scores, cualquier score mayor a 0 es válido
      if (topScores.length < 5) {
        return 0;
      }
      // Retornar el score más bajo del top 5
      return topScores.last.score;
    } catch (e) {
      print('Error al obtener score mínimo: $e');
      return 0;
    }
  }

  // Verificar si un score puede entrar en el top 5
  Future<bool> canEnterTop5(int score) async {
    try {
      print('=== VERIFICANDO SI PUEDE ENTRAR AL TOP 5 ===');
      print('Score a verificar: $score');
      
      final topScores = await getTopScores();
      print('Top scores actuales: ${topScores.length}');
      
      // Si hay menos de 5 scores, cualquier score mayor a 0 puede entrar
      if (topScores.length < 5) {
        final canEnter = score > 0;
        print('Hay menos de 5 scores, puede entrar: $canEnter');
        return canEnter;
      }
      
      // Si hay 5 scores, verificar si el nuevo score es mayor al mínimo
      final minTopScore = topScores.last.score;
      print('Score mínimo del Top 5: $minTopScore');
      print('Score actual: $score');
      final canEnter = score > minTopScore;
      print('¿Puede entrar? $canEnter (debe ser mayor que $minTopScore)');
      return canEnter;
    } catch (e, stackTrace) {
      print('ERROR en canEnterTop5: $e');
      print('Stack trace: $stackTrace');
      // Si hay error, permitir que entre (fallback) solo si score > 0
      return score > 0;
    }
  }

  // Agregar un nuevo score - VERSIÓN SIMPLIFICADA Y CORREGIDA
  // Retorna un Map con success: bool y message: String para mostrar en la UI
  Future<Map<String, dynamic>> addScoreWithMessage(String playerName, int score) async {
    try {
      print('=== GUARDANDO SCORE EN SUPABASE ===');
      print('Nombre: $playerName');
      print('Score: $score');
      
      // Validar datos básicos
      final trimmedName = playerName.trim();
      
      if (trimmedName.isEmpty) {
        return {'success': false, 'message': 'El nombre no puede estar vacío'};
      }
      
      // Rechazar nombres de prueba comunes
      final lowerName = trimmedName.toLowerCase();
      if (lowerName == 'test' || 
          lowerName == 'prueba' || 
          lowerName == 'demo' ||
          lowerName.startsWith('test ') ||
          lowerName.startsWith('prueba ')) {
        return {'success': false, 'message': 'No se pueden usar nombres de prueba. Por favor ingresa tu nombre real.'};
      }
      
      if (score <= 0) {
        return {'success': false, 'message': 'El score debe ser mayor a 0'};
      }
      
      // Intentar obtener el top 5 (puede fallar, pero continuamos)
      List<GameScore> topScores = [];
      try {
        topScores = await getTopScores();
        print('Top scores actuales: ${topScores.length}');
      } catch (e) {
        print('⚠️ No se pudo obtener top scores, pero continuamos: $e');
      }

      // Si hay 5 scores, verificar si el nuevo score es mayor al mínimo
      if (topScores.length >= 5) {
        final minTopScore = topScores.last.score;
        print('Score mínimo del Top 5: $minTopScore');
        
        if (score <= minTopScore) {
          return {'success': false, 'message': 'Tu score ($score) no es mayor al mínimo del Top 5 ($minTopScore)'};
        }
        
        // Eliminar el score más bajo antes de agregar el nuevo
        try {
          final scoreToDelete = topScores.last;
          print('Eliminando score más bajo: ${scoreToDelete.playerName} - ${scoreToDelete.score}');
          await _supabase
              .from('game_scores')
              .delete()
              .eq('id', scoreToDelete.id);
          print('✅ Score eliminado');
        } catch (deleteError) {
          print('⚠️ Error al eliminar score (continuamos): $deleteError');
        }
      }

      // INSERTAR EL NUEVO SCORE - INTENTO DIRECTO
      print('📤 Insertando score en Supabase...');
      print('   Tabla: game_scores');
      print('   Datos: {player_name: "$trimmedName", score: $score}');
      
      try {
        // Intentar insertar directamente sin select primero
        await _supabase
            .from('game_scores')
            .insert({
              'player_name': trimmedName,
              'score': score,
            });
        
        print('✅ Insert ejecutado');
        
        // Ahora hacer select para verificar
        await Future.delayed(const Duration(milliseconds: 200));
        final verifyResponse = await _supabase
            .from('game_scores')
            .select()
            .eq('player_name', trimmedName)
            .eq('score', score)
            .order('created_at', ascending: false)
            .limit(1);
        
        if (verifyResponse.isNotEmpty) {
          print('✅ Score verificado en Supabase');
          print('   ID: ${verifyResponse[0]['id']}');
          return {'success': true, 'message': 'Score guardado exitosamente'};
        } else {
          print('⚠️ Score insertado pero no se encontró al verificar');
          return {'success': true, 'message': 'Score guardado (verificación pendiente)'};
        }
      } catch (insertError) {
        print('❌ ERROR AL INSERTAR:');
        print('   Tipo: ${insertError.runtimeType}');
        print('   Error completo: $insertError');
        
        // Intentar extraer el mensaje de error
        String errorStr = insertError.toString();
        String errorMessage = 'Error desconocido al guardar';
        
        // Verificar tipos específicos de error
        if (errorStr.toLowerCase().contains('permission denied') || 
            errorStr.toLowerCase().contains('row-level security') ||
            errorStr.toLowerCase().contains('rls') ||
            errorStr.toLowerCase().contains('new row violates')) {
          errorMessage = 'Error: Permisos RLS denegados. Ejecuta el script SOLUCION_FINAL_RLS.sql en Supabase';
        } else if (errorStr.toLowerCase().contains('network') || 
                   errorStr.toLowerCase().contains('connection') ||
                   errorStr.toLowerCase().contains('timeout')) {
          errorMessage = 'Error: Problema de conexión con Supabase. Verifica tu internet';
        } else if (errorStr.toLowerCase().contains('column') && 
                   errorStr.toLowerCase().contains('does not exist')) {
          errorMessage = 'Error: La tabla no tiene las columnas correctas';
        } else {
          errorMessage = 'Error: $errorStr';
        }
        
        return {'success': false, 'message': errorMessage};
      }
    } catch (e, stackTrace) {
      print('❌ ERROR CRÍTICO:');
      print('Error: $e');
      print('Stack: $stackTrace');
      return {'success': false, 'message': 'Error crítico: ${e.toString()}'};
    }
  }

  // Método original mantenido para compatibilidad
  Future<bool> addScore(String playerName, int score) async {
    final result = await addScoreWithMessage(playerName, score);
    return result['success'] as bool;
  }

  // Método para eliminar registros de prueba (test)
  Future<void> deleteTestScores() async {
    try {
      print('=== ELIMINANDO REGISTROS DE PRUEBA ===');
      await _supabase
          .from('game_scores')
          .delete()
          .ilike('player_name', 'test%');
      
      print('✅ Registros de prueba eliminados');
    } catch (e) {
      print('⚠️ Error al eliminar registros de prueba: $e');
    }
  }

  // Método para limpiar todos los scores (útil para desarrollo)
  Future<void> deleteAllScores() async {
    try {
      print('=== ELIMINANDO TODOS LOS SCORES ===');
      await _supabase
          .from('game_scores')
          .delete()
          .neq('id', '00000000-0000-0000-0000-000000000000'); // Eliminar todos
      
      print('✅ Todos los scores eliminados');
    } catch (e) {
      print('⚠️ Error al eliminar scores: $e');
    }
  }
}

