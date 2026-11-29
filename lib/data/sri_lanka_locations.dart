import '../models/location_model.dart';
import '../services/discovery_content_service.dart';

/// Flagship curated Sri Lankan locations dataset
/// Bundled starter dataset (10 verified sites) for 100% offline-first gameplay
final List<LocationModel> defaultStarterLocations = [
  // 1. History / Ancient Kingdoms
  const LocationModel(
    id: 'sigiriya',
    name: 'Sigiriya',
    sinhalaName: 'සීගිරිය',
    district: 'Matale',
    category: LocationCategory.history,
    latitude: 7.9570,
    longitude: 80.7603,
    historicalPeriod: '5th Century CE (Anuradhapura Era)',
    historicalFigures: ['King Kashyapa I'],
    description:
        'An ancient rock fortress selected by King Kashyapa for his new capital. He built his palace on top of the rock and decorated its sides with colorful frescoes and the massive Lion Gate.',
    difficulty: 'Medium',
    imageUrl: 'assets/images/sigiriya.jpg',
    arModel: 'sigiriya.glb',
  ),

  // 2. Archaeology
  const LocationModel(
    id: 'jetavanaramaya',
    name: 'Jetavanaramaya',
    sinhalaName: 'ජේතවනාරාමය',
    district: 'Anuradhapura',
    category: LocationCategory.archaeology,
    latitude: 8.3516,
    longitude: 80.4032,
    historicalPeriod: '3rd–4th Century CE',
    historicalFigures: ['King Mahasen'],
    description:
        'One of the tallest ancient brick structures in the ancient world, standing over 122 meters. Built by King Mahasen, this stupa was the third tallest monument in the world at the time of its completion.',
    difficulty: 'Hard',
    imageUrl: 'assets/images/jetavanaramaya.jpg',
    arModel: 'jetavanaramaya.glb',
  ),

  // 3. Rivers & Lakes
  const LocationModel(
    id: 'parakrama_samudra',
    name: 'Parakrama Samudra',
    sinhalaName: 'පරාක්‍රම සමුද්‍රය',
    district: 'Polonnaruwa',
    category: LocationCategory.riversAndLakes,
    latitude: 7.9150,
    longitude: 80.9850,
    historicalPeriod: '12th Century CE (Polonnaruwa Kingdom)',
    historicalFigures: ['King Parakramabahu the Great'],
    description:
        'The "Sea of Parakrama" is a massive shallow reservoir consisting of five separate reservoirs. King Parakramabahu famously decreed: "Let not even a single drop of water go into the ocean without serving the people."',
    difficulty: 'Easy',
    imageUrl: 'assets/images/parakrama_samudraya.jpg',
  ),

  // 4. Landmarks & Nature
  const LocationModel(
    id: 'sri_pada',
    name: "Adam's Peak (Sri Pada)",
    sinhalaName: 'ශ්‍රී පාදය',
    district: 'Ratnapura',
    category: LocationCategory.natureAndLandmarks,
    latitude: 6.8096,
    longitude: 80.4994,
    historicalPeriod: 'Sacred Since Antiquity',
    historicalFigures: ['King Vijayabahu I', 'King Nissanka Malla'],
    description:
        'A conical sacred mountain rising 2,243 meters in central Sri Lanka. Revered for centuries, it is known for the Sacred Footprint rock formation near the summit and its iconic sunrise shadow.',
    difficulty: 'Medium',
    imageUrl: 'assets/images/sripadaya.jpg',
  ),

  // 5. History / Kandyan Kingdom
  const LocationModel(
    id: 'dalada_maligawa',
    name: 'Temple of the Sacred Tooth Relic',
    sinhalaName: 'ශ්‍රී දළදා මාලිගාව',
    district: 'Kandy',
    category: LocationCategory.history,
    latitude: 7.2936,
    longitude: 80.6413,
    historicalPeriod: '16th Century CE (Kandyan Kingdom)',
    historicalFigures: ['King Vimaladharmasuriya I', 'King Sri Vikrama Rajasinha'],
    description:
        'Located in the royal palace complex of the former Kingdom of Kandy, Sri Dalada Maligawa houses the sacred Tooth Relic of the Buddha and is the centre of the annual Esala Perahera.',
    difficulty: 'Easy',
    imageUrl:
        'https://images.unsplash.com/photo-1586861635167-e5223aadc9fe?auto=format&fit=crop&w=800&q=80',
    arModel: LocationModel.daladaMaligawaArModel,
  ),

  // 6. History / Colonial Heritage
  const LocationModel(
    id: 'galle_fort',
    name: 'Galle Dutch Fort',
    sinhalaName: 'ගාල්ල කොටුව',
    district: 'Galle',
    category: LocationCategory.history,
    latitude: 6.0267,
    longitude: 80.2170,
    historicalPeriod: '16th–17th Century CE',
    historicalFigures: ['Portuguese & Dutch Builders'],
    description:
        'A fortified old city founded by the Portuguese in the 16th century and extensively rebuilt by the Dutch. Today it is a UNESCO World Heritage Site featuring ramparts, a lighthouse, and cobbled streets.',
    difficulty: 'Easy',
    imageUrl:
        'https://images.unsplash.com/photo-1552465011-b4e21bf6e79a?auto=format&fit=crop&w=800&q=80',
  ),

  // 7. Archaeology / Anuradhapura
  const LocationModel(
    id: 'ruwanwelisaya',
    name: 'Ruwanwelisaya',
    sinhalaName: 'රුවන්වැලිසෑය',
    district: 'Anuradhapura',
    category: LocationCategory.archaeology,
    latitude: 8.3500,
    longitude: 80.3964,
    historicalPeriod: '2nd Century BCE (Anuradhapura Era)',
    historicalFigures: ['King Dutugemunu'],
    description:
        'The Great Stupa built by King Dutugemunu around 140 BCE. Standing over 100 meters tall, its gleaming white dome and elephant wall remain among the most revered monuments of ancient Anuradhapura.',
    difficulty: 'Easy',
    imageUrl:
        'https://images.unsplash.com/photo-1628102491629-778571d893a3?auto=format&fit=crop&w=800&q=80',
  ),

  // 8. Archaeology / Birthplace of Buddhism in Sri Lanka
  const LocationModel(
    id: 'mihintale',
    name: 'Mihintale',
    sinhalaName: 'මිහින්තලේ',
    district: 'Anuradhapura',
    category: LocationCategory.archaeology,
    latitude: 8.3506,
    longitude: 80.5067,
    historicalPeriod: '3rd Century BCE (Anuradhapura Era)',
    historicalFigures: ['King Devanampiya Tissa', 'Mahinda Thera'],
    description:
        'A sacred mountain peak near Anuradhapura revered as the site where Mahinda Thera met King Devanampiya Tissa in 247 BCE, marking the introduction of Buddhism to Sri Lanka.',
    difficulty: 'Medium',
    imageUrl:
        'https://images.unsplash.com/photo-1589308078059-be1415eab4c3?auto=format&fit=crop&w=800&q=80',
  ),

  // 9. Archaeology / Polonnaruwa Rock Temple
  const LocationModel(
    id: 'gal_vihara',
    name: 'Gal Vihara',
    sinhalaName: 'ගල් විහාරය',
    district: 'Polonnaruwa',
    category: LocationCategory.archaeology,
    latitude: 7.9658,
    longitude: 81.0050,
    historicalPeriod: '12th Century CE (Polonnaruwa Kingdom)',
    historicalFigures: ['King Parakramabahu I'],
    description:
        'A magnificent rock temple in Polonnaruwa carved from a single granite cliff, featuring four monumental Buddha images in seated, standing, and reclining postures.',
    difficulty: 'Medium',
    imageUrl:
        'https://images.unsplash.com/photo-1588598198321-9735fd52455b?auto=format&fit=crop&w=800&q=80',
  ),

  // 10. Rivers & Lakes / Longest River
  const LocationModel(
    id: 'mahaweli_river',
    name: 'Mahaweli River (Peradeniya)',
    sinhalaName: 'මහවැලි ගඟ',
    district: 'Kandy',
    category: LocationCategory.riversAndLakes,
    latitude: 7.2695,
    longitude: 80.5955,
    historicalPeriod: 'Ancient & Modern Irrigation',
    historicalFigures: ['Ancient Hydraulic Engineers'],
    description:
        'At 335 km, the Mahaweli is the longest river in Sri Lanka. Flowing from the central highlands to Trincomalee Bay, it has sustained ancient kingdoms, royal gardens, and modern agriculture for millennia.',
    difficulty: 'Hard',
    imageUrl:
        'https://images.unsplash.com/photo-1544644181-1484b3fdfc62?auto=format&fit=crop&w=800&q=80',
  ),
];

/// Dynamically synced locations list (connected to Cloud Firestore via DiscoveryContentService)
/// Automatically falls back to [defaultStarterLocations] when offline or on first launch.
List<LocationModel> get sriLankaLocations =>
    DiscoveryContentService.instance.locations;
