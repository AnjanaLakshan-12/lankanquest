import 'package:flutter/material.dart';

import '../../config/landmark_images.dart';

import '../../config/app_colors.dart';

/// A consistent crop and quiet, explicit loading/offline state for site media.
class HeritagePhoto extends StatelessWidget {
  const HeritagePhoto({
    super.key,
    required this.url,
    required this.label,
    this.height = 240,
  });
  final String url;
  final String label;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: Image(
      image: heritageImageProvider(url),
      fit: BoxFit.cover,
      semanticLabel: 'Photograph of $label',
      frameBuilder: (context, child, frame, synchronous) =>
          synchronous || frame != null ? child : _placeholder(false),
      errorBuilder: (context, error, stackTrace) => _placeholder(true),
    ),
  );

  Widget _placeholder(bool failed) => ColoredBox(
    color: AppColors.surfaceElevated,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            failed ? Icons.landscape_outlined : Icons.photo_outlined,
            size: 32,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 8),
          Text(
            failed ? 'Photo unavailable' : 'Loading photograph',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    ),
  );
}
