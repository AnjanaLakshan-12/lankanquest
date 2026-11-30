import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../models/location_model.dart';
import '../../services/game_service.dart';
import '../../state/auth_provider.dart';
import '../../models/quest_model.dart';
import '../../services/quest_service.dart';

class ArDiscoveryScreen extends StatefulWidget {
  final LocationModel location;

  const ArDiscoveryScreen({super.key, required this.location});

  @override
  State<ArDiscoveryScreen> createState() => _ArDiscoveryScreenState();
}

class _ArDiscoveryScreenState extends State<ArDiscoveryScreen> {
  final GameService _gameService = GameService();

  @override
  void initState() {
    super.initState();
    QuestService().recordQuestAction(QuestType.arView);
  }

  late final Future<bool> _modelAvailable = _checkModel();
  Future<bool> _checkModel() async {
    if (widget.location.arModel == null) return false;
    try {
      await rootBundle.load('assets/models/${widget.location.arModel}');
      return true;
    } catch (_) {
      return false;
    }
  }

  // Interactive 3D hotspots discovered by player
  final Set<int> _discoveredHotspots = {};
  bool _missionCompleted = false;

  final List<Map<String, String>> _sigiriyaHotspots = [
    {
      'title': "Lion's Paw Staircase",
      'description': 'The massive gateway sculpted in the shape of a colossal lion. Visitors climbed between the paws to reach the sky palace.',
      'icon': '🐾',
    },
    {
      'title': 'Mirror Wall & Frescoes',
      'description': 'Polished so brightly King Kashyapa could see his reflection. Sheltered above are the world-famous Sigiriya maidens painted with natural pigments.',
      'icon': '🎨',
    },
    {
      'title': 'Royal Summit Palace',
      'description': 'The 1.6-hectare summit holding the royal residence, throne carved from bedrock, and hydraulic swimming pools engineered atop the rock.',
      'icon': '👑',
    },
  ];

  void _onTapHotspot(int index) async {
    setState(() {
      _discoveredHotspots.add(index);
    });

    final hotspot = _sigiriyaHotspots[index];

    // Check if player unlocked all 3 points
    if (_discoveredHotspots.length >= 3 && !_missionCompleted) {
      setState(() => _missionCompleted = true);

      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.currentUser?.id ?? 'guest';

      await _gameService.awardVictoryXp(
        userId: userId,
        locationId: 'ar_${widget.location.id}',
        basePoints: 50,
        speedBonus: 0,
      );
    }

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(hotspot['icon']!, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hotspot['title']!,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      const Text(
                        'Architectural & Historical Marvel',
                        style: TextStyle(
                          color: AppColors.goldInk,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'Explored ✓',
                    style: TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              hotspot['description']!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Continue 3D Inspection'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
    future: _modelAvailable,
    builder: (context, snapshot) {
      if (snapshot.data == true) return _buildViewer(context);
      return Scaffold(
        appBar: AppBar(title: Text('${widget.location.name} 3D / AR')),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Icon(
              Icons.view_in_ar_outlined,
              size: 72,
              color: AppColors.primary,
            ),
            const SizedBox(height: 24),
            Text(
              snapshot.connectionState == ConnectionState.done
                  ? 'The 3D model is not available yet.'
                  : 'Checking the 3D model…',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Text(
              widget.location.description,
              style: const TextStyle(height: 1.7),
            ),
            const SizedBox(height: 24),
            Text(widget.location.historicalPeriod),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back to discovery'),
            ),
          ],
        ),
      );
    },
  );

  Widget _buildViewer(BuildContext context) {
    // Only reached after the bundled model has been checked.
    final modelSource = 'assets/models/${widget.location.arModel}';
    final showMission = switch (widget.location.arModel) {
      LocationModel.daladaMaligawaArModel ||
      LocationModel.galViharaArModel => false,
      _ => true,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.location.name} 3D / AR'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.onMint.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.onMint.withValues(alpha: 0.5),
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.view_in_ar_rounded,
                  size: 16,
                  color: AppColors.goldInk,
                ),
                SizedBox(width: 4),
                Text(
                  '3D explorer',
                  style: TextStyle(
                    color: AppColors.goldInk,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // 1. Interactive 3D Model Viewer with Google AR Core
          ModelViewer(
            src: modelSource,
            alt: '3D Model of ${widget.location.name}',
            ar: true,
            arModes: const ['scene-viewer', 'quick-look', 'webxr'],
            autoRotate: true,
            cameraControls: true,
            backgroundColor: AppColors.background, // AppColors.background
            shadowIntensity: 1,
            exposure: 1,
          ),

          // 2. AR Mission Quest Objective Banner
          if (showMission)
            SafeArea(
              child: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.onMint.withValues(alpha: 0.4),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textPrimary.withValues(alpha: 0.08),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.onMint.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.explore_rounded,
                        color: AppColors.goldInk,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'AR Expedition Mission',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${_discoveredHotspots.length} / 3 Found',
                                style: const TextStyle(
                                  color: AppColors.goldInk,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _missionCompleted
                                ? 'Mission Accomplished! +50 XP Earned'
                                : 'Tap the 3 historical hotspots below to inspect and earn +50 XP!',
                            style: TextStyle(
                              color: _missionCompleted
                                  ? AppColors.success
                                  : AppColors.textSecondary,
                              fontSize: 14,
                              fontWeight: _missionCompleted
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // 3. Bottom Hotspots Bar
          if (showMission)
            Positioned(
              bottom: 20,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.surfaceElevated),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textPrimary.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Explore Architectural Points of Interest',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(_sigiriyaHotspots.length, (idx) {
                        final spot = _sigiriyaHotspots[idx];
                        final isFound = _discoveredHotspots.contains(idx);

                        return GestureDetector(
                          onTap: () => _onTapHotspot(idx),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isFound
                                      ? AppColors.success.withValues(alpha: 0.2)
                                      : AppColors.surfaceElevated,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isFound
                                        ? AppColors.success
                                        : Colors.transparent,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  spot['icon']!,
                                  style: const TextStyle(fontSize: 20),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                spot['title']!.split(' ').first,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isFound
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isFound
                                      ? AppColors.success
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
