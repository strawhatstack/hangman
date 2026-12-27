# Hangman — Next Feature Update Specification

This document is the implementation brief for the existing native iPad Hangman app. It is an enhancement to the current working Xcode project, not a replacement project.

## Non-negotiable project constraints

- Keep the existing Xcode project, app target, bundle identifier, signing configuration, iPad-only target, and current working game.
- Displayed app name and branding should remain **Hangman**; keep the existing app icon.
- Native Swift / SwiftUI; minimum deployment target remains iOS 17.0.
- Core gameplay must remain fully offline. No backend, account system, analytics, cloud sync, external package, or required network access.
- Online lookups are optional helpers only. If offline, manual entry and gameplay must still work.
- Preserve the current four game sounds and eight Hangman illustration stages.
- Do not scrape IMDb, Google, or other websites, and do not automate extraction of webpage content.
- Keep answers and hints temporary/in-memory; do not persist secret answers or hints after a round.

## 1. Custom player names and match setup

- Replace hardcoded player labels with two editable names: Player 1 and Player 2.
- Prefill the text fields with the last-used names; initially use `Ekansh` and `Alka` as defaults.
- Persist only the last-used player names locally.
- Validate that both names are non-empty after trimming whitespace. Avoid silently changing the user's spelling/capitalization.
- The app title stays `HANGMAN`; player names are shown in match setup, scoreboard, round headers, and results.

## 2. Match length and alternating roles

- New Match screen asks for **rounds per player**, selectable from 1 through 10 inclusive.
- Total match rounds = `roundsPerPlayer * 2` (2–20 total).
- Player 1 sets the word in Round 1; Player 2 guesses.
- Roles alternate after each completed round. Thus each player sets and guesses exactly `roundsPerPlayer` times across a complete match.
- Show `ROUND X OF Y` prominently during challenge setup, handover, gameplay, and round results, where X is the current completed-round index plus one and Y is total match rounds.
- Show the setter and guesser names clearly.
- Completed round count increments only for a win, loss, or surrender. Aborted rounds do not increment it.

## 3. Round result, scoring, and final match result

- If the guesser correctly reveals all letters, the guesser wins the round and receives one match point.
- If the Hangman reaches seven incorrect guesses, the setter wins the round and receives one point.
- A confirmed surrender by the guesser awards the round to the setter; setter receives one point and the round counts as completed.
- At the end of every completed round, show the round winner, revealed answer, current score for both named players, and progress (for example, Round 3 of 8). Provide a clear Continue button for the next round.
- At the end of all `2 * roundsPerPlayer` completed rounds, show a full-screen match result:
  - higher score: `CONGRATULATIONS, [PLAYER NAME]! YOU WON!`
  - equal score: `IT'S A DRAW!`
- Add a celebratory full-screen animation (confetti, sparkles, floating balloons/stars) and use the existing victory sound where appropriate. Avoid replaying the same celebration sound multiple times during SwiftUI refreshes.
- Provide `Play Again` and return-to-home actions. For a rematch, prefill the last-used names and round count.

## 4. Surrender and abort controls

- Put a small overflow / three-dot menu on the gameplay screen.
- Include `Surrender Round` and `Abort Round` actions.
- Both actions must show a confirmation dialog before proceeding.
- Surrender is initiated by the current guesser. On confirmation: setter wins, gets one point, answer is revealed, the round counts as completed, and the normal round-result screen appears.
- Abort may be initiated by either player. On confirmation: no points are awarded, match progress and round number do not change, roles remain the same, and the setter is returned to challenge setup to enter a fresh word and optional hint for the same round.
- Aborting must not create a round-result winner screen or play win/loss audio.

## 5. Flower word separators

- In the masked-answer display, use a small, consistent pastel flower decoration at the beginning and end of the phrase, and between words.
- For N words, render exactly N+1 flowers: e.g. `🌸 WORD1 🌸 WORD2 🌸`.
- Prefer a small custom SwiftUI flower view using the app's pastel palette rather than a large emoji, so it remains aligned with the letter slots. If a custom vector view is impractical, use a small flower glyph consistently.
- Flowers and spaces are decorative separators, never guessable letters; they do not count as hidden positions and do not affect hint eligibility.
- Preserve uppercase display, automatic reveal of every A/E/I/O/U, and repeated-letter reveal behaviour.
- The hint unlocks only when exactly two actual letter positions remain hidden (ignore spaces and flowers).

## 6. Optional in-app online title lookup

### Bollywood Movies
- Keep manual movie-title entry.
- Add `Search on IMDb` as an optional action.
- Open IMDb search inside the Hangman app in an embedded `WKWebView` sheet/full-screen view with a clear `Back to Hangman` / `Done` action; do not launch the external Safari app.
- Prefill the IMDb search URL with the current text when available. Use URL-safe percent encoding.
- The player reviews the page and manually enters/confirms the correct title in the entry field after returning.
- Do not scrape IMDb or parse webpage results automatically.

