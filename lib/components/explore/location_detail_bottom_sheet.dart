import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../common/heritage_photo.dart';
import '../../models/location_model.dart';
import '../../services/game_service.dart';
import '../../pages/ar/ar_discovery_screen.dart';

class LocationDetailBottomSheet extends StatelessWidget {
  const LocationDetailBottomSheet({
    super.key,
    required this.location,
    required this.onStartChallenge,
  });
  final LocationModel location;
  final VoidCallback onStartChallenge;
  @override
  Widget build(BuildContext context) {
    final discovered = GameService.isDiscovered(location.id);
    return Material(
      color: AppColors.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: HeritagePhoto(
                  url: location.imageUrl,
                  label: location.name,
                  height: 180,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                location.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(location.sinhalaName, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              Text(
                '${location.categoryTitle} · ${location.district}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              if (discovered) ...[
                const SizedBox(height: 12),
                const Text(
                  'Discovered · Saved in your collection',
                  style: TextStyle(color: AppColors.success),
                ),
              ],
              const SizedBox(height: 24),
              Text(
                location.historicalPeriod,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (location.historicalFigures.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(location.historicalFigures.join(', ')),
              ],
              const SizedBox(height: 16),
              Text(location.description, style: const TextStyle(height: 1.6)),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  onStartChallenge();
                },
                child: Text(
                  discovered ? 'Practice map challenge' : 'Start map challenge',
                ),
              ),
              if (discovered && location.arModel != null) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => ArDiscoveryScreen(location: location),
                    ),
                  ),
                  child: const Text('View 3D model'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
