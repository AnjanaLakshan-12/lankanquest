import 'package:flutter/material.dart';

import '../config/app_colors.dart';

class AvatarOption {
  final String id;
  final String name;
  final String role;
  final String emoji;
  final IconData icon;
  final Color primaryColor;
  final String lore;
  final int requiredLevel;

  const AvatarOption({
    required this.id,
    required this.name,
    required this.role,
    required this.emoji,
    required this.icon,
    required this.primaryColor,
    required this.lore,
    this.requiredLevel = 1,
  });
}

/// Catalog of historical Sri Lankan Explorer Avatars
const List<AvatarOption> lankaQuestAvatars = [
  AvatarOption(
    id: 'avatar_scout',
    name: 'Island Navigator',
    role: 'Wilderness Scout',
    emoji: '🧭',
    icon: Icons.explore_rounded,
    primaryColor: AppColors.primaryLight,
    lore: 'Master of hidden rainforest trails, river crossings, and mountain passes.',
    requiredLevel: 1,
  ),
  AvatarOption(
    id: 'avatar_king',
    name: 'Parakramabahu',
    role: 'The Great Builder',
    emoji: '👑',
    icon: Icons.castle_rounded,
    primaryColor: AppColors.accentGold,
    lore: '"Not even a drop of rain shall flow into the ocean without serving man."',
    requiredLevel: 1,
  ),
  AvatarOption(
    id: 'avatar_sigiriya',
    name: 'Sigiriya Maiden',
    role: 'Royal Fresco Artist',
    emoji: '🪷',
    icon: Icons.palette_rounded,
    primaryColor: Color(0xFFF59E0B),
    lore: 'Painted the world-renowned 5th-century frescoes upon the sheer rock face.',
    requiredLevel: 2,
  ),
  AvatarOption(
    id: 'avatar_guard',
    name: 'Citadel Sentinel',
    role: 'Ancient Royal Guard',
    emoji: '🗡️',
    icon: Icons.shield_rounded,
    primaryColor: Color(0xFFEF4444),
    lore: 'Defender of the Sacred Tooth Relic and the royal palaces of Anuradhapura.',
    requiredLevel: 3,
  ),
  AvatarOption(
    id: 'avatar_chronicler',
    name: 'Mahavamsa Sage',
    role: 'Island Historian',
    emoji: '📜',
    icon: Icons.auto_stories_rounded,
    primaryColor: Color(0xFF8B5CF6),
    lore: 'Scribe of ancient palm-leaf ola manuscripts recording Sri Lanka’s epic past.',
    requiredLevel: 4,
  ),
  AvatarOption(
    id: 'avatar_archaeologist',
    name: 'Master Archaeologist',
    role: 'Relic Excavator',
    emoji: '🏛️',
    icon: Icons.travel_explore_rounded,
    primaryColor: Color(0xFF06B6D4),
    lore: 'Unearthing hidden stone inscriptions, moonstones, and lost hydraulic wonders.',
    requiredLevel: 5,
  ),
];

/// Unlockable Player Titles for students
const List<String> availablePlayerTitles = [
  'Explorer',
  'Sigiriya Rock Climber',
  'Kandyan Heritage Scholar',
  'Ancient Cartographer',
  'Citadel Guardian',
  'Lankan Lore Master',
];