### Cities
- Keep manual city-name entry; cities can be anywhere in the world.
- Add `Search City Online` using Google Search inside the same embedded in-app browser.
- Prefill the query with the current city text when available.
- Player manually enters/confirms the city name after returning.
- Do not scrape Google or automatically parse results.

### Offline and browser behaviour
- Search is optional. If there is no internet or the page fails to load, show a friendly message and keep manual entry usable.
- Add browser back, forward, reload, and Done controls if appropriate.
- Do not allow the web browser to affect the hidden answer or expose it to the guesser.

## 7. Optional reveal image for Movies and Cities

- During challenge setup for Bollywood Movies and Cities, allow the setter to attach an optional reveal image.
- Provide a local photo/file import path (prefer SwiftUI `PhotosPicker`; a file importer may also be offered). Optionally add an `Search Images Online` action that opens Google Images in the same in-app browser; the player can save an image to Photos/Files and then import it.
- The imported image must be copied into the app's own local storage (for example Application Support) before the round starts. Do not rely on a remote URL or temporary PhotosPicker data after setup.
- Keep the image hidden from the guesser during handover and gameplay.
- Only after a successful guess, show the selected movie poster/city image on the round-win celebration screen. If no image was attached, use a tasteful category-themed placeholder.
- Do not scrape image search results or automatically download arbitrary image URLs. The player explicitly selects/imports the image.
- The image should remain available offline for the result screen. Clean up temporary challenge images when a new challenge replaces them or the match ends, unless the app's existing architecture has a deliberate match-history image feature (do not add permanent image history without discussing it).
- For `Other`, use a neutral celebration image unless a future feature specifies custom images.

## 8. Background music and sound settings

Two new original WAV assets will be added to `MyApp/Sounds`:
- `background-music.wav` — a soft, original ambient loop.
- `ui-selection.wav` — a subtle two-note option-selection chime.

Keep the existing files `correct-letter.wav`, `incorrect-letter.wav`, `player-wins.wav`, and `player-loses.wav` intact.

### Background music
- Start automatically when the app is active/foregrounded, music enabled, and playback is not interrupted.
- Loop continuously and smoothly at a gentle default volume (approximately 20–30%).
- Pause when the app enters the background; resume when it becomes active again if enabled.
- Do not enable background audio mode; music must not keep playing after the app is backgrounded/closed.
- Handle audio interruptions and route changes gracefully.
- Keep music playback separate from short sound effects so the two do not interrupt each other.

### UI selection sound
- Play `ui-selection.wav` for discrete UI option selections: category selection, round-count selection, menu choices, confirmation choices, and primary navigation actions where appropriate.
- Do not play it for text typing, scrolling, or every letter-key guess. Letter guesses must continue using their existing correct/incorrect sounds only.
- Never play duplicate sounds because SwiftUI re-rendered a view.

### Settings and persistence
- Replace/upgrade the existing single sound control into two independent controls:
  - Background Music ON/OFF plus a volume slider.
  - Sound Effects ON/OFF (controls existing letter/win/loss effects and the new UI selection chime).
- Default both to ON. Save the preferences locally and restore them next launch.
- Keep accessible labels and clear visual states.

## 9. Architecture, tests, and acceptance criteria

- Keep game state/business rules separate from SwiftUI views.
- Prefer focused components/services: match model/state, local preferences, embedded browser, local reveal-image storage, background music player, and short SFX player.
- Keep audio side effects event-driven from the view model/action layer, never from view body rendering.
- Add/update unit tests for:
  - 1–10 rounds per player -> 2–20 total rounds.
  - role alternation and equal number of setter/guesser turns.
  - round progression and score awarding for guesser wins, setter wins, and surrender.
  - abort leaves score, round number, and roles unchanged.
  - final winner and draw calculation.
  - flower separators do not count as hidden letters or hint positions.
  - hint unlocks at exactly two hidden letter positions.
- Build the app and test target for iOS Simulator. Run unit tests on a concrete simulator if available.
- Report any build/test limitations clearly. Do not claim tests passed unless they actually ran.
- Preserve all existing gameplay, illustrations, audio effects, local scores, app icon, and app display name `Hangman`.

## Suggested implementation phases

1. Match foundation: custom names, 1–10 rounds per player, role alternation, round results, final match result/draw, surrender/abort, flower separators.
2. Online helpers and reveal image: embedded IMDb/Google search, optional local image import/caching, post-success reveal.
3. Audio experience: background music, music volume/toggle, UI selection sound, separate sound-effects toggle, lifecycle handling.
4. Polish and verification: visual refinement, edge cases, accessibility, unit tests, simulator build, physical-device install verification.
