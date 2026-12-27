import Foundation

struct PlayerProfile: Codable, Equatable, Identifiable {
    let id: UUID
    var displayName: String
    var historicalRoundWins: Int
    var historicalMatchesWon: Int

    init(
        id: UUID = UUID(),
        displayName: String = "",
        historicalRoundWins: Int = 0,
        historicalMatchesWon: Int = 0
    ) {
        self.id = id
        self.displayName = displayName
        self.historicalRoundWins = historicalRoundWins
        self.historicalMatchesWon = historicalMatchesWon
    }
}

struct RoundResult: Equatable, Identifiable {
    let id: UUID
    let roundNumber: Int
    let setter: Player
    let guesser: Player
    let winner: Player
    let answer: String
    let reason: RoundCompletionReason
    let selectedMovie: TMDBMovie?

    init(
        id: UUID = UUID(),
        roundNumber: Int,
        setter: Player,
        guesser: Player,
        winner: Player,
        answer: String,
        reason: RoundCompletionReason,
        selectedMovie: TMDBMovie? = nil
    ) {
        self.id = id
        self.roundNumber = roundNumber
        self.setter = setter
        self.guesser = guesser
        self.winner = winner
        self.answer = answer
        self.reason = reason
        self.selectedMovie = selectedMovie
    }
}

enum RoundCompletionReason: String, Codable {
    case guessedWord
    case sevenIncorrectGuesses
    case surrendered
}

struct MatchModel {
    let playerOne: PlayerProfile
    let playerTwo: PlayerProfile
    let roundsPerPlayer: Int

    private(set) var completedRounds = 0
    private(set) var matchScores: [UUID: Int]
    private(set) var activeGame: HangmanGame?
    private(set) var roundResult: RoundResult?

    init(playerOne: PlayerProfile, playerTwo: PlayerProfile, roundsPerPlayer: Int) {
        self.playerOne = playerOne
        self.playerTwo = playerTwo
        self.roundsPerPlayer = min(max(roundsPerPlayer, 1), 10)
        self.matchScores = [playerOne.id: 0, playerTwo.id: 0]
    }

    var totalRounds: Int { roundsPerPlayer * 2 }

    var currentRoundNumber: Int { min(completedRounds + 1, totalRounds) }

    var isComplete: Bool { completedRounds >= totalRounds }

    var setter: Player { completedRounds.isMultiple(of: 2) ? .player1 : .player2 }

    var guesser: Player { setter.other }

    var matchWinner: Player? {
        guard isComplete else { return nil }
        let playerOneScore = score(for: .player1)
        let playerTwoScore = score(for: .player2)
        guard playerOneScore != playerTwoScore else { return nil }
        return playerOneScore > playerTwoScore ? .player1 : .player2
    }

    var isDraw: Bool { isComplete && matchWinner == nil }

    func profile(for player: Player) -> PlayerProfile {
        player == .player1 ? playerOne : playerTwo
    }

    func score(for player: Player) -> Int {
        matchScores[profile(for: player).id, default: 0]
    }

    @discardableResult
    mutating func startRound(category: GameCategory, answer: String, hint: String, selectedMovie: TMDBMovie? = nil) -> Bool {
        guard !isComplete, activeGame == nil else { return false }
        guard answer.rangeOfCharacter(from: CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz")) != nil else {
            return false
        }

        activeGame = HangmanGame(category: category, answer: answer, hint: hint, setter: setter, selectedMovie: selectedMovie)
        roundResult = nil
        finishAutomaticallyResolvedRoundIfNeeded()
        return true
    }

    @discardableResult
    mutating func guess(_ letter: Character) -> GuessResult {
        guard var game = activeGame else { return .invalid }
        let result = game.guess(letter)
        activeGame = game
        finishAutomaticallyResolvedRoundIfNeeded()
        return result
    }

    @discardableResult
    mutating func revealHint() -> Bool {
        guard var game = activeGame else { return false }
        guard game.revealHint() else { return false }
        activeGame = game
        return true
    }

    @discardableResult
    mutating func surrenderRound() -> Bool {
        guard let game = activeGame, roundResult == nil, game.status == .playing else { return false }
        finishRound(winner: game.setter, reason: .surrendered)
        return true
    }

    @discardableResult
    mutating func abortRound() -> Bool {
        guard activeGame != nil, roundResult == nil else { return false }
        activeGame = nil
        return true
    }

    mutating func prepareForNextRound() {
        guard roundResult != nil, !isComplete else { return }
        activeGame = nil
        roundResult = nil
    }

