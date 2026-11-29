import '../models/difficulty_model.dart';
import '../models/grade11_history_question_model.dart';

/// Standalone Grade 11 Sri Lankan & World History syllabus MCQ dataset (60 questions).
///
/// Split into 3 difficulty levels (20 Beginner, 20 Intermediate, 20 Advanced).
/// Completely isolated from interactive map data, coordinates, and 3D scenes.
const List<Map<String, dynamic>> grade11HistoryQuestionsJson = [
  // ═══════════════════════════════════════════════════════════════════════════
  // BEGINNER (20 Questions) — Core facts, key figures, dates & direct reforms
  // ═══════════════════════════════════════════════════════════════════════════
  {
    'id': 'g11_01',
    'level': 'beginner',
    'question':
        'Which primary administrative change introduced by the Colebrooke-Cameron Reforms of 1833 directly weakened the traditional Kandyan aristocracy?',
    'correctAnswer': 'The abolition of the Rajakariya system.',
    'distractors': [
      'The introduction of the Executive Committee system.',
      'The creation of the State Council with universal franchise.',
      'The establishment of the Waste Lands Ordinance.',
    ],
    'explanation':
        'The Colebrooke-Cameron Reforms of 1833 abolished the compulsory labor system known as Rajakariya, ending the traditional feudal control Kandyan chiefs held over peasant labor and unifying the island\'s administration.',
  },
  {
    'id': 'g11_02',
    'level': 'beginner',
    'question':
        'Why did British plantation owners heavily recruit South Indian Tamil laborers during the expansion of the coffee industry in Sri Lanka?',
    'correctAnswer':
        'Local peasants were reluctant to abandon paddy cultivation.',
    'distractors': [
      'South Indian laborers were exempt from colonial taxation.',
      'Local peasants were legally barred from working in the highlands.',
      'British law required all estate workers to be recruited from Madras.',
    ],
    'explanation':
        'Sinhalese villagers in the central highlands preferred maintaining their traditional subsistence paddy farming over harsh, low-paid estate labor. Planters therefore recruited impoverished rural workers from South India for a steady workforce.',
  },
  {
    'id': 'g11_12',
    'level': 'beginner',
    'question':
        'Which technological shift most directly accelerated the Industrial Revolution in 18th-century Britain?',
    'correctAnswer': 'The transition from water wheels to steam engines.',
    'distractors': [
      'The replacement of railways with canal transport networks.',
      'The widespread adoption of electric power in textile mills.',
      'The invention of the internal combustion engine for ships.',
    ],
    'explanation':
        'James Watt\'s improved steam engine freed factories from needing to be located beside fast-flowing rivers, allowing large-scale mechanized production in coal-rich urban centers and powering railways and steamships.',
  },
  {
    'id': 'g11_14',
    'level': 'beginner',
    'question':
        'Which immediate event triggered the outbreak of World War I in July 1914?',
    'correctAnswer': 'The assassination of Archduke Franz Ferdinand.',
    'distractors': [
      'The German invasion of neutral Belgium.',
      'The sinking of the British passenger liner Lusitania.',
      'The signing of the Treaty of Versailles.',
    ],
    'explanation':
        'The assassination of Archduke Franz Ferdinand, heir to the Austro-Hungarian throne, in Sarajevo on 28 June 1914 triggered a chain of European alliance obligations, leading Austria-Hungary to declare war on Serbia in July 1914.',
  },
  {
    'id': 'g11_16',
    'level': 'beginner',
    'question':
        'Which action by Germany in September 1939 caused Britain and France to officially declare war, starting World War II in Europe?',
    'correctAnswer': 'The invasion of Poland.',
    'distractors': [
      'The annexation of Austria (Anschluss).',
      'The occupation of the Sudetenland in Czechoslovakia.',
      'The bombing of London during the Blitz.',
    ],
    'explanation':
        'After signing a non-aggression pact with the Soviet Union, Germany invaded Poland on 1 September 1939, prompting Britain and France to honor their defense guarantee to Poland and declare war on Germany two days later.',
  },
  {
    'id': 'g11_18',
    'level': 'beginner',
    'question':
        'Which organ of the United Nations holds the primary responsibility for maintaining international peace and security, including authorizing peacekeeping operations?',
    'correctAnswer': 'The Security Council.',
    'distractors': [
      'The General Assembly.',
      'The International Court of Justice.',
      'The Economic and Social Council.',
    ],
    'explanation':
        'Under the UN Charter, the 15-member Security Council has primary responsibility for international peace and security, with the authority to impose sanctions, authorize military action, and deploy peacekeeping forces.',
  },
  {
    'id': 'g11_20',
    'level': 'beginner',
    'question':
        'Why did the British colonial government introduce the C.W.W. Kannangara Free Education reforms in 1945?',
    'correctAnswer':
        'To provide equal educational access from kindergarten to university.',
    'distractors': [
      'To restrict English-medium schooling to Colombo elites.',
      'To replace all local vernacular schools with missionary academies.',
      'To train Sri Lankan youth exclusively for plantation management.',
    ],
    'explanation':
        'Spearheaded by Education Minister C.W.W. Kannangara, the Free Education Act of 1945 abolished tuition fees from primary school through university and established Central Colleges (Madhya Maha Vidyalayas) so talented rural students could access higher education.',
  },
  {
    'id': 'g11_21',
    'level': 'beginner',
    'question':
        'In which year was the Kandyan Convention signed, bringing the entire island of Sri Lanka under British rule?',
    'correctAnswer': '1815.',
    'distractors': ['1796.', '1802.', '1833.'],
    'explanation':
        'On 2 March 1815, Kandyan chiefs and British Governor Robert Brownrigg signed the Kandyan Convention at the Magul Maduwa, ending the Nayakkar dynasty and ceding the Kandyan Kingdom to the British Crown.',
  },
  {
    'id': 'g11_22',
    'level': 'beginner',
    'question':
        'Who led the 1818 Uva-Wellassa rebellion against British colonial rule in the Kandyan provinces?',
    'correctAnswer': 'Keppetipola Disawe.',
    'distractors': [
      'Gongalegoda Banda.',
      'Puran Appu.',
      'Ehelepola Nilame.',
    ],
    'explanation':
        'Monarawila Keppetipola Disawe, originally sent by the British to suppress the uprising in Wellassa, joined the rebels and became the principal military leader of the 1818 independence struggle.',
  },
  {
    'id': 'g11_23',
    'level': 'beginner',
    'question':
        'Which plant disease devastated Sri Lanka\'s coffee plantations in the 1870s, leading to the rise of the tea industry?',
    'correctAnswer': 'Coffee leaf rust (Hemileia vastatrix).',
    'distractors': [
      'Tea blister blight.',
      'Root rot fungus.',
      'Coconut leaf beetle.',
    ],
    'explanation':
        'A fungal epidemic known as coffee leaf rust (Hemileia vastatrix) destroyed almost all coffee estates across the central highlands by the 1880s, forcing planters to switch to tea cultivation.',
  },
  {
    'id': 'g11_24',
    'level': 'beginner',
    'question':
        'Who established the first commercial tea plantation in Sri Lanka at Loolecondera Estate in 1867?',
    'correctAnswer': 'James Taylor.',
    'distractors': [
      'Sir Thomas Lipton.',
      'Edward Barnes.',
      'Robert Brownrigg.',
    ],
    'explanation':
        'Scottish planter James Taylor cleared 19 acres at Loolecondera Estate near Kandy in 1867 to plant tea, laying the foundation for Ceylon Tea as Sri Lanka\'s leading export crop.',
  },
  {
    'id': 'g11_25',
    'level': 'beginner',
    'question':
        'Which Buddhist leader represented Buddhism as the chief orator during the famous Panadura Debate of 1873?',
    'correctAnswer': 'Migettuwatte Gunananda Thero.',
    'distractors': [
      'Hikkaduwe Sri Sumangala Thero.',
      'Weliwita Sri Saranankara Thero.',
      'Wariyapola Sri Sumangala Thero.',
    ],
    'explanation':
        'Ven. Migettuwatte (Mohottiwatte) Gunananda Thero\'s eloquent arguments at the 1873 Panadura Debate energized the Buddhist revival and drew international attention to Sri Lanka.',
  },
  {
    'id': 'g11_26',
    'level': 'beginner',
    'question':
        'Which organization did Colonel Henry Steel Olcott help establish in 1880 to promote modern Buddhist schools in Sri Lanka?',
    'correctAnswer': 'The Buddhist Theosophical Society.',
    'distractors': [
      'The Ceylon National Congress.',
      'The Maha Bodhi Society.',
      'The Young Men\'s Buddhist Association.',
    ],
    'explanation':
        'Colonel Olcott founded the Buddhist Theosophical Society in Colombo in 1880, which went on to establish leading Buddhist schools including Ananda, Dharmaraja, and Mahinda Colleges.',
  },
  {
    'id': 'g11_27',
    'level': 'beginner',
    'question':
        'Which major democratic right was granted to all Sri Lankan men and women aged 21 and over for the first time in 1931?',
    'correctAnswer': 'Universal adult franchise.',
    'distractors': [
      'Full dominion independence.',
      'Free university education.',
      'Abolition of income tax.',
    ],
    'explanation':
        'Under the Donoughmore Constitution of 1931, Sri Lanka became one of the first countries in Asia to introduce universal adult suffrage, allowing all citizens over 21 to vote regardless of property or literacy.',
  },
  {
    'id': 'g11_28',
    'level': 'beginner',
    'question':
        'Who became the first Prime Minister of independent Ceylon (Sri Lanka) on 4 February 1948?',
    'correctAnswer': 'D.S. Senanayake.',
    'distractors': [
      'S.W.R.D. Bandaranaike.',
      'Sir John Kotelawala.',
      'Dudley Senanayake.',
    ],
    'explanation':
        'Don Stephen Senanayake, leader of the United National Party and chief architect of Sri Lanka\'s constitutional transition to independence, was sworn in as the nation\'s first Prime Minister in February 1948.',
  },
  {
    'id': 'g11_29',
    'level': 'beginner',
    'question':
        'Who became the world\'s first female Prime Minister when she took office in Sri Lanka in July 1960?',
    'correctAnswer': 'Sirimavo Bandaranaike.',
    'distractors': [
      'Chandrika Kumaratunga.',
      'Indira Gandhi.',
      'Vivienne Goonewardena.',
    ],
    'explanation':
        'Following the July 1960 general election victory of the Sri Lanka Freedom Party, Sirimavo Bandaranaike became the world\'s first elected female head of government.',
  },
  {
    'id': 'g11_30',
    'level': 'beginner',
    'question':
        'Which 1848 uprising in Sri Lanka was led by figures such as Gongalegoda Banda and Puran Appu?',
    'correctAnswer': 'The Matale Rebellion.',
    'distractors': [
      'The Uva-Wellassa Rebellion.',
      'The Jaffna Boycott.',
      'The Hartal of 1953.',
    ],
    'explanation':
        'Sparked by oppressive colonial taxes on dogs, guns, shops, and roads under Governor Torrington, peasants in Matale and Kurunegala rose up in 1848 under Gongalegoda Banda and Veera Puran Appu.',
  },
  {
    'id': 'g11_31',
    'level': 'beginner',
    'question':
        'In which year was the United Nations officially founded following the end of World War II?',
    'correctAnswer': '1945.',
    'distractors': ['1919.', '1939.', '1950.'],
    'explanation':
        'The United Nations Charter was signed in San Francisco in June 1945 and officially came into force on 24 October 1945 to replace the failed League of Nations.',
  },
  {
    'id': 'g11_32',
    'level': 'beginner',
    'question':
        'Which city hosts the main headquarters of the United Nations?',
    'correctAnswer': 'New York.',
    'distractors': ['Geneva.', 'London.', 'Paris.'],
    'explanation':
        'While specialized agencies operate in Geneva and The Hague, the United Nations headquarters, including the General Assembly Hall and Security Council chamber, is located in New York City.',
  },
  {
    'id': 'g11_33',
    'level': 'beginner',
    'question':
        'Which European country is recognized as the birthplace of the Industrial Revolution in the mid-18th century?',
    'correctAnswer': 'Great Britain.',
    'distractors': ['France.', 'Germany.', 'Spain.'],
    'explanation':
        'Great Britain\'s abundant coal and iron reserves, colonial trade wealth, naval power, and stable banking system enabled it to pioneer mechanized textile manufacturing and steam power in the 1760s.',
  },

  // ═══════════════════════════════════════════════════════════════════════════
  // INTERMEDIATE (20 Questions) — Cause-and-effect, reforms & socio-economic impact
  // ═══════════════════════════════════════════════════════════════════════════
  {
    'id': 'g11_03',
    'level': 'intermediate',
    'question':
        'Which critical outcome resulted from the Panadura Debate of 1873 for the Buddhist revival movement in Sri Lanka?',
    'correctAnswer': 'It convinced Henry Steel Olcott to visit Sri Lanka.',
    'distractors': [
      'It led to the immediate closure of all Christian missionary schools.',
      'It prompted the British Crown to declare Buddhism the state religion.',
      'It resulted in the signing of the Kandyan Convention.',
    ],
    'explanation':
        'Printed reports of Mohottiwatte Gunananda Thero\'s victory at the 1873 Panadura Debate reached the United States, inspiring Colonel Henry Steel Olcott and Helena Blavatsky to travel to Sri Lanka in 1880 to support Buddhist education.',
  },
  {
    'id': 'g11_04',
    'level': 'intermediate',
    'question':
        'How did Anagarika Dharmapala primarily encourage economic self-reliance among Sri Lankans during the temperance and nationalist movements?',
    'correctAnswer': 'By advocating the boycott of foreign goods and alcohol.',
    'distractors': [
      'By establishing state-owned tea and rubber plantations.',
      'By campaigning for higher British import tariffs on rice.',
      'By forming trade unions exclusively for urban railway workers.',
    ],
    'explanation':
        'Anagarika Dharmapala urged Sri Lankans to reject Western consumer habits, alcohol, and imported goods while supporting local industries, thrift, and moral discipline. His message linked cultural revival directly to national economic independence.',
  },
  {
    'id': 'g11_05',
    'level': 'intermediate',
    'question':
        'What major constitutional flaw in the Manning Reforms of 1924 led directly to the appointment of the Donoughmore Commission?',
    'correctAnswer':
        'The separation of power from responsibility in the council.',
    'distractors': [
      'The complete exclusion of Sri Lankans from the Legislative Council.',
      'The introduction of universal adult franchise for all citizens.',
      'The abolition of the Governor\'s veto power over legislation.',
    ],
    'explanation':
        'Under the Manning Reforms of 1924, unofficial Sri Lankan members held a legislative majority without executive authority, while British officials retained executive control without a legislative majority. This deadlock prompted the Donoughmore Commission.',
  },
  {
    'id': 'g11_10',
    'level': 'intermediate',
    'question':
        'What primary economic objective motivated the launch of the Accelerated Mahaweli Development Programme in 1977?',
    'correctAnswer': 'Expanding hydroelectricity and dry-zone irrigation.',
    'distractors': [
      'Nationalizing all foreign-owned tea and rubber estates.',
      'Replacing paddy farming with commercial cotton plantations.',
      'Constructing an island-wide railway network for export crops.',
    ],
    'explanation':
        'Condensed from a 30-year master plan into six years, the Accelerated Mahaweli Development Programme aimed to generate hydropower while irrigating vast areas of the dry zone to boost agricultural output and settle landless families.',
  },
  {
    'id': 'g11_11',
    'level': 'intermediate',
    'question':
        'How did the colonization schemes initiated by D.S. Senanayake in the 1930s address socio-economic challenges in Sri Lanka?',
    'correctAnswer':
        'By resettling wet-zone peasants in restored dry-zone tanks.',
    'distractors': [
      'By transferring plantation lands to urban industrial workers.',
      'By encouraging rural farmers to migrate to Colombo for factory jobs.',
      'By privatizing crown forests for foreign timber companies.',
    ],
    'explanation':
        'As Minister of Agriculture and Lands, D.S. Senanayake restored ancient irrigation tanks such as Minneriya and Parakrama Samudra to relieve severe landlessness and overpopulation in the wet zone while increasing domestic rice production.',
  },
  {
    'id': 'g11_13',
    'level': 'intermediate',
    'question':
        'How did the Industrial Revolution in Europe directly reshape Sri Lanka\'s economy during the 19th century?',
    'correctAnswer':
        'It increased European demand for tropical plantation crops.',
    'distractors': [
      'It turned Sri Lanka into a major exporter of manufactured textiles.',
      'It ended British interest in Sri Lanka\'s coastal ports and harbors.',
      'It caused traditional subsistence paddy farming to replace all exports.',
    ],
    'explanation':
        'Rapid industrialization and rising urban populations in Europe created strong demand for commodities like coffee, tea, rubber, and coconut products, transforming Sri Lanka from a subsistence agrarian society into an export-oriented plantation economy.',
  },
  {
    'id': 'g11_19',
    'level': 'intermediate',
    'question':
        'What major contribution did Sri Lanka make to the Non-Aligned Movement during the 1970s?',
    'correctAnswer':
        'Hosting the Fifth Non-Aligned Summit Conference in Colombo.',
    'distractors': [
      'Drafting the original 1955 Bandung Conference charter.',
      'Serving as the permanent headquarters of the movement\'s secretariat.',
      'Leading the military alliance of neutral Asian states.',
    ],
    'explanation':
        'In August 1976, Prime Minister Sirimavo Bandaranaike hosted the Fifth Non-Aligned Summit Conference in Colombo, strengthening Sri Lanka\'s diplomatic standing and advancing the Indian Ocean Peace Zone proposal.',
  },
  {
    'id': 'g11_34',
    'level': 'intermediate',
    'question':
        'How did the Colebrooke-Cameron Reforms of 1833 reorganize Sri Lanka\'s provincial administration?',
    'correctAnswer':
        'By unifying the Kandyan and maritime territories into five provinces.',
    'distractors': [
      'By dividing the island into nine autonomous ethnic kingdoms.',
      'By placing the Kandyan provinces under Indian Governor-General rule.',
      'By restoring the Dutch system of separate coastal commanderies.',
    ],
    'explanation':
        'Previously, the British governed the maritime regions and the Kandyan Kingdom separately. The 1833 reforms merged them into a single administrative unit divided into five provinces centered in Colombo.',
  },
  {
    'id': 'g11_35',
    'level': 'intermediate',
    'question':
        'What was the primary impact of the Waste Lands Ordinance of 1897 (and earlier Crown Lands Encroachment Ordinance of 1840) on Sri Lankan villagers?',
    'correctAnswer':
        'Uncultivated and chena lands without deeds were claimed by the Crown for plantations.',
    'distractors': [
      'Village farmers were given free freehold titles to all forest lands.',
      'British planters were banned from buying land above 3,000 feet.',
      'All estate lands were redistributed to landless paddy cultivators.',
    ],
    'explanation':
        'Because villagers rarely held written deeds for chena (shifting cultivation) and pasture lands, the British declared uncultivated land as Crown property and sold it cheaply to European plantation investors.',
  },
  {
    'id': 'g11_36',
    'level': 'intermediate',
    'question':
        'Why was the Ceylon National Congress (CNC) founded in 1919 under the leadership of Sir Ponnambalam Arunachalam?',
    'correctAnswer':
        'To unite Sinhalese and Tamil leaders in demanding constitutional reforms.',
    'distractors': [
      'To organize armed resistance against British plantation owners.',
      'To campaign exclusively for the abolition of universal franchise.',
      'To replace the Buddhist Theosophical Society in education.',
    ],
    'explanation':
        'Modeled partly on the Indian National Congress, the CNC brought together low-country Sinhalese, Kandyan, and Tamil elites to present a united front to the British for greater Sri Lankan representation in government.',
  },
  {
    'id': 'g11_37',
    'level': 'intermediate',
    'question':
        'How did the Sri Lankan Temperance Movement of the early 20th century contribute to the nationalist struggle?',
    'correctAnswer':
        'It mobilized ordinary citizens against colonial excise policy and Western habits.',
    'distractors': [
      'It persuaded the British Parliament to grant independence in 1915.',
      'It promoted the export of local arrack to European markets.',
      'It focused solely on banning tea and coffee cultivation.',
    ],
    'explanation':
        'By opposing the colonial government\'s expansion of taverns as a revenue source, leaders like D.S. Senanayake and F.R. Senanayake turned temperance rallies into mass platforms for political awareness and national pride.',
  },
  {
    'id': 'g11_38',
    'level': 'intermediate',
    'question':
        'Which major economic shift occurred in Sri Lanka under the 1977 open-economy reforms?',
    'correctAnswer':
        'Import controls were relaxed and Free Trade Zones were established.',
    'distractors': [
      'All private banks and textile factories were nationalized.',
      'Foreign investment was banned from the manufacturing sector.',
      'Sri Lanka withdrew from the International Monetary Fund.',
    ],
    'explanation':
        'Moving away from state-controlled import substitution, the 1977 government liberalized trade, encouraged foreign direct investment, and created Export Processing Zones such as Katunayake to boost garment and industrial exports.',
  },
  {
    'id': 'g11_39',
    'level': 'intermediate',
    'question':
        'What major change in executive power was introduced by the Second Republican Constitution of 1978?',
    'correctAnswer':
        'The creation of an Executive Presidency elected directly by the people.',
    'distractors': [
      'The restoration of the British Governor-General as head of state.',
      'The abolition of Parliament in favor of seven Executive Committees.',
      'The return of judicial appeals to the British Privy Council.',
    ],
    'explanation':
        'Replacing the Westminster-style prime ministerial system of 1972, the 1978 Constitution established a directly elected Executive President who served as both Head of State and Head of Government.',
  },
  {
    'id': 'g11_40',
    'level': 'intermediate',
    'question':
        'Which two major European alliance blocs faced each other at the outbreak of World War I in 1914?',
    'correctAnswer': 'The Triple Entente and the Central Powers.',
    'distractors': [
      'The Axis Powers and the Warsaw Pact.',
      'NATO and the League of Nations.',
      'The Holy Alliance and the Comintern.',
    ],
    'explanation':
        'Europe was polarized between the Triple Entente (Britain, France, and Russia) and the Central Powers (Germany, Austria-Hungary, and later the Ottoman Empire), turning a regional Balkan crisis into a continental war.',
  },
  {
    'id': 'g11_41',
    'level': 'intermediate',
    'question':
        'How did the harsh terms of the 1919 Treaty of Versailles contribute to the rise of extremism in Germany?',
    'correctAnswer':
        'Heavy reparations, territorial losses, and the War Guilt Clause fueled resentment.',
    'distractors': [
      'It immediately divided Germany into British and French colonies.',
      'It forced Germany to join the Soviet Union in 1920.',
      'It banned Germany from trading agricultural goods with Austria.',
    ],
    'explanation':
        'Article 231 forced Germany to accept sole responsibility for WWI, pay massive financial reparations, and cede territory, creating economic instability and nationalist anger that Adolf Hitler exploited.',
  },
  {
    'id': 'g11_42',
    'level': 'intermediate',
    'question':
        'How did the Great Depression of 1929 affect Sri Lanka\'s export-dependent economy?',
    'correctAnswer':
        'Prices of tea, rubber, and coconut fell sharply, causing widespread unemployment.',
    'distractors': [
      'Demand for Ceylon rubber doubled due to booming US car sales.',
      'Sri Lanka became the world\'s leading exporter of industrial steel.',
      'British planters raised estate wages by 50 percent to boost spending.',
    ],
    'explanation':
        'Because Sri Lanka relied heavily on exporting primary commodities to Western markets, the 1929 global crash collapsed tea and rubber prices, reduced government revenue, and led to severe rural hardship.',
  },
  {
    'id': 'g11_43',
    'level': 'intermediate',
    'question':
        'Why did Japanese forces launch the Easter Sunday air raid on Colombo and Trincomalee in April 1942?',
    'correctAnswer':
        'To cripple the British Eastern Fleet and Allied naval bases in the Indian Ocean.',
    'distractors': [
      'To support a local rebellion led by the Ceylon National Congress.',
      'To capture Sri Lanka\'s newly discovered oil fields.',
      'To force Sri Lanka to sign the Bandung Charter.',
    ],
    'explanation':
        'After capturing Singapore and Rangoon, the Imperial Japanese Navy attacked Colombo (5 April 1942) and Trincomalee (9 April 1942) to destroy British naval power and secure the eastern Indian Ocean.',
  },
  {
    'id': 'g11_44',
    'level': 'intermediate',
    'question':
        'Which social welfare measure introduced during the State Council era (1931–1947) significantly improved rural health in Sri Lanka?',
    'correctAnswer':
        'Anti-malaria campaigns and the expansion of free rural hospitals.',
    'distractors': [
      'Mandatory private health insurance for all paddy farmers.',
      'Closing Ayurvedic dispensaries in the dry zone.',
      'Limiting medical care exclusively to urban port workers.',
    ],
    'explanation':
        'Following the devastating 1934–1935 malaria epidemic, the State Council expanded rural clinics, maternal care, and DDT spraying after WWII, dramatically lowering infant and maternal mortality rates.',
  },
  {
    'id': 'g11_45',
    'level': 'intermediate',
    'question':
        'What was the core aim of the Gal Oya Development Scheme launched in 1949 shortly after independence?',
    'correctAnswer':
        'Multi-purpose river valley development for irrigation, flood control, and hydropower.',
    'distractors': [
      'Converting the eastern coast into an industrial coal mining belt.',
      'Replacing all ancient dry-zone tanks with concrete seawalls.',
      'Resettling urban Colombo residents in tea estates.',
    ],
    'explanation':
        'Inspired by the Tennessee Valley Authority, the Gal Oya scheme built the Senanayake Samudra reservoir in Ampara to control floods, irrigate thousands of acres of new farmland, and generate electricity.',
  },
  {
    'id': 'g11_46',
    'level': 'intermediate',
    'question':
        'How did the Agricultural Revolution in 18th-century Britain help trigger the Industrial Revolution?',
    'correctAnswer':
        'Higher food output and the Enclosure Acts freed rural labor for factory towns.',
    'distractors': [
      'It eliminated the need for coal and iron in British manufacturing.',
      'It banned British farmers from selling grain in cities.',
      'It forced factory owners to relocate all mills to rural villages.',
    ],
    'explanation':
        'New farming methods like crop rotation increased food supplies for a growing population, while the Enclosure Acts consolidated small farms, pushing displaced rural workers into industrial cities.',
  },

  // ═══════════════════════════════════════════════════════════════════════════
  // ADVANCED (20 Questions) — Constitutional clauses, historiography & global links
  // ═══════════════════════════════════════════════════════════════════════════
  {
    'id': 'g11_06',
    'level': 'advanced',
    'question':
        'Which feature of the Donoughmore Constitution of 1931 was specifically designed to prevent the dominance of a single ethnic party in government?',
    'correctAnswer': 'The Executive Committee system.',
    'distractors': [
      'The bicameral Parliament with a Senate.',
      'Communal representation with reserved ethnic seats.',
      'Section 29 (2) minority protection clauses.',
    ],
    'explanation':
        'The Donoughmore Constitution replaced communal electorates with territorial representation and divided State Council members into seven Executive Committees, each electing a minister. This structure encouraged cross-ethnic cooperation and prevented single-party dominance.',
  },
  {
    'id': 'g11_07',
    'level': 'advanced',
    'question':
        'Why did the Jaffna Youth Congress organize a boycott of the first State Council elections in 1931?',
    'correctAnswer':
        'They demanded full independence rather than partial self-rule.',
    'distractors': [
      'They opposed the introduction of universal adult franchise.',
      'They wanted to retain the 50:50 communal representation formula.',
      'They protested the abolition of the Legislative Council.',
    ],
    'explanation':
        'Inspired by the Indian independence movement\'s call for complete self-rule (Swaraj), the Jaffna Youth Congress viewed the Donoughmore reforms as inadequate half-measures. Consequently, four northern constituencies remained unrepresented until by-elections in 1934.',
  },
  {
    'id': 'g11_08',
    'level': 'advanced',
    'question':
        'Under the Soulbury Constitution of 1947, which provision was explicitly included to safeguard the rights of ethnic and religious minorities?',
    'correctAnswer': 'Section 29 (2) restricting discriminatory legislation.',
    'distractors': [
      'The reservation of half the Cabinet seats for minority groups.',
      'The creation of federal provincial councils with full autonomy.',
      'The establishment of a separate Upper House elected by minorities.',
    ],
    'explanation':
        'Section 29 (2) of the Soulbury Constitution prohibited Parliament from enacting laws that discriminated against or conferred special privileges on any community or religion. It served as the primary constitutional safeguard for minorities at independence.',
  },
  {
    'id': 'g11_09',
    'level': 'advanced',
    'question':
        'Which development occurred when Sri Lanka became a republic under the First Republican Constitution of 1972?',
    'correctAnswer': 'Appeals to the British Privy Council were abolished.',
    'distractors': [
      'The Executive Presidency was introduced as head of state.',
      'The country\'s name was changed from Sri Lanka to Ceylon.',
      'Proportional representation replaced the first-past-the-post system.',
    ],
    'explanation':
        'The 1972 Constitution severed remaining constitutional links with the British Crown, renaming the country the Republic of Sri Lanka and making the National State Assembly supreme. As a sovereign republic, judicial appeals to the British Privy Council were ended.',
  },
  {
    'id': 'g11_15',
    'level': 'advanced',
    'question':
        'Why did the League of Nations ultimately fail to prevent major international aggression during the 1930s?',
    'correctAnswer':
        'It lacked a standing military force to enforce resolutions.',
    'distractors': [
      'It was barred by its covenant from imposing economic sanctions.',
      'Britain and France refused to join the organization at its founding.',
      'It only admitted European nations and excluded Asian states.',
    ],
    'explanation':
        'Without an independent military force and weakened by the absence of major powers such as the United States, the League of Nations could not stop aggressive expansions by Japan, Italy, and Germany during the 1930s.',
  },
  {
    'id': 'g11_17',
    'level': 'advanced',
    'question':
        'How did Sri Lanka\'s strategic importance affect the island during World War II?',
    'correctAnswer':
        'It became the headquarters of the Allied South East Asia Command.',
    'distractors': [
      'It was occupied by Japanese forces throughout 1942.',
      'It remained strictly neutral and closed all ports to Allied ships.',
      'It was granted immediate full independence in 1942 for war support.',
    ],
    'explanation':
        'Following the fall of Singapore in 1942, Sri Lanka\'s central Indian Ocean location and Trincomalee harbor made it a vital Allied base, and Lord Louis Mountbatten established the South East Asia Command (SEAC) headquarters in Kandy.',
  },
  {
    'id': 'g11_47',
    'level': 'advanced',
    'question':
        'Why did the Colebrooke-Cameron Reforms abolish the Governor\'s Advisory Council and replace it with Executive and Legislative Councils in 1833?',
    'correctAnswer':
        'To curb the Governor\'s autocratic power and introduce limited representation.',
    'distractors': [
      'To grant immediate universal suffrage to all coastal towns.',
      'To place Sri Lanka\'s finances directly under the Kandyan Maha Nilame.',
      'To establish a federal Parliament with two elected houses.',
    ],
    'explanation':
        'Previously, the Governor wielded near-absolute authority. Establishing an Executive Council and a 15-member Legislative Council (including 6 unofficial members) introduced early checks on executive power and laid the groundwork for representative government.',
  },
  {
    'id': 'g11_48',
    'level': 'advanced',
    'question':
        'How did the British colonial response to the 1915 riots inadvertently accelerate Sri Lanka\'s independence movement?',
    'correctAnswer':
        'Martial law and the arrest of Sinhalese temperance leaders united nationalists.',
    'distractors': [
      'The British immediately dissolved the Legislative Council permanently.',
      'Governor Chalmers granted full dominion status in 1916.',
      'The riots led to the complete withdrawal of British troops from Colombo.',
    ],
    'explanation':
        'Harsh martial law, summary executions, and the imprisonment of respected leaders like D.S. Senanayake and F.R. Senanayake alienated moderates, prompting Sir Ponnambalam Ramanathan to defend them and inspiring unified nationalist demands.',
  },
  {
    'id': 'g11_49',
    'level': 'advanced',
    'question':
        'What constitutional demand was put forward by G.G. Ponnambalam and the All-Ceylon Tamil Congress before the Soulbury Commission in 1944?',
    'correctAnswer': 'The "50:50" balanced representation formula.',
    'distractors': [
      'Immediate abolition of all territorial constituencies.',
      'A rotational presidency between Sinhalese and Tamil leaders every year.',
      'Retention of British Crown Colony status indefinitely.',
    ],
    'explanation':
        'Fearing majoritarian dominance under territorial representation, G.G. Ponnambalam proposed reserving 50% of legislative seats for the majority community and 50% for all minorities combined, which the Soulbury Commission rejected in favor of Section 29(2).',
  },
  {
    'id': 'g11_50',
    'level': 'advanced',
    'question':
        'Why was the First Republican Constitution of 1972 criticized by minority political parties and constitutional scholars?',
    'correctAnswer':
        'It removed Section 29 (2) protections and abolished judicial review of legislation.',
    'distractors': [
      'It introduced proportional representation that favored small parties.',
      'It transferred all legislative power from Parliament to the Senate.',
      'It kept the British monarch as the constitutional Head of State.',
    ],
    'explanation':
        'By establishing the National State Assembly as the supreme instrument of state power, the 1972 Constitution abolished the Senate, ended post-enactment judicial review, and omitted the Section 29(2) minority safeguard.',
  },
  {
    'id': 'g11_51',
    'level': 'advanced',
    'question':
        'Why did the 1978 Constitution replace the British "first-past-the-post" electoral system with Proportional Representation (PR)?',
    'correctAnswer':
        'To align parliamentary seats more closely with each party\'s national vote share.',
    'distractors': [
      'To eliminate political parties and restore independent candidates only.',
      'To guarantee a two-thirds majority for the winning party automatically.',
      'To restrict voting rights to property owners in urban districts.',
    ],
    'explanation':
        'Under the first-past-the-post system, small swings in votes produced massive parliamentary majorities (as in 1970 and 1977). Proportional Representation aimed to produce fairer seat distribution and protect smaller parties.',
  },
  {
    'id': 'g11_52',
    'level': 'advanced',
    'question':
        'How did the Donoughmore Constitution\'s "Board of Ministers" differ from a standard British Cabinet?',
    'correctAnswer':
        'Ministers were elected by individual Executive Committees rather than chosen by a Prime Minister.',
    'distractors': [
      'All ministers were appointed solely from the British House of Lords.',
      'The Board of Ministers had no role in preparing the annual budget.',
      'Only members of the Senate could serve on the Board of Ministers.',
    ],
    'explanation':
        'Because there was no Prime Minister or party-based Cabinet under the 1931 Donoughmore model, the seven Committee Chairmen plus three British Officers of State formed the Board of Ministers, limiting collective cabinet responsibility.',
  },
  {
    'id': 'g11_53',
    'level': 'advanced',
    'question':
        'Why did Governor Manning\'s 1920 reforms fail to satisfy the Ceylon National Congress, leading to the 1924 revision?',
    'correctAnswer':
        'Unofficial members were still outnumbered or checked by official and nominated members.',
    'distractors': [
      'It introduced universal adult franchise without consulting the Congress.',
      'It abolished the post of Governor and created a republic.',
      'It excluded Colombo and Kandy from all territorial electorates.',
    ],
    'explanation':
        'Although the 1920 Manning Constitution created an unofficial majority in name, Governor-nominated members and official blocs meant elected Sri Lankans lacked real control, prompting protests that led to the 1924 Manning-Devonshire reforms.',
  },
  {
    'id': 'g11_54',
    'level': 'advanced',
    'question':
        'How did Otto von Bismarck\'s secret alliance diplomacy in the late 19th century contribute to the long-term causes of World War I?',
    'correctAnswer':
        'It locked European powers into rival mutual-defense treaties that escalated local disputes.',
    'distractors': [
      'It disarmed all European nations except Britain and Russia.',
      'It created a single unified European Parliament in Vienna.',
      'It forced France and Germany into a permanent military union.',
    ],
    'explanation':
        'Bismarck\'s alliance network to isolate France—and Kaiser Wilhelm II\'s later failure to renew the Reinsurance Treaty with Russia—divided Europe into rigid, competing military blocs where one localized spark triggered a continent-wide war.',
  },
  {
    'id': 'g11_55',
    'level': 'advanced',
    'question':
        'Which two 1930s crises most visibly exposed the League of Nations\' inability to restrain aggressive member states?',
    'correctAnswer':
        'Japan\'s invasion of Manchuria (1931) and Italy\'s invasion of Abyssinia (1935).',
    'distractors': [
      'The Russian Revolution (1917) and the Spanish Flu (1918).',
      'The Berlin Airlift (1948) and the Korean War (1950).',
      'The Suez Crisis (1956) and the Cuban Missile Crisis (1962).',
    ],
    'explanation':
        'In both Manchuria and Abyssinia, the League condemned the aggression and imposed weak or incomplete sanctions without military enforcement, encouraging fascist powers to withdraw and pursue further expansion.',
  },
  {
    'id': 'g11_56',
    'level': 'advanced',
    'question':
        'Why did the British policy of "Appeasement" at the 1938 Munich Conference fail to prevent World War II?',
    'correctAnswer':
        'Ceding the Sudetenland convinced Hitler that Britain and France would not fight to stop further expansion.',
    'distractors': [
      'It immediately triggered a Soviet invasion of Great Britain.',
      'It forced Germany to return Alsace-Lorraine to France.',
      'It disbanded the Czechoslovakian Parliament permanently in favor of the UN.',
    ],
    'explanation':
        'Prime Minister Neville Chamberlain\'s concession of Czechoslovakia\'s Sudetenland at Munich failed to satisfy Hitler, who occupied the rest of Czechoslovakia in March 1939 and invaded Poland six months later.',
  },
  {
    'id': 'g11_57',
    'level': 'advanced',
    'question':
        'What is the significance of the veto power held by the five permanent members (P5) of the UN Security Council?',
    'correctAnswer':
        'Any single permanent member can block a substantive resolution, even with majority support.',
    'distractors': [
      'The General Assembly can override a P5 veto with a simple majority.',
      'Veto power rotates alphabetically among all 193 member states every year.',
      'Only the Secretary-General can exercise a veto on peacekeeping missions.',
    ],
    'explanation':
        'Granted to the USA, USSR/Russia, UK, France, and China in 1945 to keep great powers inside the UN, the veto power frequently paralyzed Security Council action during Cold War rivalries.',
  },
  {
    'id': 'g11_58',
    'level': 'advanced',
    'question':
        'How did the 1955 Bandung Conference lay the foundation for the Non-Aligned Movement (NAM)?',
    'correctAnswer':
        'It united 29 Asian and African nations around anti-colonialism and independence from Cold War blocs.',
    'distractors': [
      'It created a joint military alliance to rival NATO and the Warsaw Pact.',
      'It merged the economies of India, Sri Lanka, and Indonesia into one currency.',
      'It formally dissolved the United Nations Security Council.',
    ],
    'explanation':
        'Co-sponsored by the Colombo Powers (including Sri Lanka), the Bandung Conference articulated ten principles of peaceful coexistence, paving the way for the formal launch of the Non-Aligned Movement in Belgrade in 1961.',
  },
  {
    'id': 'g11_59',
    'level': 'advanced',
    'question':
        'What key diplomatic proposal did Sri Lanka champion at the United Nations and Non-Aligned summits during the 1970s?',
    'correctAnswer':
        'Declaring the Indian Ocean a Zone of Peace free of superpower military rivalry.',
    'distractors': [
      'Closing the Suez Canal to all European commercial shipping.',
      'Establishing a permanent NATO naval base in Trincomalee.',
      'Partitioning Antarctica among Non-Aligned member states.',
    ],
    'explanation':
        'Proposed by Prime Minister Sirimavo Bandaranaike, the UN General Assembly adopted Resolution 2832 in 1971 declaring the Indian Ocean a Zone of Peace to prevent Cold War nuclear and naval escalation in the region.',
  },
  {
    'id': 'g11_60',
    'level': 'advanced',
    'question':
        'How did the 1956 Official Language Act ("Sinhala Only") reshape post-independence Sri Lankan politics?',
    'correctAnswer':
        'It fulfilled linguistic nationalism among the majority while deepening Tamil political grievances.',
    'distractors': [
      'It made English the sole official language of courts and Parliament.',
      'It immediately created a federal constitution with three official languages.',
      'It ended all communal tensions by introducing trilingual schooling nationwide.',
    ],
    'explanation':
        'Enacted under S.W.R.D. Bandaranaike\'s government, replacing English with Sinhala elevated vernacular-educated citizens but alienated Tamil-speaking communities, fueling decades of constitutional and political conflict.',
  },
];

/// Parsed, immutable list of all 60 Grade 11 Sri Lankan & World History quiz questions.
final List<Grade11HistoryQuestion> grade11HistoryQuestions = List.unmodifiable(
  grade11HistoryQuestionsJson.map(Grade11HistoryQuestion.fromJson),
);

/// Returns the 20 questions belonging to the specified [level].
List<Grade11HistoryQuestion> questionsForLevel(Difficulty level) =>
    List.unmodifiable(
      grade11HistoryQuestions.where((q) => q.level == level),
    );
