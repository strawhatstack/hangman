import Foundation
import Combine

enum AppScreen: Equatable {
    case home
    case matchSetup
    case setup
    case handover
    case game
    case roundResult
    case matchResult
}

@MainActor
final class GameViewModel: ObservableObject {
    @Published var screen: AppScreen = .home
    @Published private(set) var match: MatchModel?
    @Published private(set) var profiles: [Player: PlayerProfile]
    @Published private(set) var soundEffectsEnabled: Bool
    @Published private(set) var backgroundMusicEnabled: Bool
    @Published private(set) var soundEffectsVolume: Double
    @Published private(set) var backgroundMusicVolume: Double
    @Published var isSoundSettingsPresented = false
    @Published private(set) var selectedRoundsPerPlayer = 3
    @Published private(set) var matchSetupID = UUID()
    @Published private(set) var challengeSetupID = UUID()

    private let defaults: UserDefaults
    private let profileStore: PlayerProfileStore
    private let soundPlayer: SoundEffectsPlayer
    private let backgroundMusicPlayer: BackgroundMusicPlayer
    private var lastAppliedRoundResultID: UUID?
    private var matchWinnerWasRecorded = false
    private var matchCelebrationSoundWasPlayed = false

    init(defaults: UserDefaults = .standard) {
        let savedSoundPreference = defaults.object(forKey: "hangman.soundEffects.enabled") as? Bool
            ?? defaults.object(forKey: "hangman.soundEnabled") as? Bool
            ?? true
        let savedMusicPreference = defaults.object(forKey: "hangman.backgroundMusic.enabled") as? Bool ?? true
        let savedEffectsVolume = defaults.object(forKey: "hangman.soundEffects.volume") as? Double ?? 0.75
        let savedMusicVolume = defaults.object(forKey: "hangman.backgroundMusic.volume") as? Double ?? 0.28
        let store = PlayerProfileStore(defaults: defaults)
        let effectsPlayer = SoundEffectsPlayer(enabled: savedSoundPreference, volume: Float(savedEffectsVolume))
        let musicPlayer = BackgroundMusicPlayer(defaults: defaults, enabled: savedMusicPreference, volume: Float(savedMusicVolume))
        self.defaults = defaults
        self.profileStore = store
        self.profiles = Dictionary(uniqueKeysWithValues: Player.allCases.map { ($0, store.profile(for: $0)) })
        self.soundEffectsEnabled = savedSoundPreference
        self.backgroundMusicEnabled = savedMusicPreference
        self.soundEffectsVolume = min(max(savedEffectsVolume, 0), 1)
        self.backgroundMusicVolume = min(max(savedMusicVolume, 0), 1)
        self.soundPlayer = effectsPlayer
        self.backgroundMusicPlayer = musicPlayer
        if defaults.object(forKey: "hangman.soundEffects.enabled") == nil {
            defaults.set(savedSoundPreference, forKey: "hangman.soundEffects.enabled")
        }
        if defaults.object(forKey: "hangman.soundEffects.volume") == nil {
            defaults.set(self.soundEffectsVolume, forKey: "hangman.soundEffects.volume")
        }
        if defaults.object(forKey: "hangman.backgroundMusic.enabled") == nil {
            defaults.set(savedMusicPreference, forKey: "hangman.backgroundMusic.enabled")
        }
        if defaults.object(forKey: "hangman.backgroundMusic.volume") == nil {
            defaults.set(self.backgroundMusicVolume, forKey: "hangman.backgroundMusic.volume")
        }
    }

    var game: HangmanGame? { match?.activeGame }

    var roundResult: RoundResult? { match?.roundResult }

    var setter: Player { match?.setter ?? .player1 }

    var guesser: Player { match?.guesser ?? .player2 }

    var currentRoundNumber: Int { match?.currentRoundNumber ?? 1 }

    var totalRounds: Int { match?.totalRounds ?? selectedRoundsPerPlayer * 2 }

    var completedRounds: Int { match?.completedRounds ?? 0 }

    var isMatchComplete: Bool { match?.isComplete ?? false }

    var matchWinner: Player? { match?.matchWinner }

    var isMatchDraw: Bool { match?.isDraw ?? false }

    func profile(for player: Player) -> PlayerProfile {
        profiles[player] ?? PlayerProfile(displayName: "")
    }

    func displayName(for player: Player) -> String {
        let name = profile(for: player).displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? player.rawValue : name
    }

    func playerLabel(for player: Player) -> String {
        let name = displayName(for: player)
        let otherName = displayName(for: player.other)
        guard !profile(for: player).displayName.isEmpty,
              PlayerProfileStore.normalizedName(name) == PlayerProfileStore.normalizedName(otherName) else {
            return name
        }
        return "\(name) (\(player.rawValue))"
    }

    func matchScore(for player: Player) -> Int {
        match?.score(for: player) ?? 0
    }

    func historicalRoundWins(for player: Player) -> Int {
        profile(for: player).historicalRoundWins
    }

    func historicalMatchesWon(for player: Player) -> Int {
        profile(for: player).historicalMatchesWon
    }

    func openMatchSetup() {
        matchSetupID = UUID()
        screen = .matchSetup
    }

    func startMatch(playerOneName: String, playerTwoName: String, roundsPerPlayer: Int) {
        let normalizedRounds = min(max(roundsPerPlayer, 1), 10)
        profileStore.saveNames(playerOneName: playerOneName, playerTwoName: playerTwoName)
        refreshProfiles()
        selectedRoundsPerPlayer = normalizedRounds
        match = MatchModel(
            playerOne: profile(for: .player1),
            playerTwo: profile(for: .player2),
            roundsPerPlayer: normalizedRounds
        )
        lastAppliedRoundResultID = nil
        matchWinnerWasRecorded = false
        matchCelebrationSoundWasPlayed = false
        challengeSetupID = UUID()
        screen = .setup
    }

