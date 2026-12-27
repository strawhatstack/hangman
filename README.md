# Hangman 🎮

A beautifully designed, two-player Hangman game for iPad, built with **SwiftUI**.

Hangman is a local multiplayer guessing game where two players take turns creating and solving word challenges. Featuring customizable matches, animated gameplay, sound effects, background music, and TMDB-powered Bollywood movie search.

## ✨ Features

### 🎯 Gameplay
- Two-player pass-and-play experience.
- Customizable player names.
- Choose between 1 and 10 rounds per player.
- Alternating roles between word setter and guesser.
- Automatic vowel reveal (A, E, I, O, U).
- Optional hints when only two letters remain.
- Three categories:
  - Bollywood Movies
  - Cities
  - Other

### 🏆 Match System
- Live score tracking.
- Round-by-round results.
- Surrender a round and award the point to the opponent.
- Abort a round without awarding points or advancing match progress.
- Match winner announcement with celebration animation.

### 🎬 Movie Discovery
- Integrated TMDB movie search.
- Search Bollywood movies while setting up a challenge.
- Movie posters, release years and language information.
- Selected movie details displayed in round results.
- Poster loading when an internet connection is available.

### 🔊 Audio Experience
- Original sound effects for correct and incorrect guesses.
- Round win and loss sounds.
- Background music with looping playback.
- Independent music and sound-effect controls.
- Adjustable volume settings.
- Audio interruption and background handling.

### 🎨 Design
- Custom Hangman illustrations with eight stages.
- Animated gameplay experience.
- Custom app icon.
- Flower separators for word boundaries.
- Dedicated settings and match result screens.

### 🌐 Embedded Search
- Google-powered city search.
- In-app browser with back, forward and reload controls.
- Loading progress and error guidance.

## 🛠 Technology Stack

- **Language:** Swift
- **UI Framework:** SwiftUI
- **Platform:** iPadOS
- **Minimum Deployment Target:** iOS 17.0
- **Audio:** AVFoundation
- **Embedded Browser:** WKWebView
- **Movie Database:** TMDB API
- **Local Persistence:** UserDefaults

## 🚀 Getting Started

### Requirements
- macOS
- Xcode
- iPad running iPadOS 17.0 or later, or an appropriate iPad simulator

### Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/strawhatstack/hangman.git
   ```

2. Navigate to the project directory:

   ```bash
   cd hangman
   ```

3. Open the Xcode project:

   ```bash
   open HangmanGame.xcodeproj
   ```

4. Select an iPad simulator or connected iPad.
5. Build and run the application.

### TMDB Configuration

Movie search and poster functionality require an internet connection and a valid TMDB API Read Access Token.

The repository intentionally does not contain a real API credential. Configure your local development environment with your own credentials before using the TMDB features.

**Security note:** Avoid committing API credentials to source control. Embedding a private token directly in an iOS application is not secure for public distribution; a backend proxy is recommended for production applications.

## 📸 Screenshots

Screenshots and gameplay demonstrations will be added here.

## 🎬 Credits

Movie information and posters are provided by [The Movie Database (TMDB)](https://www.themoviedb.org/).

This product uses the TMDB API but is not endorsed or certified by TMDB.

## 📄 License

No license has currently been selected for this project. All rights are reserved by the repository owner unless a license is added.

---

**Built with ❤️ using SwiftUI.**