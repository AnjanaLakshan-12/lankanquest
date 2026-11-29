import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import '../config/landmark_images.dart';

enum LocationCategory {
  history,
  archaeology,
  riversAndLakes,
  natureAndLandmarks,
}

class LocationModel {
  static const daladaMaligawaArModel = 'sri_dalada_maligawa.glb';

  final String id;
  final String name;
  final String sinhalaName;
  final String district;
  final LocationCategory category;
  final double latitude;
  final double longitude;
  final String historicalPeriod;
  final List<String> historicalFigures;
  final String description;
  final String difficulty;
  final String _imageUrl;

  String get imageUrl => bundledLandmarkImage(id, name) ?? _imageUrl;
  final String? arModel;

  const LocationModel({
    required this.id,
    required this.name,
    required this.sinhalaName,
    required this.district,
    required this.category,
    required this.latitude,
    required this.longitude,
    required this.historicalPeriod,
    required this.historicalFigures,
    required this.description,
    this.difficulty = 'Medium',
    required String imageUrl,
    this.arModel,
    // Keep the public imageUrl argument while resolving bundled photos on read.
    // ignore: prefer_initializing_formals
  }) : _imageUrl = imageUrl;

  static LocationCategory parseCategory(dynamic value) {
    if (value == null) return LocationCategory.history;
    final str = value.toString().toLowerCase();
    if (str.contains('archaeolog')) return LocationCategory.archaeology;
    if (str.contains('river') || str.contains('lake')) {
      return LocationCategory.riversAndLakes;
    }
    if (str.contains('nature') || str.contains('landmark')) {
      return LocationCategory.natureAndLandmarks;
    }
    return LocationCategory.history;
  }

  factory LocationModel.fromMap(Map<String, dynamic> map, String id) {
    final name = map['name'] as String? ?? 'Historical Site';
    final isDaladaMaligawa =
        id == 'dalada_maligawa' ||
        id == 'sri_dalada_maligawa' ||
        const {
          'dalada maligawa',
          'sri dalada maligawa',
          'temple of the sacred tooth relic',
          'temple of the tooth',
        }.contains(name.trim().toLowerCase());
    return LocationModel(
      id: id,
      name: name,
      sinhalaName: map['sinhalaName'] as String? ?? '',
      district: map['district'] as String? ?? 'Sri Lanka',
      category: parseCategory(map['category']),
      latitude: (map['latitude'] as num?)?.toDouble() ?? 7.8731,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 80.7718,
      historicalPeriod: map['historicalPeriod'] as String? ?? 'Ancient Era',
      historicalFigures:
          (map['historicalFigures'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      description: map['description'] as String? ?? '',
      difficulty: map['difficulty'] as String? ?? 'Medium',
      imageUrl: map['imageUrl'] as String? ?? '',
      arModel: isDaladaMaligawa
          ? daladaMaligawaArModel
          : map['arModel'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'sinhalaName': sinhalaName,
      'district': district,
      'category': category.name,
      'latitude': latitude,
      'longitude': longitude,
      'historicalPeriod': historicalPeriod,
      'historicalFigures': historicalFigures,
      'description': description,
      'difficulty': difficulty,
      'imageUrl': imageUrl,
      if (arModel != null) 'arModel': arModel,
    };
  }

  LocationModel copyWith({
    String? id,
    String? name,
    String? sinhalaName,
    String? district,
    LocationCategory? category,
    double? latitude,
    double? longitude,
    String? historicalPeriod,
    List<String>? historicalFigures,
    String? description,
    String? difficulty,
    String? imageUrl,
    String? arModel,
  }) {
    return LocationModel(
      id: id ?? this.id,
      name: name ?? this.name,
      sinhalaName: sinhalaName ?? this.sinhalaName,
      district: district ?? this.district,
      category: category ?? this.category,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      historicalPeriod: historicalPeriod ?? this.historicalPeriod,
      historicalFigures: historicalFigures ?? this.historicalFigures,
      description: description ?? this.description,
      difficulty: difficulty ?? this.difficulty,
      imageUrl: imageUrl ?? _imageUrl,
      arModel: arModel ?? this.arModel,
    );
  }

  String get categoryTitle {
    switch (category) {
      case LocationCategory.history:
        return 'History & Kingdoms';
      case LocationCategory.archaeology:
        return 'Archaeology';
      case LocationCategory.riversAndLakes:
        return 'Rivers & Lakes';
      case LocationCategory.natureAndLandmarks:
        return 'Nature & Landmarks';
    }
  }

  Color get categoryColor {
    switch (category) {
      case LocationCategory.history:
        return AppColors.primary;
      case LocationCategory.archaeology:
        return AppColors.onMint;
      case LocationCategory.riversAndLakes:
        return AppColors.primary;
      case LocationCategory.natureAndLandmarks:
        return AppColors.onMint;
    }
  }

  IconData get categoryIcon {
    switch (category) {
      case LocationCategory.history:
        return Icons.fort_rounded;
      case LocationCategory.archaeology:
        return Icons.museum_rounded;
      case LocationCategory.riversAndLakes:
        return Icons.water_rounded;
      case LocationCategory.natureAndLandmarks:
        return Icons.landscape_rounded;
    }
  }
}
