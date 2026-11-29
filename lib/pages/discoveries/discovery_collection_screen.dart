import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../components/common/content_layout.dart';
import '../../data/sri_lanka_locations.dart';
import '../../models/location_model.dart';
import '../../services/discovery_content_service.dart';
import '../../services/game_service.dart';
import '../../state/auth_provider.dart';
import '../game/find_it_game_screen.dart';
import 'discovery_detail_screen.dart';

class DiscoveryCollectionScreen extends StatefulWidget {
  const DiscoveryCollectionScreen({super.key});
  @override
  State<DiscoveryCollectionScreen> createState() =>
      _DiscoveryCollectionScreenState();
}

class _DiscoveryCollectionScreenState extends State<DiscoveryCollectionScreen> {
  LocationCategory? _category;
  @override
  Widget build(BuildContext context) {
    context.watch<DiscoveryContentService>();
    context.watch<AuthProvider>();
    final count = sriLankaLocations
        .where((l) => GameService.isDiscovered(l.id))
        .length;
    final places = sriLankaLocations.where(
      (l) => _category == null || l.category == _category,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Discoveries')),
      body: ContentList(
        children: [
          Text(
            '$count of ${sriLankaLocations.length} places discovered',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Complete a challenge to unlock a place and its history.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _category == null,
                onSelected: (_) => setState(() => _category = null),
              ),
              ...LocationCategory.values.map(
                (category) => ChoiceChip(
                  label: Text(_label(category)),
                  selected: _category == category,
                  onSelected: (_) => setState(() => _category = category),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...places.map((place) {
            final unlocked = GameService.isDiscovered(place.id);
            return ActionRow(
              icon: unlocked ? place.categoryIcon : Icons.lock_outline,
              title: place.name,
              subtitle:
                  '${place.district} · ${unlocked ? 'Read about this place' : 'Complete a challenge to unlock'}',
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => unlocked
                        ? DiscoveryDetailScreen(location: place)
                        : FindItGameScreen(targetLocation: place),
                  ),
                );
                if (mounted) setState(() {});
              },
            );
          }),
        ],
      ),
    );
  }

  String _label(LocationCategory c) => switch (c) {
    LocationCategory.history => 'History',
    LocationCategory.archaeology => 'Archaeology',
    LocationCategory.riversAndLakes => 'Water',
    LocationCategory.natureAndLandmarks => 'Landmarks',
  };
}
