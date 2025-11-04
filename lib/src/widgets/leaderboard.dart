import 'package:flutter/material.dart';

import '../services/score_service.dart';

class Leaderboard extends StatelessWidget {
  final List<GameScore> scores;

  const Leaderboard({super.key, required this.scores});

  @override
  Widget build(BuildContext context) {
    if (scores.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'No hay scores aún',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xff184e77),
              ),
          textAlign: TextAlign.center,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xff184e77),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'TOP 5 SCORES',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xff184e77),
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ...scores.asMap().entries.map((entry) {
            final index = entry.key;
            final score = entry.value;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: _getRankColor(index),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        score.playerName.toUpperCase(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: const Color(0xff184e77),
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  Text(
                    '${score.score}',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: const Color(0xff184e77),
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Color _getRankColor(int index) {
    switch (index) {
      case 0:
        return Colors.amber.shade700; // Oro
      case 1:
        return Colors.grey.shade400; // Plata
      case 2:
        return Colors.brown.shade400; // Bronce
      default:
        return const Color(0xff184e77);
    }
  }
}

