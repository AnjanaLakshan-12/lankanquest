class PodcastEpisodeModel {
  final String id;
  final String locationId;
  final String title;
  final String subtitle;
  final String narrator;
  final String narratorRole;
  final int durationSeconds;
  final String durationLabel;
  final List<String> highlights;
  final int xpReward;
  final String? audioUrl;

  const PodcastEpisodeModel({
    required this.id,
    required this.locationId,
    required this.title,
    required this.subtitle,
    required this.narrator,
    required this.narratorRole,
    required this.durationSeconds,
    required this.durationLabel,
    required this.highlights,
    this.xpReward = 25,
    this.audioUrl,
  });

  factory PodcastEpisodeModel.fromMap(Map<String, dynamic> map, String id) {
    return PodcastEpisodeModel(
      id: id,
      locationId: map['locationId'] as String? ?? '',
      title: map['title'] as String? ?? 'Heritage Chronicle',
      subtitle: map['subtitle'] as String? ?? '',
      narrator: map['narrator'] as String? ?? '',
      narratorRole: map['narratorRole'] as String? ?? '',
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
      durationLabel: map['durationLabel'] as String? ?? '',
      highlights:
          (map['highlights'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      xpReward: (map['xpReward'] as num?)?.toInt() ?? 25,
      audioUrl: map['audioUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'locationId': locationId,
      'title': title,
      'subtitle': subtitle,
      'narrator': narrator,
      'narratorRole': narratorRole,
      'durationSeconds': durationSeconds,
      'durationLabel': durationLabel,
      'highlights': highlights,
      'xpReward': xpReward,
      'audioUrl': audioUrl,
    };
  }

  PodcastEpisodeModel copyWith({
    String? id,
    String? locationId,
    String? title,
    String? subtitle,
    String? narrator,
    String? narratorRole,
    int? durationSeconds,
    String? durationLabel,
    List<String>? highlights,
    int? xpReward,
    String? audioUrl,
  }) {
    return PodcastEpisodeModel(
      id: id ?? this.id,
      locationId: locationId ?? this.locationId,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      narrator: narrator ?? this.narrator,
      narratorRole: narratorRole ?? this.narratorRole,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      durationLabel: durationLabel ?? this.durationLabel,
      highlights: highlights ?? this.highlights,
      xpReward: xpReward ?? this.xpReward,
      audioUrl: audioUrl ?? this.audioUrl,
    );
  }
}
