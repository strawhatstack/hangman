# First prompt to paste into Codex

Read `AGENTS.md` completely and inspect the supplied `Assets` folder. I want you to build the first working version of this native SwiftUI iPad app in the open Xcode project.

Before editing, briefly tell me:
1. what files are already in the Xcode project,
2. where you will put the game model, views, and tests,
3. how you will import the eight Hangman stage images,
4. the order in which you will implement the screens.

Then proceed without waiting for another message. Build a working vertical slice with:
- a home screen showing fixed names EKANSH ❤️ ALKA,
- a challenge setup screen with category picker, manual secret-answer entry, and optional hint,
- a handover screen that hides the answer,
- a playable guessing screen with automatic vowels, uppercase A–Z keyboard, green correct keys, red incorrect keys, HANGMAN strike-through tracking, the supplied eight-stage Hangman artwork, and hint unlock at two hidden letter positions,
- win/loss screen showing the answer and updated local score.

Use no random dictionary and no network/cloud services. Keep all game state local to the app. Alternate setter/guesser roles, starting with Ekansh as setter and Alka as guesser. Add unit tests for the game rules. Build the project and fix all compile errors. If you encounter a missing simulator or signing setting, explain the exact Xcode step I need to do rather than silently changing unrelated settings.

The visual reference images are inspiration only. Recreate the UI using native SwiftUI components; do not display a reference mockup image as the app screen.
