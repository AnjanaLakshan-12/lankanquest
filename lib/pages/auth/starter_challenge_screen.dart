import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../config/landmark_images.dart';
import '../../utils/geo_distance.dart';
import '../../components/common/sri_lanka_map.dart';
import '../../data/kingdom_questions.dart';
import '../../data/sri_lanka_locations.dart';
import '../../data/timeline_dataset.dart';
import '../../models/difficulty_model.dart';
import '../../state/auth_provider.dart';

/// A fixed, untimed sample across four skills. It suggests, never assigns, a level.
class StarterChallengeScreen extends StatefulWidget {
  const StarterChallengeScreen({super.key, this.optional = false});
  final bool optional;
  @override
  State<StarterChallengeScreen> createState() => _StarterChallengeScreenState();
}

class _StarterChallengeScreenState extends State<StarterChallengeScreen> {
  late LearningProfile _learning;
  late Difficulty _chosen;
  bool _started = false;
  bool _busy = false;
  bool _help = false;
  bool? _correct;
  String? _error;
  final _map = MapController();
  LatLng? _pin;
  final _order = [2, 0, 1];
  int get _step => _learning.assessment.length;
  final _events = [
    sriLankaTimelineEvents[0],
    sriLankaTimelineEvents[1],
    sriLankaTimelineEvents[3],
  ];

