import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../models/kingdom_quiz_model.dart';
import 'kingdom_quiz_screen.dart';
import '../../models/difficulty_model.dart';
import '../../components/common/difficulty_picker.dart';

class KingdomSelectionScreen extends StatelessWidget {
  const KingdomSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Kingdom Quiz')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Choose a kingdom',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text(
                'Discover the people and places behind Sri Lanka’s royal history.',
              ),
              const SizedBox(height: 12),
              const Text(
                '5 questions • No timer • Up to 100 XP',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),
              for (final kingdom in <Kingdom?>[...Kingdom.values, null])
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(20),
                      leading: Icon(
                        kingdom == null ? Icons.public : Icons.castle_outlined,
                        color: AppColors.primary,
                      ),
                      title: Text(
                        kingdom?.label ?? 'All Kingdoms',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          kingdom?.description ??
                              'A mixed challenge across all three kingdoms',
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        final difficulty = gameDifficulty(
                          context,
                          GameMode.kingdomQuiz,
                        );
                        await Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => KingdomQuizScreen(
                              kingdom: kingdom,
                              difficulty: difficulty,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              const Text(
                'Earn a kingdom’s Scholar badge with a perfect score in its quiz.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
