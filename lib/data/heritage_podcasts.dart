import '../models/podcast_model.dart';
import '../services/discovery_content_service.dart';

/// Curated heritage podcast episodes backed by bundled MP3 recordings in assets/audio/
const List<PodcastEpisodeModel> defaultStarterPodcasts = [
  // ---------------------------------------------------------------------------
  // SIGIRIYA (5 Episodes)
  // ---------------------------------------------------------------------------
  PodcastEpisodeModel(
    id: 'sigiriya_ep1',
    locationId: 'sigiriya',
    title: 'Episode 1: The Sky Palace of King Kashyapa',
    subtitle: 'Origins of the 5th-century rock fortress capital.',
    narrator: 'LankaQuest Audio Chronicle',
    narratorRole: 'Heritage Series',
    durationSeconds: 0,
    durationLabel: 'Episode 1',
    audioUrl: 'assets/audio/Sigiriya/ep1.mp3',
    highlights: [
      'King Kashyapa I relocated the royal capital from Anuradhapura to the 200-meter Sigiriya monolith in 477 CE.',
      'The summit hosted a complete palace complex with audience halls, terraces, and rock-cut cisterns.',
    ],
  ),
  PodcastEpisodeModel(
    id: 'sigiriya_ep2',
    locationId: 'sigiriya',
    title: 'Episode 2: The Mirror Wall & Ancient Graffiti',
    subtitle: 'Poems inscribed by centuries of visitors.',
    narrator: 'LankaQuest Audio Chronicle',
    narratorRole: 'Heritage Series',
    durationSeconds: 0,
    durationLabel: 'Episode 2',
    audioUrl: 'assets/audio/Sigiriya/ep2.mp3',
    highlights: [
      'Over 685 ancient Sinhala verses dating from the 6th to 14th centuries are preserved on the Mirror Wall.',
    ],
  ),
  PodcastEpisodeModel(
    id: 'sigiriya_ep3',
    locationId: 'sigiriya',
    title: 'Episode 3: Hydraulic Water Gardens',
    subtitle: 'Symmetrical fountains powered by gravity alone.',
    narrator: 'LankaQuest Audio Chronicle',
    narratorRole: 'Heritage Series',
    durationSeconds: 0,
    durationLabel: 'Episode 3',
    audioUrl: 'assets/audio/Sigiriya/ep3.mp3',
    highlights: [
      'Underground terracotta conduits feed limestone fountain plates that still activate during heavy rains.',
    ],
  ),
  PodcastEpisodeModel(
    id: 'sigiriya_ep4',
    locationId: 'sigiriya',
    title: 'Episode 4: The Sigiriya Frescoes',
    subtitle: 'Pigments, artistry, and royal cave paintings.',
    narrator: 'LankaQuest Audio Chronicle',
    narratorRole: 'Heritage Series',
    durationSeconds: 0,
    durationLabel: 'Episode 4',
    audioUrl: 'assets/audio/Sigiriya/ep4.mp3',
    highlights: [
      'Painted on plastered rock pockets using natural earth pigments preserved from monsoon winds.',
    ],
  ),
  PodcastEpisodeModel(
    id: 'sigiriya_ep5',
    locationId: 'sigiriya',
    title: 'Episode 5: The Lion Gate & Summit Ascent',
    subtitle: 'The monumental brick lion portal to the palace.',
    narrator: 'LankaQuest Audio Chronicle',
    narratorRole: 'Heritage Series',
    durationSeconds: 0,
    durationLabel: 'Episode 5',
    audioUrl: 'assets/audio/Sigiriya/ep5.mp3',
    highlights: [
      'The massive lion paws guarding the final staircase gave Sigiriya ("Lion Rock") its enduring name.',
    ],
  ),

  // ---------------------------------------------------------------------------
  // JETAVANARAMAYA (5 Episodes)
  // ---------------------------------------------------------------------------
  PodcastEpisodeModel(
    id: 'jetavana_ep1',
    locationId: 'jetavanaramaya',
    title: 'Episode 1: The Great Brick Monument',
    subtitle: 'How King Mahasen raised a 122-meter stupa.',
    narrator: 'LankaQuest Audio Chronicle',
    narratorRole: 'Heritage Series',
    durationSeconds: 0,
    durationLabel: 'Episode 1',
    audioUrl: 'assets/audio/Jethawanaramaya/ep1.mp3',
    highlights: [
      'Jetavanaramaya stood among the tallest structures in the ancient world upon completion in the 4th century CE.',
    ],
  ),
  PodcastEpisodeModel(
    id: 'jetavana_ep2',
    locationId: 'jetavanaramaya',
    title: 'Episode 2: 93 Million Baked Bricks',
    subtitle: 'Ancient masonry, mortar, and deep foundations.',
    narrator: 'LankaQuest Audio Chronicle',
    narratorRole: 'Heritage Series',
    durationSeconds: 0,
    durationLabel: 'Episode 2',
    audioUrl: 'assets/audio/Jethawanaramaya/ep2.mp3',
    highlights: [
      'Built on an 8.5-meter bedrock foundation engineered to bear millions of fired clay bricks.',
    ],
  ),
  PodcastEpisodeModel(
    id: 'jetavana_ep3',
    locationId: 'jetavanaramaya',
    title: 'Episode 3: Monastic Life in Anuradhapura',
    subtitle: 'The Jetavana Vihara community and scholarship.',
    narrator: 'LankaQuest Audio Chronicle',
    narratorRole: 'Heritage Series',
    durationSeconds: 0,
    durationLabel: 'Episode 3',
    audioUrl: 'assets/audio/Jethawanaramaya/ep3.mp3',
    highlights: [
      'Jetavanaramaya formed the heart of a vast monastic complex housing thousands of monks.',
    ],
  ),
  PodcastEpisodeModel(
    id: 'jetavana_ep4',
    locationId: 'jetavanaramaya',
    title: 'Episode 4: Excavations & Relics',
    subtitle: 'Archaeological discoveries around the stupa.',
    narrator: 'LankaQuest Audio Chronicle',
    narratorRole: 'Heritage Series',
    durationSeconds: 0,
    durationLabel: 'Episode 4',
    audioUrl: 'assets/audio/Jethawanaramaya/ep4.mp3',
    highlights: [
      'Excavations uncovered carved moonstones, guardstones, and rare ancient artefacts.',
    ],
  ),
  PodcastEpisodeModel(
    id: 'jetavana_ep5',
    locationId: 'jetavanaramaya',
    title: 'Episode 5: Conservation for the Future',
    subtitle: 'Preserving the world’s largest brick stupa today.',
    narrator: 'LankaQuest Audio Chronicle',
    narratorRole: 'Heritage Series',
    durationSeconds: 0,
    durationLabel: 'Episode 5',
    audioUrl: 'assets/audio/Jethawanaramaya/ep5.mp3',
    highlights: [
      'Modern archaeological teams stabilize ancient brickwork using traditional lime-based mortars.',
    ],
  ),

  // ---------------------------------------------------------------------------
  // PARAKRAMA SAMUDRA (4 Episodes)
  // ---------------------------------------------------------------------------
  PodcastEpisodeModel(
    id: 'parakrama_ep1',
    locationId: 'parakrama_samudra',
    title: 'Episode 1: The Sea of Parakrama',
    subtitle: 'King Parakramabahu’s 12th-century hydraulic marvel.',
    narrator: 'LankaQuest Audio Chronicle',
    narratorRole: 'Heritage Series',
    durationSeconds: 0,
    durationLabel: 'Episode 1',
    audioUrl: 'assets/audio/Parakrama Samudraya/ep1.mp3',
    highlights: [
      'Built by uniting five separate reservoirs to transform Polonnaruwa into an agricultural powerhouse.',
    ],
  ),
  PodcastEpisodeModel(
    id: 'parakrama_ep2',
    locationId: 'parakrama_samudra',
    title: 'Episode 2: Not a Single Drop Wasted',
    subtitle: 'The royal philosophy of water conservation.',
    narrator: 'LankaQuest Audio Chronicle',
    narratorRole: 'Heritage Series',
    durationSeconds: 0,
    durationLabel: 'Episode 2',
    audioUrl: 'assets/audio/Parakrama Samudraya/ep2.mp3',
    highlights: [
      'Ancient sluice gates (Bisokotuwa) regulated immense water pressure without damaging earth embankments.',
    ],
  ),
  PodcastEpisodeModel(
    id: 'parakrama_ep3',
    locationId: 'parakrama_samudra',
    title: 'Episode 3: Feeder Canals & Paddy Fields',
    subtitle: 'Sustaining the "Granary of the East".',
    narrator: 'LankaQuest Audio Chronicle',
    narratorRole: 'Heritage Series',
    durationSeconds: 0,
    durationLabel: 'Episode 3',
    audioUrl: 'assets/audio/Parakrama Samudraya/ep3.mp3',
    highlights: [
      'An intricate network of canals carried reservoir water across thousands of hectares of dry-zone farmland.',
    ],
  ),
  PodcastEpisodeModel(
    id: 'parakrama_ep4',
    locationId: 'parakrama_samudra',
    title: 'Episode 4: Living Heritage of Polonnaruwa',
    subtitle: 'How the reservoir still serves farmers today.',
    narrator: 'LankaQuest Audio Chronicle',
    narratorRole: 'Heritage Series',
    durationSeconds: 0,
    durationLabel: 'Episode 4',
    audioUrl: 'assets/audio/Parakrama Samudraya/ep4.mp3',
    highlights: [
      'Over 850 years later, Parakrama Samudra continues to irrigate rice fields and shelter wildlife.',
    ],
  ),

  // ---------------------------------------------------------------------------
  // SRI PADA / ADAM'S PEAK (4 Episodes)
  // ---------------------------------------------------------------------------
  PodcastEpisodeModel(
    id: 'sripada_ep1',
    locationId: 'sri_pada',
    title: 'Episode 1: The Sacred Mountain',
    subtitle: 'Reverence across centuries and traditions.',
    narrator: 'LankaQuest Audio Chronicle',
    narratorRole: 'Heritage Series',
    durationSeconds: 0,
    durationLabel: 'Episode 1',
    audioUrl: 'assets/audio/sri_padaya/ep1.mp3',
    highlights: [
      'Rising 2,243 meters in the central highlands, Sri Pada is one of Sri Lanka’s most sacred peaks.',
    ],
  ),
  PodcastEpisodeModel(
    id: 'sripada_ep2',
    locationId: 'sri_pada',
    title: 'Episode 2: Royal Pilgrimages & Inscriptions',
    subtitle: 'Kings Vijayabahu I and Nissanka Malla on the trail.',
    narrator: 'LankaQuest Audio Chronicle',
    narratorRole: 'Heritage Series',
    durationSeconds: 0,
    durationLabel: 'Episode 2',
    audioUrl: 'assets/audio/sri_padaya/ep2.mp3',
    highlights: [
      'Ancient monarchs granted villages and built resting shelters for pilgrims climbing the mountain.',
    ],
  ),
  PodcastEpisodeModel(
    id: 'sripada_ep3',
    locationId: 'sri_pada',
    title: 'Episode 3: The Night Ascent & Ira Sevaya',
    subtitle: 'Climbing by lantern light to see the triangular shadow.',
    narrator: 'LankaQuest Audio Chronicle',
    narratorRole: 'Heritage Series',
    durationSeconds: 0,
    durationLabel: 'Episode 3',
    audioUrl: 'assets/audio/sri_padaya/ep3.mp3',
    highlights: [
      'At dawn, the peak casts a famous geometric triangular shadow across the misty valley below.',
    ],
  ),
  PodcastEpisodeModel(
    id: 'sripada_ep4',
    locationId: 'sri_pada',
    title: 'Episode 4: Cloud Forest & River Headwaters',
    subtitle: 'Ecological significance of the Peak Wilderness.',
    narrator: 'LankaQuest Audio Chronicle',
    narratorRole: 'Heritage Series',
    durationSeconds: 0,
    durationLabel: 'Episode 4',
    audioUrl: 'assets/audio/sri_padaya/ep4.mp3',
    highlights: [
      'The surrounding Peak Wilderness Sanctuary feeds Sri Lanka’s major rivers, including the Mahaweli and Kelani.',
    ],
  ),
];

List<PodcastEpisodeModel> get heritagePodcastCatalog =>
    DiscoveryContentService.instance.podcasts;
