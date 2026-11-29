import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../data/kingdom_questions.dart';
import '../../data/kingdom_difficulty_questions.dart';
import '../../data/sri_lanka_locations.dart';
import '../../models/kingdom_quiz_model.dart';
import '../../services/discovery_content_service.dart';
import '../../services/game_session_store.dart';
import '../../state/auth_provider.dart';
import '../discoveries/discovery_detail_screen.dart';
import 'kingdom_quiz_results_screen.dart';
import '../../models/difficulty_model.dart';
import '../../components/common/difficulty_picker.dart';

class KingdomQuizScreen extends StatefulWidget {
  const KingdomQuizScreen({super.key, required this.kingdom, this.difficulty});
  final Difficulty? difficulty;
  final Kingdom? kingdom;

  @override
  State<KingdomQuizScreen> createState() => _KingdomQuizScreenState();
}

class _KingdomQuizScreenState extends State<KingdomQuizScreen> {
  late final Difficulty _difficulty =
      widget.difficulty ?? gameDifficulty(context, GameMode.kingdomQuiz);
  bool _showHint = false;
  late List<KingdomQuestion> _questions = createKingdomQuiz(
    widget.kingdom,
    difficulty: _difficulty,
  );
  late List<String> _answers = List.of(_questions.first.answers)..shuffle();
  int _index = 0;
  int _score = 0;
  String? _selected;
  bool _leaving = false;
  final _scrollController = ScrollController();

  String get _userId =>
      context.read<AuthProvider?>()?.currentUser?.id ?? 'guest';
  String get _modeKey => 'kingdom_${widget.kingdom?.name ?? 'all'}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreSession());
  }

  Future<void> _restoreSession() async {
    if (!mounted) return;
    final saved = await GameSessionStore.instance.load(
      userId: _userId,
      modeKey: _modeKey,
    );
    if (!mounted || saved == null) return;
    if (saved.difficultyName != _difficulty.name) return;

    final allQuestions = [...kingdomQuestions, ...kingdomDifficultyQuestions];
    final byId = {for (final q in allQuestions) q.id: q};
    final restored = saved.itemIds
        .map((id) => byId[id])
        .whereType<KingdomQuestion>()
        .toList();
    if (restored.length != saved.itemIds.length ||
        saved.currentIndex <= 0 ||
        saved.currentIndex >= restored.length) {
      return;
    }

    setState(() {
      _questions = restored;
      _index = saved.currentIndex;
      _score = saved.score;
      _selected = null;
      _showHint = false;
      _answers = List.of(_questions[_index].answers)..shuffle();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Resumed at Question ${saved.currentIndex + 1} of ${restored.length}',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _answer(String answer) {
    if (_selected != null) return;
    setState(() {
      _selected = answer;
      if (answer ==
          _questions[_index].answers[_questions[_index].correctIndex]) {
        _score++;
      }
    });
    final nextIndex = _index + 1;
    if (nextIndex >= _questions.length) {
      GameSessionStore.instance.clear(userId: _userId, modeKey: _modeKey);
    } else {
      GameSessionStore.instance.save(
        userId: _userId,
        modeKey: _modeKey,
        session: SavedGameSession(
          itemIds: _questions.map((q) => q.id).toList(),
          currentIndex: nextIndex,
          score: _score,
          difficultyName: _difficulty.name,
        ),
      );
    }
  }

  void _next() {
    if (_selected == null || _leaving) return;
    if (_index == _questions.length - 1) {
      _leaving = true;
      GameSessionStore.instance.clear(userId: _userId, modeKey: _modeKey);
      final userId = context.read<AuthProvider?>()?.currentUser?.id;
      context.read<AuthProvider?>()?.recordGameResult(
        GameMode.kingdomQuiz,
        _difficulty,
        _score >= 4,
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (_) => KingdomQuizResultsScreen(
            kingdom: widget.kingdom,
            correctAnswers: _score,
            difficulty: _difficulty,
            userId: userId,
          ),
        ),
      );
    } else {
      setState(() {
        _index++;
        _selected = null;
        _showHint = false;
        _answers = List.of(_questions[_index].answers)..shuffle();
      });
      _scrollController.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_index];
    final correct = question.answers[question.correctIndex];
    final locations =
        (context.watch<DiscoveryContentService?>()?.locations ??
                defaultStarterLocations)
            .where((l) => l.id == question.locationId);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.kingdom?.label ?? 'All Kingdoms'} · ${_difficulty.label}',
        ),
        actions: [
          if (_index > 0)
            IconButton(
              tooltip: 'Restart from Question 1',
              icon: const Icon(Icons.restart_alt_rounded),
              onPressed: () {
                GameSessionStore.instance.clear(
                  userId: _userId,
                  modeKey: _modeKey,
                );
                setState(() {
                  _questions = createKingdomQuiz(
                    widget.kingdom,
                    difficulty: _difficulty,
                  );
                  _index = 0;
                  _score = 0;
                  _selected = null;
                  _showHint = false;
                  _answers = List.of(_questions.first.answers)..shuffle();
                });
              },
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: FilledButton(
            onPressed: _selected == null ? null : _next,
            child: Text(_index == 4 ? 'View results' : 'Next question'),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.all(24),
              children: [
                if (_difficulty == Difficulty.beginner && _selected == null)
                  TextButton(
                    onPressed: () => setState(() => _showHint = true),
                    child: const Text('Show a learning hint'),
                  ),
                if (_showHint) Text(question.hint),
                Text(
                  'Question ${_index + 1} of ${_questions.length} • $_score correct',
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: (_index + 1) / _questions.length,
                  semanticsLabel: 'Quiz progress',
                ),
                const SizedBox(height: 24),
                Text(
                  question.kingdom.label,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  question.prompt,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 24),
                for (final answer in _answers)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: OutlinedButton(
                      onPressed: _selected == null
                          ? () => _answer(answer)
                          : null,
                      style: OutlinedButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.all(18),
                        disabledForegroundColor: AppColors.textPrimary,
                        backgroundColor: _selected != null && answer == correct
                            ? AppColors.mintSurface
                            : AppColors.surface,
                      ),
                      child: Row(
                        children: [
                          Expanded(child: Text(answer)),
                          if (_selected != null && answer == correct)
                            const Icon(
                              Icons.check_circle,
                              semanticLabel: 'Correct answer',
                              color: AppColors.onMint,
                            )
                          else if (_selected == answer)
                            const Icon(
                              Icons.cancel_outlined,
                              semanticLabel: 'Your answer, incorrect',
                              color: AppColors.error,
                            ),
                        ],
                      ),
                    ),
                  ),
                if (_selected != null) ...[
                  const SizedBox(height: 8),
                  Semantics(
                    liveRegion: true,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _selected == correct
                                  ? 'Correct!'
                                  : 'Keep exploring!',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (_selected != correct) ...[
                              const SizedBox(height: 8),
                              Text('Correct answer: $correct'),
                            ],
                            const SizedBox(height: 12),
                            Text(question.explanation),
                            if (locations.isNotEmpty)
                              TextButton.icon(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) => DiscoveryDetailScreen(
                                      location: locations.first,
                                    ),
                                  ),
                                ),
                                icon: const Icon(Icons.explore_outlined),
                                label: const Text('Explore this landmark'),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
