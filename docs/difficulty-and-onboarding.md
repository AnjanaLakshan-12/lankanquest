# Difficulty and starter challenge

New email accounts choose Beginner, Intermediate, Advanced, or Help me choose
during signup. Newly created Google and guest profiles also enter the starter
flow. Existing profiles without an explicit starter completion also see the flow
on their next sign-in. Their current Intermediate gameplay preference is preserved
until they choose a level. Difficulty is separate from the XP-based player level.

The starter flow offers six untimed activities: two history questions, two
landmark photographs, one map pin, and one three-event timeline. A player can
skip, accept the suggested level, or select another. Completed activities are
saved before advancing, so an interrupted first-time challenge resumes. No XP,
badges or discoveries are awarded by the assessment.

Correct answers score two placement points, or one when a hint was used;
incorrect answers score zero. After six activities, 10–12 suggests Advanced,
6–9 Intermediate, and 0–5 Beginner. These are initial product thresholds, not a
validated assessment of historical ability. The player makes the final choice.

## Game settings

| Game | Beginner | Intermediate | Advanced |
| --- | --- | --- | --- |
| Map | 60 s, 75 km, visible district hint | 30 s, 45 km | 30 s, 20 km, shorter opening clue |
| Photo | 30 s, full image, district clue | 20 s, full image | 20 s, cropped image until answered |
| Timeline | 3 events with period hints | Original 4 events | 6 events without opening date hints |
| Kingdom Quiz | Introductory bank with optional learning clues | Original bank | Comparison and inference bank |
| Multiplayer | Host-selected map settings | Host-selected map settings | Host-selected map settings |

The quiz now has 45 questions: five for each kingdom at each difficulty. Each
session selects five unique questions; mixed sessions cover all three kingdoms.
The landmark catalog's Easy/Medium/Hard tags prioritize easier sites first for
Beginner and harder sites first for Advanced. All sites remain available.
XP rules are unchanged; speed bonuses use half of the chosen time allowance.

Difficulty is confirmed before launching each solo game. Other entry points use
the saved preference. Replay preserves the selected level. Play also offers an
optional starter challenge for existing users. Accepting or skipping that
challenge sets the starting level for all games; per-game choices can then differ.

The last five results per game are saved. Four successful attempts out of five
suggest trying the next level; this never changes difficulty automatically.
A quiz attempt succeeds at 4/5 or better; map/photo rounds and timelines use
their normal success condition. Changing a game's level clears its result window.

Multiplayer stores difficulty on the room, defaults older rooms to Intermediate,
and prevents changing the setting after room creation. All participants use the
same timer and tolerance, independent of their personal difficulty preferences.

## Persistence and rollout

`users/{uid}.learning` contains `startingLevel`, `onboardingComplete`, `onboardingVersion`, `choiceMade`,
`games`, `assessment` and `recentResults`. Saved-profile parsing remains compatible
with missing settings. Only finishing or explicitly skipping writes
`onboardingVersion: 1`, allowing subsequent sign-ins to go straight to Home.
Earlier completed six-activity assessments are recognized; the former implicit
completion flag on untouched profiles is not. Previously skipped profiles without
the new marker will see the prompt once more. Save failures keep the current screen
available for retry.

Deploy the updated `firestore.rules` before distributing the app: old rules do not
accept the new profile field during signup. This task does not deploy rules or
publish the app. Map tiles still require connectivity, as in the existing games.

## Checks

`flutter test test/difficulty_test.dart test/kingdom_quiz_test.dart test/auth_restoration_test.dart test/game_progress_test.dart`

`firebase emulators:exec --only firestore --project demo-lankaquest "node scripts/test-difficulty-rules.mjs"`

The emulator script also runs the existing Kingdom Quiz reward-rule checks.
