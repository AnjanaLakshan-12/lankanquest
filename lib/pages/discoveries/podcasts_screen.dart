import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/common/content_layout.dart';
import '../../components/common/heritage_photo.dart';
import '../../components/common/quest_ui.dart';
import '../../components/discoveries/podcast_player_sheet.dart';
import '../../config/app_colors.dart';
import '../../data/heritage_podcasts.dart';
import '../../data/sri_lanka_locations.dart';
import '../../services/discovery_content_service.dart';
import '../../services/feedback_service.dart';

class PodcastsScreen extends StatefulWidget {
  const PodcastsScreen({super.key});

  @override
  State<PodcastsScreen> createState() => _PodcastsScreenState();
}

class _PodcastsScreenState extends State<PodcastsScreen> {
  String _selectedLocationId = 'all';

  @override
  Widget build(BuildContext context) {
    final syncService = context.watch<DiscoveryContentService?>();
    final allPodcasts = syncService?.podcasts ?? heritagePodcastCatalog;
    final locations = syncService?.locations ?? defaultStarterLocations;
    final locationById = {for (final l in locations) l.id: l};

    final siteIds = allPodcasts.map((p) => p.locationId).toSet().toList();
    final filtered = _selectedLocationId == 'all'
        ? allPodcasts
        : allPodcasts
              .where((p) => p.locationId == _selectedLocationId)
              .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Heritage Podcasts')),
      body: ContentList(
        children: [
          Text(
            'Audio Chronicles',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            '${allPodcasts.length} episodes across ${siteIds.length} Sri Lankan heritage sites.',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),

          // Location filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _filterChip('all', 'All (${allPodcasts.length})'),
                for (final id in siteIds) ...[
                  const SizedBox(width: 8),
                  _filterChip(id, locationById[id]?.name ?? id),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),

          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'No podcast episodes available yet.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          else
            ...filtered.map((ep) {
              final loc = locationById[ep.locationId];
              final locName = loc?.name ?? ep.locationId;
              final locImage =
                  loc?.imageUrl ?? 'assets/images/sigiriya.jpg';

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: QuestCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () {
                    FeedbackService.buttonClick();
                    PodcastPlayerSheet.show(
                      context,
                      episode: ep,
                      locationName: locName,
                      locationImageUrl: locImage,
                    );
                  },
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          width: 62,
                          height: 62,
                          child: HeritagePhoto(
                            url: locImage,
                            label: locName,
                            height: 62,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              locName.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              ep.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (ep.subtitle.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                ep.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: AppColors.lavenderSurface,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _filterChip(String id, String label) {
    final selected = _selectedLocationId == id;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : AppColors.textPrimary,
        ),
      ),
      selected: selected,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.cardBorder,
      ),
      showCheckmark: false,
      onSelected: (_) {
        FeedbackService.selectionPulse();
        setState(() => _selectedLocationId = id);
      },
    );
  }
}
