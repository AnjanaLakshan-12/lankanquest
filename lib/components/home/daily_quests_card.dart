import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../common/quest_ui.dart';
import '../common/celebration_overlay.dart';
import '../../models/quest_model.dart';
import '../../services/quest_service.dart';
import '../../state/auth_provider.dart';

class DailyQuestsCard extends StatefulWidget {
  const DailyQuestsCard({super.key});
  @override
  State<DailyQuestsCard> createState() => _DailyQuestsCardState();
}

class _DailyQuestsCardState extends State<DailyQuestsCard> {
  final _service = QuestService();
  bool _expanded = false;
  String? _claiming;
  Future<void> _claim(DailyQuest quest) async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null || _claiming != null) return;
    setState(() => _claiming = quest.id);
    try {
      final xp = await _service.claimReward(questId: quest.id, userId: user.id);
      if (!mounted) return;
      setState(() {});
      if (xp > 0) {
        CelebrationOverlay.show(
          context,
          title: 'Quest complete!',
          subtitle: quest.title,
          xpAwarded: xp,
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not claim this reward. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _claiming = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final quests = _service.getTodayQuests();
    final complete = quests.where((q) => q.isCompleted).length;
    final next = quests.where((q) => !q.isClaimed).toList();
    final visible = _expanded
        ? quests
        : (next.isNotEmpty ? [next.first] : quests.take(1).toList());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Daily quests',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _expanded = !_expanded),
              child: Text(
                _expanded
                    ? 'Show less'
                    : '$complete / ${quests.length} complete',
                style: const TextStyle(fontSize: 11),
              ),
            ),
          ],
        ),
        if (quests.isEmpty) const Text('New quests will appear here.'),
        ...visible.map(
          (q) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: QuestCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: AppColors.mintSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(q.icon, color: AppColors.onMint, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          q.title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          q.description,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Wrap(
                          spacing: 10,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              '${q.currentProgress}/${q.targetCount}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            QuestPill(
                              q.isClaimed ? 'Claimed' : '+${q.xpReward} XP',
                              mint: true,
                            ),
                            if (q.isCompleted && !q.isClaimed)
                              TextButton(
                                onPressed: _claiming != null
                                    ? null
                                    : () => _claim(q),
                                child: Text(
                                  _claiming == q.id
                                      ? 'Claiming…'
                                      : 'Claim reward',
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
