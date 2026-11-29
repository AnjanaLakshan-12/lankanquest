import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../services/feedback_service.dart';
import '../../components/common/content_layout.dart';
import '../../components/common/heritage_photo.dart';
import '../../models/location_model.dart';
import '../../services/discovery_content_service.dart';
import '../ar/ar_discovery_screen.dart';
import '../conservation/conservation_fund_screen.dart';
import '../game/find_it_game_screen.dart';
import '../../components/discoveries/podcast_player_sheet.dart';

class DiscoveryDetailScreen extends StatelessWidget {
  const DiscoveryDetailScreen({super.key, required this.location});
  final LocationModel location;

  @override
  Widget build(BuildContext context) {
    final syncService = context.watch<DiscoveryContentService>();
    final episodes = syncService.getPodcastsForLocation(location.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(location.name),
        actions: [
          if (episodes.isNotEmpty)
            IconButton(
              tooltip: 'Episode information',
              icon: const Icon(
                Icons.headset_mic_rounded,
                color: AppColors.primary,
              ),
              onPressed: () {
                FeedbackService.buttonClick();
                PodcastPlayerSheet.show(
                  context,
                  episode: episodes.first,
                  locationName: location.name,
                  locationImageUrl: location.imageUrl,
                );
              },
            ),
        ],
      ),
      body: ContentList(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: HeritagePhoto(
              url: location.imageUrl,
              label: location.name,
              height: 260,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            location.sinhalaName,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            '${location.district} · Discovered',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SectionTitle('History'),
          Text(
            location.description,
            style: const TextStyle(fontSize: 16, height: 1.6),
          ),
          const SectionTitle('At a glance'),
          _fact('Period', location.historicalPeriod),
          if (location.historicalFigures.isNotEmpty)
            _fact('Historical figures', location.historicalFigures.join(', ')),
          _fact(
            'Coordinates',
            '${location.latitude.toStringAsFixed(4)}° N, ${location.longitude.toStringAsFixed(4)}° E',
          ),
          const SizedBox(height: 24),

          // -----------------------------------------------------------------
          // Heritage Audio Chronicles & Podcast Section
          // -----------------------------------------------------------------
          if (episodes.isNotEmpty) ...[
            SectionTitle(
              'Audio Chronicles & Podcasts (${episodes.length} Episodes)',
            ),
            const Text(
              'Listen to archaeological investigations, ancient poems, and stories from historical scholars.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            ...episodes.map(
              (ep) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      ep.audioUrl != null && ep.audioUrl!.isNotEmpty
                          ? Icons.play_arrow_rounded
                          : Icons.info_outline_rounded,
                      color: AppColors.primary,
                      size: 26,
                    ),
                  ),
                  title: Text(
                    ep.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      ep.audioUrl != null && ep.audioUrl!.isNotEmpty
                          ? (ep.subtitle.isNotEmpty
                              ? ep.subtitle
                              : 'Tap to listen')
                          : 'Audio playback unavailable',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated.withValues(alpha: 0.5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  onTap: () {
                    FeedbackService.buttonClick();
                    PodcastPlayerSheet.show(
                      context,
                      episode: ep,
                      locationName: location.name,
                      locationImageUrl: location.imageUrl,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 18),
          ],

          // -----------------------------------------------------------------
          // Heritage Conservation Adoption Card
          // -----------------------------------------------------------------
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF065F46).withValues(alpha: 0.1),
                  const Color(0xFF10B981).withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF10B981).withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Color(0xFF065F46),
                    shape: BoxShape.circle,
                  ),
                  child: const Text('🌿', style: TextStyle(fontSize: 20)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Protect ${location.name}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Contributions are not available yet',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    FeedbackService.buttonClick();
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const ConservationFundScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF065F46),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Details',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          if (location.arModel != null) ...[
            FilledButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => ArDiscoveryScreen(location: location),
                ),
              ),
              icon: const Icon(Icons.view_in_ar, size: 20),
              label: const Text('View 3D model'),
            ),
            const SizedBox(height: 12),
          ],
          OutlinedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => FindItGameScreen(targetLocation: location),
              ),
            ),
            child: const Text('Practice map challenge'),
          ),
        ],
      ),
    );
  }

  Widget _fact(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
      ],
    ),
  );
}
