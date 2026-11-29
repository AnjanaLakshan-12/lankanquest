import '../models/timeline_event_model.dart';
import '../models/difficulty_model.dart';

/// Curated verified Sri Lankan chronological history timeline events
final List<TimelineEventModel> sriLankaTimelineEvents = [
  const TimelineEventModel(
    id: 'evt_jetavana',
    title: 'Construction of Jetavanaramaya',
    periodDescription: '4th Century CE (c. 300 CE)',
    approximateYear: 300,
    historicalFigure: 'King Mahasen',
    locationName: 'Anuradhapura',
    fact: 'King Mahasen built Jetavanaramaya, which became the 3rd tallest ancient structure in the world after the Egyptian pyramids.',
  ),
  const TimelineEventModel(
    id: 'evt_sigiriya',
    title: 'Rise of the Sigiriya Rock Fortress',
    periodDescription: '5th Century CE (c. 477 CE)',
    approximateYear: 477,
    historicalFigure: 'King Kashyapa I',
    locationName: 'Sigiriya',
    fact: 'King Kashyapa established his mountain capital atop Sigiriya rock, crafting the famous frescoes and mirror wall.',
  ),
  const TimelineEventModel(
    id: 'evt_sripada',
    title: 'Royal Pilgrimage Paths to Sri Pada',
    periodDescription: '11th Century CE (c. 1070 CE)',
    approximateYear: 1070,
    historicalFigure: 'King Vijayabahu I',
    locationName: "Adam's Peak",
    fact: 'After liberating the island, King Vijayabahu I built shelters and rest houses along the pilgrimage routes to Sri Pada.',
  ),
  const TimelineEventModel(
    id: 'evt_parakrama',
    title: 'Creation of Parakrama Samudra',
    periodDescription: '12th Century CE (c. 1153 CE)',
    approximateYear: 1153,
    historicalFigure: 'King Parakramabahu the Great',
    locationName: 'Polonnaruwa',
    fact: 'King Parakramabahu built the legendary reservoir, declaring that not a drop of rain water should flow to the ocean without serving man.',
  ),
];

List<TimelineEventModel> timelineForDifficulty(Difficulty difficulty) =>
    switch (difficulty) {
      Difficulty.beginner => [
        sriLankaTimelineEvents[0],
        sriLankaTimelineEvents[1],
        sriLankaTimelineEvents[3],
      ],
      Difficulty.intermediate => List.of(sriLankaTimelineEvents),
      Difficulty.advanced => [
        ...sriLankaTimelineEvents,
        const TimelineEventModel(
          id: 'evt_kandy_1815',
          title: 'End of the independent Kandyan kingdom',
          periodDescription: '1815 CE',
          approximateYear: 1815,
          historicalFigure: 'Sri Vikrama Rajasinha',
          locationName: 'Kandy',
          fact: 'The Kandyan kingdom came under British rule in 1815.',
        ),
        const TimelineEventModel(
          id: 'evt_independence',
          title: 'Ceylon gains independence',
          periodDescription: '1948 CE',
          approximateYear: 1948,
          historicalFigure: 'D. S. Senanayake',
          locationName: 'Sri Lanka',
          fact: 'Ceylon gained independence from Britain in 1948.',
        ),
      ],
    };
