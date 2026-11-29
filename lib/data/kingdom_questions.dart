import 'dart:math';

import '../models/kingdom_quiz_model.dart';
import '../models/difficulty_model.dart';
import 'kingdom_difficulty_questions.dart';

const kingdomQuestions = <KingdomQuestion>[
  KingdomQuestion(
    id: 'a_tree',
    kingdom: Kingdom.anuradhapura,
    prompt: 'Which sacred tree is famously associated with Anuradhapura?',
    answers: [
      'Jaya Sri Maha Bodhi',
      'A coconut palm',
      'A cinnamon tree',
      'A mango tree',
    ],
    correctIndex: 0,
    explanation: 'Jaya Sri Maha Bodhi grew from a branch of the Bodhi tree at Bodh Gaya, where the Buddha attained enlightenment.',
  ),
  KingdomQuestion(
    id: 'a_ruwanwelisaya',
    kingdom: Kingdom.anuradhapura,
    prompt: 'Which king is credited with building Ruwanwelisaya?',
    answers: [
      'Parakramabahu I',
      'Dutugemunu',
      'Sri Vikrama Rajasinha',
      'Vijayabahu I',
    ],
    correctIndex: 1,
    explanation: 'Ruwanwelisaya is associated with King Dutugemunu and remains one of Anuradhapura’s great stupas.',
  ),
  KingdomQuestion(
    id: 'a_jetavana',
    kingdom: Kingdom.anuradhapura,
    prompt: 'Which king built Jetavanaramaya?',
    answers: ['Nissanka Malla', 'Vijayabahu I', 'Mahasen', 'Devanampiya Tissa'],
    correctIndex: 2,
    explanation: 'King Mahasen commissioned Jetavanaramaya, a monumental brick stupa in Anuradhapura.',
    locationId: 'jetavanaramaya',
  ),
  KingdomQuestion(
    id: 'a_sanghamitta',
    kingdom: Kingdom.anuradhapura,
    prompt: 'Who brought the sacred Bodhi-tree branch to Sri Lanka?',
    answers: [
      'Queen Viharamahadevi',
      'King Kashyapa',
      'King Nissanka Malla',
      'Sanghamitta Theri',
    ],
    correctIndex: 3,
    explanation: 'Sanghamitta Theri brought the Bodhi-tree branch from India in the third century BCE.',
  ),
  KingdomQuestion(
    id: 'a_mihintale',
    kingdom: Kingdom.anuradhapura,
    prompt: 'Which site is traditionally associated with Mahinda Thera meeting King Devanampiya Tissa?',
    answers: ['Mihintale', 'Galle Fort', 'Kandy Lake', 'Yapahuwa'],
    correctIndex: 0,
    explanation: 'The traditional account places their meeting at Mihintale, a key site in the history of Buddhism in Sri Lanka.',
    locationId: 'mihintale',
  ),
  KingdomQuestion(
    id: 'a_abhayagiri',
    kingdom: Kingdom.anuradhapura,
    prompt: 'Which great monastic complex in Anuradhapura was founded by King Valagamba?',
    answers: ['Gal Vihara', 'Abhayagiri Vihara', 'Lankatilaka', 'Embekka Devale'],
    correctIndex: 1,
    explanation: 'King Valagamba founded Abhayagiri Vihara in the 1st century BCE; it became an international centre of Buddhist scholarship.',
  ),
  KingdomQuestion(
    id: 'a_samadhi',
    kingdom: Kingdom.anuradhapura,
    prompt: 'The famous Samadhi Buddha statue in Anuradhapura is carved from which stone?',
    answers: ['Marble', 'Sandstone', 'Dolomite granite', 'Coral limestone'],
    correctIndex: 2,
    explanation: 'The serene Samadhi Buddha statue in Mahamevnawa Park is sculpted from dolomite granite.',
  ),
  KingdomQuestion(
    id: 'a_lovamahapaya',
    kingdom: Kingdom.anuradhapura,
    prompt: 'What is Lovamahapaya in Anuradhapura commonly called in English?',
    answers: ['The Mirror Palace', 'The Stone Garden', 'The Lion Terrace', 'The Brazen Palace'],
    correctIndex: 3,
    explanation: 'Lovamahapaya was known as the Brazen Palace because its multi-storey roof was covered with bronze tiles.',
  ),
  KingdomQuestion(
    id: 'a_tissawewa',
    kingdom: Kingdom.anuradhapura,
    prompt: 'Which king is credited with constructing Tissa Wewa in Anuradhapura?',
    answers: ['Devanampiya Tissa', 'Kashyapa I', 'Sri Vikrama Rajasinha', 'Parakramabahu II'],
    correctIndex: 0,
    explanation: 'King Devanampiya Tissa built Tissa Wewa in the 3rd century BCE to supply water to the royal gardens and city.',
  ),
  KingdomQuestion(
    id: 'a_sigiriya_king',
    kingdom: Kingdom.anuradhapura,
    prompt: 'Which 5th-century ruler moved the royal capital from Anuradhapura to Sigiriya rock?',
    answers: ['King Mahasen', 'King Kashyapa I', 'King Dutugemunu', 'King Elara'],
    correctIndex: 1,
    explanation: 'King Kashyapa I built his fortified palace atop the Sigiriya monolith in the 5th century CE.',
    locationId: 'sigiriya',
  ),
  KingdomQuestion(
    id: 'p_reservoir',
    kingdom: Kingdom.polonnaruwa,
    prompt: 'Which reservoir is associated with King Parakramabahu I?',
    answers: [
      'Nuwara Wewa',
      'Parakrama Samudra',
      'Kandy Lake',
      'Basawakkulama',
    ],
    correctIndex: 1,
    explanation: 'Parakrama Samudra is a major irrigation reservoir associated with Parakramabahu I and the prosperity of Polonnaruwa.',
    locationId: 'parakrama_samudra',
  ),
  KingdomQuestion(
    id: 'p_gal',
    kingdom: Kingdom.polonnaruwa,
    prompt: 'What is Gal Vihara best known for?',
    answers: [
      'A wooden palace',
      'A coastal fortress',
      'Rock-carved Buddha statues',
      'A royal bathing lake',
    ],
    correctIndex: 2,
    explanation: 'Gal Vihara is celebrated for its Buddha figures carved into a granite rock face.',
  ),
  KingdomQuestion(
    id: 'p_vijaya',
    kingdom: Kingdom.polonnaruwa,
    prompt: 'Which king ended Chola rule in Sri Lanka in the 11th century?',
    answers: ['Mahasen', 'Dutugemunu', 'Sri Vikrama Rajasinha', 'Vijayabahu I'],
    correctIndex: 3,
    explanation: 'Vijayabahu I defeated the Cholas and established his royal capital at Polonnaruwa.',
  ),
  KingdomQuestion(
    id: 'p_previous',
    kingdom: Kingdom.polonnaruwa,
    prompt: 'Which major capital preceded Polonnaruwa?',
    answers: ['Anuradhapura', 'Kandy', 'Kotte', 'Gampola'],
    correctIndex: 0,
    explanation: 'Polonnaruwa succeeded Anuradhapura as a major royal capital of Sri Lanka.',
  ),
  KingdomQuestion(
    id: 'p_water',
    kingdom: Kingdom.polonnaruwa,
    prompt: 'What was a major purpose of the kingdom’s reservoirs and canals?',
    answers: [
      'Storing ocean salt',
      'Irrigating farmland',
      'Mining gemstones',
      'Building sea harbours',
    ],
    correctIndex: 1,
    explanation: 'Reservoirs stored water and canals carried it to farmland, supporting agriculture in the dry zone.',
    locationId: 'parakrama_samudra',
  ),
  KingdomQuestion(
    id: 'p_vatadage',
    kingdom: Kingdom.polonnaruwa,
    prompt: 'What was the Polonnaruwa Vatadage built to protect?',
    answers: [
      'A royal granary',
      'A small stupa housing sacred relics',
      'A naval dockyard',
      'A bronze library',
    ],
    correctIndex: 1,
    explanation: 'The circular Vatadage sheltered a sacred stupa with carved stone screens and guardstones.',
  ),
  KingdomQuestion(
    id: 'p_nissanka',
    kingdom: Kingdom.polonnaruwa,
    prompt: 'Which Polonnaruwa king commissioned the Rankoth Vehera and Hatadage?',
    answers: ['Nissanka Malla', 'Dutugemunu', 'Kashyapa I', 'Vimaladharmasuriya I'],
    correctIndex: 0,
    explanation: 'King Nissanka Malla (1187–1196 CE) built Rankoth Vehera, the largest stupa in Polonnaruwa.',
  ),
  KingdomQuestion(
    id: 'p_lankatilaka',
    kingdom: Kingdom.polonnaruwa,
    prompt: 'Lankatilaka Image House in Polonnaruwa is famous for its towering brick walls and what central statue?',
    answers: ['A seated granite Buddha', 'A reclining bronze Buddha', 'A colossal standing Buddha', 'A lion sculpture'],
    correctIndex: 2,
    explanation: 'Lankatilaka houses a monumental standing Buddha image framed by 17-meter-high brick walls.',
  ),
  KingdomQuestion(
    id: 'p_council',
    kingdom: Kingdom.polonnaruwa,
    prompt: 'What animal motifs famously line the base of King Parakramabahu’s Royal Council Chamber?',
    answers: ['Peacocks and cobras', 'Elephants and lions', 'Horses and swans', 'Deer and crocodiles'],
    correctIndex: 1,
    explanation: 'Rows of carved elephants and lions decorate the stone tiers of Parakramabahu’s Council Chamber.',
  ),
  KingdomQuestion(
    id: 'p_lotus',
    kingdom: Kingdom.polonnaruwa,
    prompt: 'What distinctive shape gives Nelum Pokuna in Polonnaruwa its name?',
    answers: ['A star', 'A crescent moon', 'A lotus flower', 'A conch shell'],
    correctIndex: 2,
    explanation: 'Nelum Pokuna (Lotus Pond) is a stone-stepped bathing pool carved in the shape of an eight-petalled lotus.',
  ),
  KingdomQuestion(
    id: 'k_relic',
    kingdom: Kingdom.kandy,
    prompt: 'Which sacred relic is housed at Sri Dalada Maligawa?',
    answers: [
      'A royal crown',
      'A Bodhi-tree branch',
      'The Buddha’s tooth relic',
      'A royal sword',
    ],
    correctIndex: 2,
    explanation: 'Sri Dalada Maligawa is the Temple of the Sacred Tooth Relic, a central place of Buddhist devotion in Kandy.',
  ),
  KingdomQuestion(
    id: 'k_last',
    kingdom: Kingdom.kandy,
    prompt: 'Who was the last king of Kandy?',
    answers: [
      'Rajasinghe II',
      'Vimaladharmasuriya I',
      'Kirti Sri Rajasinha',
      'Sri Vikrama Rajasinha',
    ],
    correctIndex: 3,
    explanation: 'Sri Vikrama Rajasinha was the last king of Kandy. His reign ended in 1815.',
  ),
  KingdomQuestion(
    id: 'k_procession',
    kingdom: Kingdom.kandy,
    prompt: 'Which annual procession in Kandy honours the sacred tooth relic?',
    answers: [
      'Kandy Esala Perahera',
      'Navam Perahera',
      'Duruthu Perahera',
      'Kataragama Perahera',
    ],
    correctIndex: 0,
    explanation: 'The Kandy Esala Perahera brings together the Temple of the Tooth and the city’s devales in a ceremonial procession.',
  ),
  KingdomQuestion(
    id: 'k_year',
    kingdom: Kingdom.kandy,
    prompt: 'In which year did the Kingdom of Kandy come under British rule?',
    answers: ['1948', '1815', '1505', '1658'],
    correctIndex: 1,
    explanation: 'British rule over Kandy began in 1815, bringing the island’s last independent kingdom to an end.',
  ),
  KingdomQuestion(
    id: 'k_name',
    kingdom: Kingdom.kandy,
    prompt: 'Which historical name is associated with Kandy?',
    answers: ['Anuradhapura', 'Vijithapura', 'Senkadagalapura', 'Polonnaruwa'],
    correctIndex: 2,
    explanation: 'Kandy is also known historically as Senkadagalapura, the hill-country royal capital.',
  ),
  KingdomQuestion(
    id: 'k_founder',
    kingdom: Kingdom.kandy,
    prompt: 'Which ruler established Kandy as a strong independent kingdom in 1592 CE and built the first Temple of the Tooth there?',
    answers: ['Vimaladharmasuriya I', 'Dutugemunu', 'Parakramabahu I', 'Mahasen'],
    correctIndex: 0,
    explanation: 'King Vimaladharmasuriya I secured Kandy’s independence and brought the Sacred Tooth Relic to the city.',
    locationId: 'dalada_maligawa',
  ),
  KingdomQuestion(
    id: 'k_lake',
    kingdom: Kingdom.kandy,
    prompt: 'Who commissioned the artificial Kandy Lake (Kiri Muhuda) in 1807?',
    answers: ['King Rajasinghe II', 'King Sri Vikrama Rajasinha', 'King Senarat', 'King Kirti Sri Rajasinha'],
    correctIndex: 1,
    explanation: 'Kandy Lake was created in 1807 by King Sri Vikrama Rajasinha next to the Temple of the Tooth.',
  ),
  KingdomQuestion(
    id: 'k_embekka',
    kingdom: Kingdom.kandy,
    prompt: 'Which Kandyan-era temple near Peradeniya is world-famous for its intricately carved wooden pillars?',
    answers: ['Embekka Devale', 'Dambulla Cave Temple', 'Kelaniya Raja Maha Vihara', 'Mihintale'],
    correctIndex: 0,
    explanation: 'Embekka Devale is celebrated for over 500 detailed wood carvings on its drummers’ hall pillars.',
  ),
  KingdomQuestion(
    id: 'k_convention',
    kingdom: Kingdom.kandy,
    prompt: 'What treaty was signed on 2 March 1815 between the British and the Kandyan chiefs?',
    answers: ['The Sitawaka Accord', 'The Galle Charter', 'The Kandyan Convention', 'The Colombo Treaty'],
    correctIndex: 2,
    explanation: 'The Kandyan Convention of 1815 formally ceded the Kingdom of Kandy to the British Crown.',
  ),
  KingdomQuestion(
    id: 'k_river',
    kingdom: Kingdom.kandy,
    prompt: 'Which major Sri Lankan river flows in a wide curve around the Peradeniya and Kandy region?',
    answers: ['Kelani River', 'Mahaweli River', 'Walawe River', 'Nilwala River'],
    correctIndex: 1,
    explanation: 'The Mahaweli River, Sri Lanka’s longest river, winds around Kandy and Peradeniya.',
    locationId: 'mahaweli_river',
  ),
];

/// A mixed session always includes every available kingdom.
List<KingdomQuestion> createKingdomQuiz(
  Kingdom? kingdom, {
  Random? random,
  Difficulty difficulty = Difficulty.intermediate,
}) {
  final rng = random ?? Random();
  final pool =
      [...kingdomQuestions, ...kingdomDifficultyQuestions]
          .where((q) => q.difficulty == difficulty)
          .where((q) => kingdom == null || q.kingdom == kingdom)
          .toList()
        ..shuffle(rng);
  if (kingdom != null) return pool.take(5).toList();
  final selected = Kingdom.values
      .map((k) => pool.firstWhere((q) => q.kingdom == k))
      .toList();
  selected.addAll(pool.where((q) => !selected.contains(q)).take(2).toList());
  return selected..shuffle(rng);
}