    func startRound(category: GameCategory, answer: String, hint: String, selectedMovie: TMDBMovie? = nil) {
        guard var currentMatch = match else { return }
        guard currentMatch.startRound(category: category, answer: answer, hint: hint, selectedMovie: selectedMovie) else { return }
        match = currentMatch
        applyRoundResultIfNeeded()
        screen = currentMatch.roundResult == nil ? .handover : .roundResult
    }

    func beginGuessing() {
        guard match?.activeGame != nil else { return }
        screen = .game
        if match?.roundResult != nil {
            screen = .roundResult
        }
    }

    func guess(_ letter: Character) {
        guard var currentMatch = match else { return }
        guard currentMatch.activeGame?.status == .playing else { return }
        let result = currentMatch.guess(letter)
        match = currentMatch

        switch result {
        case .correct:
            if !HangmanGame.vowels.contains(letter) {
                soundPlayer.play(.correctLetter)
            }
        case .incorrect:
            soundPlayer.play(.incorrectLetter)
        case .alreadyUsed, .invalid:
            break
        }

        applyRoundResultIfNeeded()
        if currentMatch.roundResult != nil {
            screen = .roundResult
        }
    }

    func playUISelection() {
        soundPlayer.play(.uiSelection)
    }

    func presentSoundSettings() {
        playUISelection()
        isSoundSettingsPresented = true
    }

    func closeSoundSettings() {
        playUISelection()
        isSoundSettingsPresented = false
    }

    func setSoundEffectsEnabled(_ enabled: Bool) {
        guard soundEffectsEnabled != enabled else { return }
        soundEffectsEnabled = enabled
        defaults.set(enabled, forKey: "hangman.soundEffects.enabled")
        defaults.set(enabled, forKey: "hangman.soundEnabled")
        soundPlayer.setEnabled(enabled)
        if enabled {
            soundPlayer.play(.uiSelection)
        }
    }

    func setBackgroundMusicEnabled(_ enabled: Bool) {
        guard backgroundMusicEnabled != enabled else { return }
        playUISelection()
        backgroundMusicEnabled = enabled
        defaults.set(enabled, forKey: "hangman.backgroundMusic.enabled")
        backgroundMusicPlayer.setEnabled(enabled)
    }

    func setSoundEffectsVolume(_ volume: Double) {
        let normalizedVolume = min(max(volume, 0), 1)
        guard soundEffectsVolume != normalizedVolume else { return }
        soundEffectsVolume = normalizedVolume
        defaults.set(normalizedVolume, forKey: "hangman.soundEffects.volume")
        soundPlayer.setVolume(Float(normalizedVolume))
    }

    func setBackgroundMusicVolume(_ volume: Double) {
        let normalizedVolume = min(max(volume, 0), 1)
        guard backgroundMusicVolume != normalizedVolume else { return }
        backgroundMusicVolume = normalizedVolume
        defaults.set(normalizedVolume, forKey: "hangman.backgroundMusic.volume")
        backgroundMusicPlayer.setVolume(Float(normalizedVolume))
    }

    func setAppActive(_ active: Bool) {
        backgroundMusicPlayer.setApplicationActive(active)
    }

    func revealHint() {
        guard var currentMatch = match else { return }
        guard currentMatch.revealHint() else { return }
        match = currentMatch
    }

    func surrenderRound() {
        guard var currentMatch = match else { return }
        guard currentMatch.surrenderRound() else { return }
        match = currentMatch
        applyRoundResultIfNeeded()
        screen = .roundResult
    }

    func abortRound() {
        guard var currentMatch = match else { return }
        guard currentMatch.abortRound() else { return }
        match = currentMatch
        challengeSetupID = UUID()
        screen = .setup
    }

    func continueAfterRoundResult() {
        guard let currentMatch = match, currentMatch.roundResult != nil else { return }
        if currentMatch.isComplete {
            screen = .matchResult
            guard !matchCelebrationSoundWasPlayed else { return }
            matchCelebrationSoundWasPlayed = true
            if currentMatch.matchWinner != nil {
                soundPlayer.play(.playerWins)
            }
            return
        }

        var nextMatch = currentMatch
        nextMatch.prepareForNextRound()
        match = nextMatch
        challengeSetupID = UUID()
        screen = .setup
    }

    func playAgain() {
        match = nil
        openMatchSetup()
    }

    func returnHome() {
        screen = .home
    }

    private func applyRoundResultIfNeeded() {
        guard let currentMatch = match,
              let result = currentMatch.roundResult,
              result.id != lastAppliedRoundResultID else { return }

        lastAppliedRoundResultID = result.id
        let winnerID = currentMatch.profile(for: result.winner).id
        profileStore.recordRoundWin(for: winnerID)
        refreshProfiles()

        if currentMatch.isComplete, !matchWinnerWasRecorded, let matchWinner = currentMatch.matchWinner {
            matchWinnerWasRecorded = true
            profileStore.recordMatchWin(for: currentMatch.profile(for: matchWinner).id)
            refreshProfiles()
        }

        switch result.reason {
        case .guessedWord:
            soundPlayer.play(.playerWins)
        case .sevenIncorrectGuesses, .surrendered:
            soundPlayer.play(.playerLoses)
        }
    }

    private func refreshProfiles() {
        profiles = Dictionary(uniqueKeysWithValues: Player.allCases.map { ($0, profileStore.profile(for: $0)) })
    }
}
