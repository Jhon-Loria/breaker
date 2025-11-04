import 'package:flutter/material.dart';

import '../services/score_service.dart';
import 'leaderboard.dart';
import 'score_card.dart';

class ScoresScreen extends StatefulWidget {
  final ScoreService? scoreService;
  final ValueNotifier<int> currentScore;

  const ScoresScreen({
    super.key,
    required this.scoreService,
    required this.currentScore,
  });

  @override
  State<ScoresScreen> createState() => _ScoresScreenState();
}

class _ScoresScreenState extends State<ScoresScreen> {
  List<GameScore> topScores = [];
  bool isLoadingScores = true;

  @override
  void initState() {
    super.initState();
    _loadTopScores();
  }

  void _loadTopScores() async {
    if (widget.scoreService == null) {
      setState(() {
        isLoadingScores = false;
        topScores = [];
      });
      return;
    }

    setState(() {
      isLoadingScores = true;
    });

    try {
      final scores = await widget.scoreService!.getTopScores();
      if (mounted) {
        setState(() {
          topScores = scores;
          isLoadingScores = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoadingScores = false;
          topScores = [];
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xffa9d6e5), Color(0xfff2e8cf)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header con botón de volver
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Color(0xff184e77)),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Text(
                        'TOP 5 SCORES',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: const Color(0xff184e77),
                              fontWeight: FontWeight.bold,
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Color(0xff184e77)),
                      onPressed: _loadTopScores,
                    ),
                  ],
                ),
              ),
              
              // Score actual
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: ScoreCard(score: widget.currentScore),
              ),
              
              const SizedBox(height: 24),
              
              // Leaderboard
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: isLoadingScores
                      ? const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xff184e77)),
                          ),
                        )
                      : topScores.isEmpty
                          ? Center(
                              child: Text(
                                'No hay scores aún.\n¡Sé el primero!',
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: const Color(0xff184e77),
                                    ),
                                textAlign: TextAlign.center,
                              ),
                            )
                          : SingleChildScrollView(
                              child: Leaderboard(scores: topScores),
                            ),
                ),
              ),
              
              // Botón para volver al juego
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('VOLVER AL JUEGO'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff184e77),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    textStyle: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

