import 'package:flutter/material.dart';

import '../../services/feedback_service.dart';
import '../../components/common/celebration_overlay.dart';

import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../data/timeline_dataset.dart';
import '../../models/timeline_event_model.dart';
import '../../services/game_service.dart';
import '../../state/auth_provider.dart';
import '../../models/quest_model.dart';
import '../../models/difficulty_model.dart';
import '../../components/common/difficulty_picker.dart';

class TimelineGameScreen extends StatefulWidget {
  const TimelineGameScreen({super.key, this.difficulty});
  final Difficulty? difficulty;
  @override
  State<TimelineGameScreen> createState() => _TimelineGameScreenState();
}

class _TimelineGameScreenState extends State<TimelineGameScreen> {
  late Difficulty _difficulty;
  late List<TimelineEventModel> _events;
  bool _submitted = false;
  bool _correct = false;

  @override
  void initState() {
    super.initState();
    _difficulty =
        widget.difficulty ?? gameDifficulty(context, GameMode.timeline);
    _events = timelineForDifficulty(_difficulty)..shuffle();
  }

  void _move(int from, int to) {
    FeedbackService.selectionPulse();
    if (_submitted || to < 0 || to >= _events.length) return;
    setState(() => _events.insert(to, _events.removeAt(from)));
  }

  void _check() async {
    if (_submitted) return;
    final sorted = List.of(_events)
      ..sort((a, b) => a.approximateYear.compareTo(b.approximateYear));
    setState(() {
      _submitted = true;
      _correct = List.generate(
        _events.length,
        (i) => _events[i].id == sorted[i].id,
      ).every((match) => match);
    });
    context.read<AuthProvider>().recordGameResult(
      GameMode.timeline,
      _difficulty,
      _correct,
    );
    if (_correct) {
      FeedbackService.victoryPulse();
      try {
        final earned = await GameService().awardVictoryXp(
          userId: context.read<AuthProvider>().currentUser?.id ?? 'guest',
          locationId: 'timeline_master',
          basePoints: 120,
          speedBonus: 0,
          questType: QuestType.timeline,
        );
        if (!mounted) return;
        CelebrationOverlay.show(
          context,
          title: 'Chronology Mastered!',
          subtitle:
              'You placed all ancient Sri Lankan events in historical order.',
          xpAwarded: earned,
        );
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Correct order! Your XP could not be saved. Check your connection.',
            ),
          ),
        );
      }
    } else {
      FeedbackService.errorAlert();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sorted = List.of(_events)
      ..sort((a, b) => a.approximateYear.compareTo(b.approximateYear));
    return Scaffold(
      appBar: AppBar(title: const Text('Through the ages')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Put history in order.',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Oldest first, newest last. Hold a card to drag it, or use the arrows to move it.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '${_events.length} events  •  120 XP  •  ${_difficulty.label}',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverReorderableList(
                    itemCount: _events.length,
                    onReorderItem: _move,
                    itemBuilder: (context, index) {
                      final event = _events[index];
                      final right = event.id == sorted[index].id;
                      final color = _submitted
                          ? (right ? AppColors.success : AppColors.error)
                          : AppColors.border;
                      return Padding(
                        key: ValueKey(event.id),
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ReorderableDelayedDragStartListener(
                          index: index,
                          enabled: !_submitted,
                          child: Material(
                            color: AppColors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(color: color),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 17,
                                    backgroundColor: AppColors.surfaceElevated,
                                    foregroundColor: AppColors.primary,
                                    child: Text('${index + 1}'),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          event.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '${event.locationName}${_difficulty == Difficulty.beginner ? ' · ${event.periodDescription}' : ''}',
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 14,
                                          ),
                                        ),
                                        if (_submitted) ...[
                                          const SizedBox(height: 8),
                                          Text(
                                            '${right ? 'Correct position' : 'Move to position ${sorted.indexWhere((e) => e.id == event.id) + 1}'} · ${event.periodDescription}',
                                            style: TextStyle(
                                              color: color,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (!_submitted)
                                    Column(
                                      children: [
                                        IconButton(
                                          tooltip:
                                              'Move ${event.title} earlier',
                                          onPressed: index == 0
                                              ? null
                                              : () => _move(index, index - 1),
                                          icon: const Icon(
                                            Icons.keyboard_arrow_up,
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Move ${event.title} later',
                                          onPressed: index == _events.length - 1
                                              ? null
                                              : () => _move(index, index + 1),
                                          icon: const Icon(
                                            Icons.keyboard_arrow_down,
                                          ),
                                        ),
                                      ],
                                    )
                                  else
                                    Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Icon(
                                        right
                                            ? Icons.check_circle_outline
                                            : Icons.swap_vert,
                                        color: color,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_submitted) ...[
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _correct
                                  ? 'History mastered! +120 XP'
                                  : 'A little rearranging needed.',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: _correct
                                    ? AppColors.success
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _correct
                                ? 'You placed every event in chronological order.'
                                : 'Review the periods and positions above, then try again.',
                          ),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: () {
                              setState(() {
                                _submitted = false;
                                _events.shuffle();
                              });
                            },
                            child: const Text('Play again'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Return to Play'),
                          ),
                        ] else
                          FilledButton(
                            onPressed: _check,
                            child: const Text('Check my timeline'),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
