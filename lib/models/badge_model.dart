import 'package:flutter/material.dart';

import '../config/app_colors.dart';
import 'kingdom_quiz_model.dart';

enum BadgeTier { bronze, silver, gold, legendary }

extension BadgeTierExtension on BadgeTier {
  String get label {
    switch (this) {
      case BadgeTier.bronze:
        return 'Bronze';
      case BadgeTier.silver:
        return 'Silver';
      case BadgeTier.gold:
        return 'Gold';
      case BadgeTier.legendary:
        return 'Legendary';
    }
  }

  Color get color {
    switch (this) {
      case BadgeTier.bronze:
        return const Color(0xFFCD7F32);
      case BadgeTier.silver:
        return const Color(0xFF94A3B8);
      case BadgeTier.gold:
        return const Color(0xFFF59E0B);
      case BadgeTier.legendary:
        return const Color(0xFF8B5CF6);
    }
  }

  List<Color> get gradientColors {
    switch (this) {
      case BadgeTier.bronze:
        return const [Color(0xFFB87333), Color(0xFFE5A65D)];
      case BadgeTier.silver:
        return const [Color(0xFF64748B), Color(0xFFCBD5E1)];
      case BadgeTier.gold:
        return const [Color(0xFFD97706), Color(0xFFFDE68A)];
      case BadgeTier.legendary:
        return const [Color(0xFF6D28D9), Color(0xFFC084FC)];
    }
  }
}

class BadgeModel {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String category; // 'Exploration', 'History', 'Skill', 'Social'
  final BadgeTier tier;
  final int xpReward;
  final String lore;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  const BadgeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    this.color = AppColors.accentGold,
    this.category = 'Exploration',
    this.tier = BadgeTier.bronze,
    this.xpReward = 50,
    this.lore = '',
    this.isUnlocked = false,
    this.unlockedAt,
  });

  BadgeModel copyWith({bool? isUnlocked, DateTime? unlockedAt}) {
    return BadgeModel(
      id: id,
      title: title,
      description: description,
      icon: icon,
      color: color,
      category: category,
      tier: tier,
      xpReward: xpReward,
      lore: lore,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }
}

/// Official LankaQuest Badge & Royal Honors Catalog
final List<BadgeModel> lankaQuestBadgeCatalog = [
  for (final kingdom in Kingdom.values)
    BadgeModel(
      id: kingdom.badgeId,
      title: '${kingdom.label} Scholar',
      description:
          'Answer all 5 questions correctly in a ${kingdom.label} quiz.',
      icon: Icons.castle_outlined,
      color: AppColors.primary,
      category: 'History',
      tier: BadgeTier.gold,
      xpReward: 0,
      lore: 'Explore the rulers, places and stories of ${kingdom.label}.',
    ),
  const BadgeModel(
    id: 'first_discovery',
    title: 'First Discovery',
    description:
        'Discover your very first historical site on the Sri Lanka map.',
    icon: Icons.explore_rounded,
    color: Color(0xFFCD7F32),
    category: 'Exploration',
    tier: BadgeTier.bronze,
    xpReward: 50,
    lore: 'Every great journey across ancient Ceylon begins with a single step into the unknown.',
  ),
  const BadgeModel(
    id: 'geo_explorer',
    title: 'Geography Explorer',
    description:
        'Uncover ancient landmarks across 3+ distinct provinces of Sri Lanka.',
    icon: Icons.public_rounded,
    color: Color(0xFF94A3B8),
    category: 'Exploration',
    tier: BadgeTier.silver,
    xpReward: 100,
    lore: 'From the northern Jaffna peninsula to the southern maritime citadels, Ceylon reveals its secrets to true cartographers.',
  ),
  const BadgeModel(
    id: 'speed_finder',
    title: 'Lightning Navigator',
    description:
        'Accurately locate a landmark with more than 15 seconds remaining.',
    icon: Icons.bolt_rounded,
    color: Color(0xFFF59E0B),
    category: 'Skill',
    tier: BadgeTier.gold,
    xpReward: 120,
    lore:
        'Ancient royal messengers ran between kingdoms with the speed of wind.',
  ),
  const BadgeModel(
    id: 'chronology_master',
    title: 'Timeline Master',
    description: 'Arrange ancient kingdoms and royal eras in flawless chronological order.',
    icon: Icons.history_edu_rounded,
    color: Color(0xFFF59E0B),
    category: 'History',
    tier: BadgeTier.gold,
    xpReward: 150,
    lore: 'The Mahavamsa records thousands of years of royal bloodlines. Only a true sage can weave them in sequence.',
  ),
  const BadgeModel(
    id: 'photo_detective',
    title: 'Archaeology Detective',
    description: 'Identify heritage ruins strictly from photographic architectural clues.',
    icon: Icons.camera_alt_rounded,
    color: Color(0xFF94A3B8),
    category: 'Skill',
    tier: BadgeTier.silver,
    xpReward: 100,
    lore: 'Every carved moonstone and stone pillar bears the distinctive fingerprint of ancient craftsmen.',
  ),
  const BadgeModel(
    id: 'multiplayer_champion',
    title: 'Duel Challenger',
    description:
        'Host or battle a friend in a live 1v1 history multiplayer match.',
    icon: Icons.sports_kabaddi_rounded,
    color: Color(0xFFCD7F32),
    category: 'Social',
    tier: BadgeTier.bronze,
    xpReward: 75,
    lore: 'Honor is forged when two explorers test their wit in the arena of kings.',
  ),
  const BadgeModel(
    id: 'streak_keeper',
    title: 'Flame Guardian',
    description: 'Maintain a 3-day consecutive login expedition streak without letting the flame die.',
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFF94A3B8),
    category: 'Skill',
    tier: BadgeTier.silver,
    xpReward: 100,
    lore: 'The sacred flame in the Temple of the Tooth has burned continuously through centuries of kingdoms.',
  ),
  const BadgeModel(
    id: 'sigiriya_vanguard',
    title: 'Sigiriya Vanguard',
    description: 'Inspect the 3D AR fortress model and discover all hidden summit hotspots.',
    icon: Icons.view_in_ar_rounded,
    color: Color(0xFFF59E0B),
    category: 'Exploration',
    tier: BadgeTier.gold,
    xpReward: 200,
    lore: 'King Kashyapa engineered his palace high upon the rock monolith, guarded by the sculpted lion paws.',
  ),
  const BadgeModel(
    id: 'podcast_scholar',
    title: 'Audio Chronicler',
    description: 'Listen to a complete heritage podcast episode and absorb the archaeological findings.',
    icon: Icons.headset_mic_rounded,
    color: Color(0xFF94A3B8),
    category: 'History',
    tier: BadgeTier.silver,
    xpReward: 100,
    lore: 'Ancient oral traditions preserved stories of the Sinhala kings before the first ola leaf books were written.',
  ),
  const BadgeModel(
    id: 'lanka_master',
    title: 'Lanka Grandmaster',
    description: 'Reach Level 5 and prove supreme mastery of Sri Lankan heritage and geography.',
    icon: Icons.workspace_premium_rounded,
    color: Color(0xFF8B5CF6),
    category: 'Exploration',
    tier: BadgeTier.legendary,
    xpReward: 500,
    lore: 'Only the greatest explorers who have unraveled the full tapestry of Ceylon earn the title of Grandmaster.',
  ),
];