  @override
  void initState() {
    super.initState();
    final saved = context.read<AuthProvider>().currentUser!.learning;
    _learning = widget.optional ? saved.copyWith(assessment: []) : saved;
    _chosen = _learning.assessment.length == 6
        ? _learning.suggestedLevel
        : _learning.startingLevel;
    _started = _learning.assessment.isNotEmpty;
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  Future<bool> _persist(LearningProfile next) async {
    if (_busy) return false;
    setState(() {
      _busy = true;
      _error = null;
    });
    final saved = await context.read<AuthProvider>().saveLearning(next);
    if (!mounted) return false;
    setState(() {
      _busy = false;
      if (saved) {
        _learning = next;
      } else {
        _error =
            'Could not save your progress. Check your connection and retry.';
      }
    });
    return saved;
  }

  Future<void> _finish() async {
    final next = _learning.copyWith(
      startingLevel: _chosen,
      onboardingComplete: true,
      onboardingVersion: 1,
      choiceMade: true,
      games: {for (final game in GameMode.values) game: _chosen},
      recentResults: {},
    );
    if (await _persist(next) && mounted && widget.optional) {
      Navigator.pop(context);
    }
  }

  Future<void> _next() async {
    final next = _learning.copyWith(
      assessment: [..._learning.assessment, _correct! ? (_help ? 1 : 2) : 0],
    );
    if (await _persist(next) && mounted) {
      setState(() {
        _correct = null;
        _help = false;
        if (_step == 6) _chosen = _learning.suggestedLevel;
      });
    }
  }

  Widget _choices(
    String prompt,
    List<String> options,
    int correctIndex,
    String explanation,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(prompt, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 16),
      for (var i = 0; i < options.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: OutlinedButton(
            onPressed: _correct != null || _busy
                ? null
                : () => setState(() => _correct = i == correctIndex),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(options[i]),
            ),
          ),
        ),
      if (_correct != null)
        Text('Answer: ${options[correctIndex]}. $explanation'),
    ],
  );

  Widget _activity() {
    if (_step < 2) {
      final id = _step == 0 ? 'a_tree' : 'p_reservoir';
      final q = kingdomQuestions.firstWhere((q) => q.id == id);
      return _choices(q.prompt, q.answers, q.correctIndex, q.explanation);
    }
    if (_step < 4) {
      final target = defaultStarterLocations[_step == 2 ? 0 : 1];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image(
              image: heritageImageProvider(target.imageUrl),
              height: 180,
              fit: BoxFit.cover,
              errorBuilder: (_, error, stack) =>
                  Text('Photo unavailable. Clue: ${target.description}'),
            ),
          ),
          const SizedBox(height: 16),
          _choices(
            'Which landmark is shown?',
            defaultStarterLocations.map((l) => l.name).toList(),
            _step == 2 ? 0 : 1,
            'This landmark is in ${target.district}.',
          ),
        ],
      );
    }
    if (_step == 4) {
      final target = defaultStarterLocations.first;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Tap the map to locate Sigiriya. A guess within 75 km counts.',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 320,
            child: SriLankaMap(
              mapController: _map,
              onTap: (_, point) {
                if (_correct == null) setState(() => _pin = point);
              },
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.lankanquest',
                ),
                MarkerLayer(
                  markers: [
                    if (_pin != null)
                      Marker(
                        point: _pin!,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_pin,
                          color: AppColors.primary,
                          size: 36,
                        ),
                      ),
                    if (_correct != null)
                      Marker(
                        point: LatLng(target.latitude, target.longitude),
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.flag,
                          color: AppColors.onMint,
                          size: 32,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (_correct == null)
            OutlinedButton(
              onPressed: _pin == null
                  ? null
                  : () => setState(
                      () => _correct =
                          GeoDistance.calculateDistanceKm(
                            _pin!,
                            LatLng(target.latitude, target.longitude),
                          ) <=
                          75,
                    ),
              child: const Text('Check my pin'),
            ),
          if (_correct != null)
            const Text(
              'Sigiriya is in Matale District. The flag shows its location.',
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Put these events in order, oldest first.',
          style: TextStyle(fontSize: 18),
        ),
        for (var i = 0; i < _order.length; i++)
          Card(
            child: ListTile(
              title: Text(_events[_order[i]].title),
              subtitle: _help || _correct != null
                  ? Text(_events[_order[i]].periodDescription)
                  : null,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Move earlier',
                    onPressed: i == 0 || _correct != null
                        ? null
                        : () => setState(
                            () => _order.insert(i - 1, _order.removeAt(i)),
                          ),
                    icon: const Icon(Icons.arrow_upward),
                  ),
                  IconButton(
                    tooltip: 'Move later',
                    onPressed: i == 2 || _correct != null
                        ? null
                        : () => setState(
                            () => _order.insert(i + 1, _order.removeAt(i)),
                          ),
                    icon: const Icon(Icons.arrow_downward),
                  ),
                ],
              ),
            ),
          ),
        if (_correct == null)
          OutlinedButton(
            onPressed: () => setState(() => _correct = _order.join() == '012'),
            child: const Text('Check order'),
          ),
        if (_correct != null)
          const Text(
            'Oldest to newest: Jetavanaramaya → Sigiriya → Parakrama Samudra.',
          ),
      ],
    );
  }

  String get _hint => switch (_step) {
    0 => 'Think of the tree associated with the Buddha’s enlightenment.',
    1 => 'The reservoir’s name echoes the king’s name.',
    2 => 'This rock fortress is in Matale District.',
    3 => 'This large brick stupa is in Anuradhapura.',
    4 => 'Look in the north-central interior, near Dambulla.',
    _ => 'Use the periods now shown under each event.',
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Find your starting level'),
      automaticallyImplyLeading: widget.optional,
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            key: ValueKey('starter-$_step-$_started'),
            padding: const EdgeInsets.all(24),
            children: [
              if (!_started) ...[
                Text(
                  'A little adventure before you begin',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Try six short activities: two history questions, two photos, a map and a timeline. No timer and no XP at stake. You can skip or change your level any time.',
                ),
                const SizedBox(height: 16),
                const Text(
                  'How familiar are you with Sri Lankan history and landmarks?',
                ),
                for (final level in Difficulty.values)
                  ListTile(
                    title: Text(level.label),
                    subtitle: Text(level.description),
                    leading: Icon(
                      _chosen == level
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                    ),
                    onTap: _busy ? null : () => setState(() => _chosen = level),
                  ),
                FilledButton(
                  onPressed: _busy
                      ? null
                      : () async {
                          if (await _persist(
                                _learning.copyWith(
                                  startingLevel: _chosen,
                                  choiceMade: true,
                                ),
                              ) &&
                              mounted) {
                            setState(() => _started = true);
                          }
                        },
                  child: const Text('Start the challenge'),
                ),
              ] else if (_step < 6) ...[
                Text('Activity ${_step + 1} of 6'),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: _step / 6),
                const SizedBox(height: 24),
                _activity(),
                if (_correct == null)
                  TextButton(
                    onPressed: () => setState(() => _help = true),
                    child: const Text('Show hint'),
                  ),
                if (_help) Text(_hint),
                if (_correct != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _correct!
                        ? 'Well done!'
                        : 'A new fact for your next adventure.',
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _busy ? null : _next,
                    child: Text(
                      _step == 5 ? 'See my suggested level' : 'Next activity',
                    ),
                  ),
                ],
              ] else ...[
                Text(
                  'Suggested: ${_learning.suggestedLevel.label}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                const Text(
                  'This is just a starting point, based on correct answers and hints used. Choose the level you feel comfortable with. You can adjust each game later.',
                ),
                for (final level in Difficulty.values)
                  ListTile(
                    title: Text(level.label),
                    leading: Icon(
                      _chosen == level
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                    ),
                    onTap: _busy ? null : () => setState(() => _chosen = level),
                  ),
                FilledButton(
                  onPressed: _busy ? null : _finish,
                  child: Text(
                    widget.optional ? 'Save my level' : 'Continue to Home',
                  ),
                ),
              ],
              if (_step < 6)
                TextButton(
                  onPressed: _busy ? null : _finish,
                  child: Text('Skip and use ${_chosen.label}'),
                ),
              if (_busy) const LinearProgressIndicator(),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: AppColors.error)),
            ],
          ),
        ),
      ),
    ),
  );
}