    private mutating func finishAutomaticallyResolvedRoundIfNeeded() {
        guard let game = activeGame, roundResult == nil else { return }
        switch game.status {
        case .playing:
            return
        case .won:
            finishRound(winner: game.guesser, reason: .guessedWord)
        case .lost:
            finishRound(winner: game.setter, reason: .sevenIncorrectGuesses)
        }
    }

    private mutating func finishRound(winner: Player, reason: RoundCompletionReason) {
        guard let game = activeGame, roundResult == nil else { return }
        let result = RoundResult(
            roundNumber: currentRoundNumber,
            setter: game.setter,
            guesser: game.guesser,
            winner: winner,
            answer: game.answer,
            reason: reason,
            selectedMovie: game.selectedMovie
        )
        matchScores[profile(for: winner).id, default: 0] += 1
        completedRounds += 1
        roundResult = result
    }
}

@MainActor
final class PlayerProfileStore {
    private struct SavedState: Codable {
        var playerOne: PlayerProfile
        var playerTwo: PlayerProfile
        var migratedLegacyIdentities: Set<String>

        static func fresh() -> SavedState {
            SavedState(playerOne: PlayerProfile(), playerTwo: PlayerProfile(), migratedLegacyIdentities: [])
        }

        func profile(for player: Player) -> PlayerProfile {
            player == .player1 ? playerOne : playerTwo
        }

        mutating func update(_ profile: PlayerProfile, for player: Player) {
            if player == .player1 {
                playerOne = profile
            } else {
                playerTwo = profile
            }
        }
    }

    private static let stateKey = "hangman.playerProfiles.v1"

    private let defaults: UserDefaults
    private var state: SavedState

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: Self.stateKey),
           let savedState = try? JSONDecoder().decode(SavedState.self, from: data) {
            state = savedState
        } else {
            state = .fresh()
            persist()
        }
    }

    func profile(for player: Player) -> PlayerProfile {
        state.profile(for: player)
    }

    func saveNames(playerOneName: String, playerTwoName: String) {
        var playerOne = state.playerOne
        var playerTwo = state.playerTwo
        playerOne.displayName = playerOneName.trimmingCharacters(in: .whitespacesAndNewlines)
        playerTwo.displayName = playerTwoName.trimmingCharacters(in: .whitespacesAndNewlines)
        state.playerOne = playerOne
        state.playerTwo = playerTwo
        persist()

        migrateLegacyScore(named: "Ekansh")
        migrateLegacyScore(named: "Alka")
    }

    func recordRoundWin(for profileID: UUID) {
        updateProfile(id: profileID) { $0.historicalRoundWins += 1 }
    }

    func recordMatchWin(for profileID: UUID) {
        updateProfile(id: profileID) { $0.historicalMatchesWon += 1 }
    }

    static func normalizedName(_ name: String) -> String {
        let folded = name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
        return folded.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    private func migrateLegacyScore(named legacyName: String) {
        let normalizedLegacyName = Self.normalizedName(legacyName)
        let matchingPlayers = Player.allCases.filter {
            Self.normalizedName(state.profile(for: $0).displayName) == normalizedLegacyName
        }
        guard matchingPlayers.count == 1 else { return }

        let legacyKey = legacyScoreKey(for: legacyName)
        guard let legacyScore = defaults.object(forKey: legacyKey) as? Int else { return }

        if state.migratedLegacyIdentities.contains(normalizedLegacyName) {
            defaults.removeObject(forKey: legacyKey)
            return
        }

        let player = matchingPlayers[0]
        var profile = state.profile(for: player)
        profile.historicalRoundWins += legacyScore
        state.update(profile, for: player)
        state.migratedLegacyIdentities.insert(normalizedLegacyName)
        persist()
        defaults.removeObject(forKey: legacyKey)
    }

    private func legacyScoreKey(for legacyName: String) -> String {
        "hangman.score.\(legacyName.lowercased())"
    }

    private func updateProfile(id: UUID, update: (inout PlayerProfile) -> Void) {
        for player in Player.allCases where state.profile(for: player).id == id {
            var profile = state.profile(for: player)
            update(&profile)
            state.update(profile, for: player)
            persist()
            return
        }
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(state) else { return }
        defaults.set(data, forKey: Self.stateKey)
    }
}

enum WordFlowerLayout {
    static func words(in answer: String) -> [String] {
        answer.split(whereSeparator: \.isWhitespace).map(String.init)
    }

    static func flowerCount(for answer: String) -> Int {
        words(in: answer).count + 1
    }
}
