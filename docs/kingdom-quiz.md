# Kingdom Quiz

Play → Kingdom Quiz → Anuradhapura, Polonnaruwa, Kandy or All Kingdoms.
Each untimed session has five unique questions with shuffled answers. Mixed
sessions include all three kingdoms. Answers lock after selection, show the
correct answer and explain it. Existing landmark pages are linked where available.

Completed sessions earn 20 XP per correct answer. A perfect single-kingdom quiz
unlocks its Scholar badge. Completing a saved session advances the Kingdom Scholar
daily quest when it is in the day's rotation. Guests without a saved profile can
practice; the results explain that their rewards are not saved.

Rewards use an atomic transaction with an immutable receipt under
`users/{uid}/quizSessions/{sessionId}`. Retrying the same result cannot add XP twice.
Quiz completions never create landmark discoveries. The retry button retains the
session ID while the results screen is open.

## Backend rollout

The updated `firestore.rules` must be deployed for the new quiz receipt, badge IDs
and daily quest ID to save in the live app. Local implementation does not deploy
Firebase rules. Review the complete rules diff before deployment, especially when
other work is happening in the same checkout.

## Content references

The bank contains five questions per kingdom at each of three difficulty levels
(45 questions total). Historical names use common
English transliterations; accounts traditionally associated with a site are
described as traditions rather than archaeological certainties.

- UNESCO: [Anuradhapura](https://whc.unesco.org/en/list/200/),
  [Polonnaruwa](https://whc.unesco.org/en/list/201/),
  [Kandy](https://whc.unesco.org/en/list/450/).
- Sri Lanka Tourism: [Buddhist places](https://www.srilanka.travel/buddhist-places/attractions).
- Central Province Tourism: [Dalada Maligawa](https://tourism.cp.gov.lk/en/destination/kandy-district/dalada-maligawa).
- Temple of the Sacred Tooth Relic: [events](https://sridaladamaligawa.lk/events/).

## Validation

`flutter test test/kingdom_quiz_test.dart test/game_progress_test.dart`

`firebase emulators:exec --only firestore --project demo-lankaquest "node scripts/test-kingdom-quiz-rules.mjs"`
