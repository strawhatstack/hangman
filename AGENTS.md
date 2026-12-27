# Project instructions — Ekansh ❤️ Alka Hangman

Build a polished, native iPad-only Hangman game for two people sharing one iPad. The app is private and must work fully offline.

## Product requirements
- Fixed player names: **Ekansh** and **Alka**. Never show a name-entry, registration, or login screen.
- Two-player pass-and-play on one iPad. A player manually enters a secret answer; the other player guesses. Alternate setter/guesser roles after each completed round. Default the first round to Ekansh setting the word for Alka.
- Categories: **Bollywood Movies**, **Cities**, and **Other**. Cities include Indian and international cities.
- Never select a random word. Do not ship a word bank or dictionary. The setter manually types every secret answer and may optionally enter a hint.
- Before guessing begins, show a handover screen that does not display the secret answer or hint to the guesser.
- Normalize the secret answer to uppercase. Support phrases and repeated letters. Spaces and punctuation are shown automatically and do not count as hidden letter positions. The guess keyboard is A–Z only.
- Automatically reveal every occurrence of A, E, I, O, and U at the start. Vowels do not count as mistakes.
- Display the full word/phrase in uppercase with blank slots for unrevealed consonant positions. A correct guess reveals every occurrence of that letter.
- Display the alphabet keyboard in sequence A–Z, laid out neatly in four rows (7, 7, 7, 5). Keep letters in their original positions.
- Keyboard key states: unused = warm ivory/pale neutral; automatically revealed vowels = muted sage green; correctly guessed consonants = muted sage green; incorrectly guessed consonants = muted pastel red. Used keys are disabled and cannot be selected twice.
- Display the word **HANGMAN** in uppercase. Each unique incorrect guess strikes through the next letter from left to right in muted red. Seven incorrect guesses complete the word and end the round.
- Use eight bundled illustration states from `Assets/HangmanStages/`: state 00 before mistakes, then states 01–07 for one through seven mistakes. At state 07 the character has X-shaped eyes. Keep the artwork's exact soft watercolor/kawaii aesthetic; do not replace it with a generic stick figure. The sprite sheet is also in `Assets/Hangman_Progression_SpriteSheet.png`.
- The optional hint becomes available once exactly two unrevealed A–Z letter positions remain. Keep it available while one or two positions remain until used or the round ends. The guesser chooses whether to reveal it. If no hint was entered, don't show an active hint button.
- A round is won when all A–Z letter positions are revealed. A round is lost after seven incorrect guesses. Show the answer at round end.
- Provide a cute/elegant/pastel visual language: lavender, blush pink, warm ivory, buttercream and sage; rounded cards/keys; subtle hearts, stars and flowers; readable high-contrast text; playful but not childish.
- Use category-themed, answer-neutral wallpapers: Bollywood/movie motifs for Bollywood Movies, a general worldwide cityscape for Cities, and a gentle scrapbook-style motif for Other. Do not reveal the chosen answer in the wallpaper. All wallpaper artwork must be bundled locally or drawn in SwiftUI; never fetch images from the internet.
- The Hangman figure is the only component that should use the specific watercolor gallows/character aesthetic in the progression artwork. The rest of the UI should be clean, cute and elegant, not a collage of that illustration.
- Add a simple score display for Ekansh and Alka and persist scores locally on this iPad only. A simple local store such as UserDefaults or a local SwiftData store is acceptable. Do not enable CloudKit.

## Offline and privacy constraints
- No backend, network calls, authentication, analytics, ads, remote APIs, cloud sync, CloudKit, or external runtime dependencies.
- All gameplay and artwork must work with Wi-Fi and cellular disabled.
- Store only the local scores and any locally needed settings. Do not upload or share content.

## Technical constraints
- Native SwiftUI, Swift, iPad-first responsive layout.
- Use clear model/view separation. Keep game rules in a testable model/view-model, not buried inside view code.
- Add unit tests for vowel auto-reveal, repeated letters, correct guesses, wrong guesses, duplicate-key prevention, hint unlock threshold, win condition, and seven-error loss condition.
- Support iPad portrait and landscape unless a clear usability issue requires otherwise. Make the keyboard comfortably tappable.
- Use accessible button labels and sufficient contrast.
- Do not add features that conflict with these requirements. Ask before introducing online services or changing core rules.

## Implementation workflow
- First inspect the existing Xcode project and the supplied art assets. Report the structure and planned screens briefly.
- Then implement the app in small, buildable increments. After each meaningful increment, build with Xcode and fix compile errors before continuing.
- Do not overwrite unrelated project files. Keep the project runnable at each stage.
- Use `Assets/HangmanStages/HangmanStage_00.png` through `HangmanStage_07.png` as the eight progression illustrations. Add them to the asset catalog or bundle them correctly.
- Treat the `Gameplay_Visual_Reference*.png` files as inspiration only; never use these full mockups as actual app screens or backgrounds.
