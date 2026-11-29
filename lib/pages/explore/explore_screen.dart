import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:provider/provider.dart';

import '../../config/app_colors.dart';
import '../../components/common/sri_lanka_map.dart';
import '../../data/sri_lanka_locations.dart';
import '../../models/location_model.dart';
import '../../services/discovery_content_service.dart';
import '../../services/game_service.dart';
import '../game/find_it_game_screen.dart';
import '../../components/explore/location_detail_bottom_sheet.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final MapController _mapController = MapController();
  static const LatLng _sriLankaCenter = LatLng(7.8731, 80.7718);
  static const double _initialZoom = 7.6;

  LocationCategory? _selectedCategory; // null means 'All'

  List<LocationModel> get _filteredLocations {
    if (_selectedCategory == null) {
      return sriLankaLocations;
    }
    return sriLankaLocations
        .where((loc) => loc.category == _selectedCategory)
        .toList();
  }

  void _onLocationTapped(LocationModel location) {
    // Smoothly pan map to selected location
    _mapController.move(LatLng(location.latitude, location.longitude), 9.5);

    // Show location details bottom sheet
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LocationDetailBottomSheet(
        location: location,
        onStartChallenge: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FindItGameScreen(targetLocation: location),
            ),
          );
          if (mounted) {
            setState(() {});
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _resetMapCenter() {
    _mapController.move(_sriLankaCenter, _initialZoom);
  }

  @override
  Widget build(BuildContext context) {
    context.watch<DiscoveryContentService>();
    final locations = _filteredLocations;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Sri Lanka'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location_rounded),
            tooltip: 'Center Sri Lanka',
            onPressed: _resetMapCenter,
          ),
        ],
      ),
      body: Stack(
        children: [
          // 1. Interactive Sri Lanka Map
          SriLankaMap(
            mapController: _mapController,
            maxZoom: 15,
            children: [
              // OpenStreetMap Tile Layer
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.lankaquest.lankanquest',
              ),

              // Markers Layer
              MarkerLayer(
                markers: locations.map((loc) {
                  return Marker(
                    point: LatLng(loc.latitude, loc.longitude),
                    width: 50,
                    height: 50,
                    child: GestureDetector(
                      onTap: () => _onLocationTapped(loc),
                      child: _buildLocationPin(loc),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          // 2. Category Filter Chips (Top Bar)
          SafeArea(
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surface,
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
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip(
                      label: 'All (${sriLankaLocations.length})',
                      isSelected: _selectedCategory == null,
                      color: AppColors.goldInk,
                      onTap: () => setState(() => _selectedCategory = null),
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      label: 'History',
                      isSelected: _selectedCategory == LocationCategory.history,
                      color: AppColors.goldInk,
                      onTap: () => setState(
                        () => _selectedCategory = LocationCategory.history,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      label: 'Archaeology',
                      isSelected:
                          _selectedCategory == LocationCategory.archaeology,
                      color: AppColors.terracotta,
                      onTap: () => setState(
                        () => _selectedCategory = LocationCategory.archaeology,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      label: 'Rivers & Lakes',
                      isSelected:
                          _selectedCategory == LocationCategory.riversAndLakes,
                      color: const Color(0xFF38BDF8),
                      onTap: () => setState(
                        () =>
                            _selectedCategory = LocationCategory.riversAndLakes,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      label: 'Landmarks',
                      isSelected:
                          _selectedCategory ==
                          LocationCategory.natureAndLandmarks,
                      color: AppColors.primaryLight,
                      onTap: () => setState(
                        () => _selectedCategory =
                            LocationCategory.natureAndLandmarks,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3. Floating Location Counter Badge
          Positioned(
            bottom: 16,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.surfaceElevated),
              ),
              child: Text(
                'Showing ${locations.length} of ${sriLankaLocations.length} Sites',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      labelStyle: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
      selectedColor: AppColors.surfaceElevated,
      backgroundColor: AppColors.surface,
    );
  }

  Widget _buildLocationPin(LocationModel location) {
    final isDiscovered = GameService.isDiscovered(location.id);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.topRight,
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.textPrimary.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(location.categoryIcon, color: Colors.white, size: 20),
            ),
            if (isDiscovered)
              Positioned(
                top: -3,
                right: -3,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, size: 10, color: Colors.white),
                ),
              ),
          ],
        ),
        // Arrow indicator
        CustomPaint(
          size: const Size(10, 6),
          painter: _TrianglePainter(color: AppColors.primary),
        ),
      ],
    );
  }
}

class _TrianglePainter extends CustomPainter {
  final Color color;

  _TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
