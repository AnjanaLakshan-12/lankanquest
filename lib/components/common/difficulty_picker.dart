import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/difficulty_model.dart';
import '../../state/auth_provider.dart';

Difficulty gameDifficulty(BuildContext context, GameMode game) =>
    context.read<AuthProvider?>()?.currentUser?.learning.forGame(game) ??
    Difficulty.intermediate;

String difficultyRules(GameMode game, Difficulty level) => switch (game) {
  GameMode.map =>
    '${level.mapSeconds} seconds • Within ${level.mapToleranceKm.toInt()} km${level == Difficulty.beginner ? ' • District hint shown' : ''}',
  GameMode.photo =>
    '${level.photoSeconds} seconds • ${level == Difficulty.advanced
        ? 'Cropped photograph'
        : level == Difficulty.beginner
        ? 'Full photograph and district clue'
        : 'Full photograph'}',
  GameMode.timeline =>
    '${level.timelineCount} events • ${level == Difficulty.beginner ? 'Period hints' : 'No date hints'} • No timer',
  GameMode.kingdomQuiz =>
    '5 questions • ${level == Difficulty.beginner
        ? 'Familiar facts and hints'
        : level == Difficulty.intermediate
        ? 'Rulers and historical connections'
        : 'Inference and closely related choices'} • No timer',
  GameMode.quizzes =>
    '20 questions • ${level == Difficulty.beginner
        ? 'Core facts, key figures and dates'
        : level == Difficulty.intermediate
        ? 'Cause, effect and constitutional reforms'
        : 'Deep analysis, clauses and global links'} • Saved progress',
};

Future<Difficulty?> chooseDifficulty(BuildContext context, GameMode game) =>
    showDialog<Difficulty>(
      context: context,
      builder: (_) => _DifficultyDialog(game: game),
    );

class _DifficultyDialog extends StatefulWidget {
  const _DifficultyDialog({required this.game});
  final GameMode game;
  @override
  State<_DifficultyDialog> createState() => _DifficultyDialogState();
}

class _DifficultyDialogState extends State<_DifficultyDialog> {
  late Difficulty _selected = gameDifficulty(context, widget.game);
  bool _saving = false;
  String? _error;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('${widget.game.label} difficulty'),
    content: SizedBox(
      width: 420,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final level in Difficulty.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(level.label),
                subtitle: Text(difficultyRules(widget.game, level)),
                leading: Icon(
                  _selected == level
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                ),
                onTap: _saving ? null : () => setState(() => _selected = level),
              ),
            if (_error != null) Text(_error!),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _saving
            ? null
            : () async {
                setState(() {
                  _saving = true;
                  _error = null;
                });
                final auth = context.read<AuthProvider?>();
                final learning = auth?.currentUser?.learning;
                final saved =
                    learning == null ||
                    learning.forGame(widget.game) == _selected ||
                    await auth!.saveLearning(
                      learning.choosing(widget.game, _selected),
                    );
                if (!context.mounted) return;
                if (saved) {
                  Navigator.pop(context, _selected);
                } else {
                  setState(() {
                    _saving = false;
                    _error = 'Could not save. Check your connection and retry.';
                  });
                }
              },
        child: Text(_saving ? 'Saving…' : 'Continue'),
      ),
    ],
  );
}
