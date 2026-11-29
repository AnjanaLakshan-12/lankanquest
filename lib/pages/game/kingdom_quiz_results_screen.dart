import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../models/kingdom_quiz_model.dart';
import '../../services/kingdom_quiz_service.dart';
import 'kingdom_quiz_screen.dart';
import '../../models/difficulty_model.dart';

class KingdomQuizResultsScreen extends StatefulWidget {
  const KingdomQuizResultsScreen({
    super.key,
    required this.kingdom,
    required this.correctAnswers,
    required this.userId,
    this.service,
    this.difficulty = Difficulty.intermediate,
  });
  final Difficulty difficulty;
  final Kingdom? kingdom;
  final int correctAnswers;
  final String? userId;
  final KingdomQuizService? service;

  @override
  State<KingdomQuizResultsScreen> createState() =>
      _KingdomQuizResultsScreenState();
}

class _KingdomQuizResultsScreenState extends State<KingdomQuizResultsScreen> {
  late final KingdomQuizService _service =
      widget.service ?? KingdomQuizService();
  String? _sessionId;
  bool _saving = false;
  bool _saved = false;
  bool _failed = false;
  bool get _canSave =>
      widget.userId != null &&
      widget.userId != 'guest' &&
      widget.userId!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (_canSave) _save();
  }

  Future<void> _save() async {
    if (_saving || _saved) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      _sessionId ??= _service.newSessionId();
      await _service.complete(
        userId: widget.userId!,
        sessionId: _sessionId!,
        kingdom: widget.kingdom,
        correctAnswers: widget.correctAnswers,
      );
      if (mounted) setState(() => _saved = true);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Quiz results')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Icon(
                Icons.castle_outlined,
                size: 72,
                color: AppColors.primary,
              ),
              const SizedBox(height: 24),
              Text(
                widget.correctAnswers == 5
                    ? 'Kingdom mastered!'
                    : 'Your journey continues',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                widget.kingdom?.label ?? 'All Kingdoms',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Card(
                color: AppColors.mintSurface,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        '${widget.correctAnswers} / 5 correct',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onMint,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${widget.correctAnswers * KingdomQuizService.pointsPerAnswer} XP${_saved ? ' saved' : ' earned'}',
                        style: const TextStyle(color: AppColors.onMint),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_saving)
                const Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: 'Saving quiz rewards',
                  ),
                ),
              if (!_canSave)
                const Text(
                  'Practice complete. Sign in before your next quiz to save XP and badges.',
                ),
              if (_failed) ...[
                const Text(
                  'Your rewards could not be saved. Check your connection and retry before leaving.',
                ),
                TextButton(onPressed: _save, child: const Text('Retry saving')),
              ],
              if (_saved &&
                  widget.correctAnswers == 5 &&
                  widget.kingdom != null)
                Text(
                  '${widget.kingdom!.label} Scholar badge unlocked!',
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving
                    ? null
                    : () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => KingdomQuizScreen(
                            kingdom: widget.kingdom,
                            difficulty: widget.difficulty,
                          ),
                        ),
                      ),
                child: const Text('Play again'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _saving ? null : () => Navigator.pop(context),
                child: const Text('Choose another kingdom'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
