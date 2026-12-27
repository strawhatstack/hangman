import Foundation

enum GameCategory: String, CaseIterable, Identifiable {
    case bollywoodMovies = "Bollywood Movies"
    case cities = "Cities"
    case other = "Other"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .bollywoodMovies: "film"
        case .cities: "building.2.fill"
        case .other: "sparkles"
        }
    }

    var prompt: String {
        switch self {
        case .bollywoodMovies: "Guess the movie"
        case .cities: "Guess the city"
        case .other: "Guess the word or phrase"
        }
    }
}

enum Player: String, CaseIterable, Identifiable {
    case player1 = "Player 1"
    case player2 = "Player 2"

    var id: String { rawValue }

    var other: Player { self == .player1 ? .player2 : .player1 }
}

enum RoundStatus: Equatable {
    case playing
    case won
    case lost
}

enum LetterState: Equatable {
    case unused
    case revealed
    case incorrect
}

enum GuessResult: Equatable {
    case correct
    case incorrect
    case alreadyUsed
    case invalid
}

struct HangmanGame {
    static let alphabet = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ")
    static let vowels: Set<Character> = Set("AEIOU")
    static let maximumMistakes = 7

    let category: GameCategory
    let setter: Player
    let guesser: Player
    let answer: String
    let hint: String
    let selectedMovie: TMDBMovie?

    private(set) var guessedLetters: Set<Character>
    private(set) var incorrectLetters: Set<Character> = []
    private(set) var hintWasRevealed = false

    init(category: GameCategory, answer: String, hint: String, setter: Player, selectedMovie: TMDBMovie? = nil) {
        self.category = category
        self.answer = answer.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        self.hint = hint.trimmingCharacters(in: .whitespacesAndNewlines)
        self.selectedMovie = category == .bollywoodMovies ? selectedMovie : nil
        self.setter = setter
        self.guesser = setter.other
        self.guessedLetters = Self.vowels
    }

    var status: RoundStatus {
        if remainingLetterPositions == 0 { return .won }
        if incorrectLetters.count >= Self.maximumMistakes { return .lost }
        return .playing
    }

    var mistakeCount: Int { incorrectLetters.count }

    var stageIndex: Int { min(mistakeCount, Self.maximumMistakes) }

    var remainingLetterPositions: Int {
        answer.reduce(into: 0) { count, character in
            if Self.alphabet.contains(character), !guessedLetters.contains(character) {
                count += 1
            }
        }
    }

    var hintIsAvailable: Bool {
        !hint.isEmpty && !hintWasRevealed && (1...2).contains(remainingLetterPositions) && status == .playing
    }

    var displayedAnswer: String {
        String(answer.map { character in
            guard Self.alphabet.contains(character) else { return character }
            return guessedLetters.contains(character) ? character : "_"
        })
    }

    func state(for letter: Character) -> LetterState {
        if incorrectLetters.contains(letter) { return .incorrect }
        if guessedLetters.contains(letter) { return .revealed }
        return .unused
    }

    @discardableResult
    mutating func guess(_ letter: Character) -> GuessResult {
        guard Self.alphabet.contains(letter) else { return .invalid }
        guard !guessedLetters.contains(letter), !incorrectLetters.contains(letter) else { return .alreadyUsed }
        guard status == .playing else { return .invalid }

        guessedLetters.insert(letter)
        if answer.contains(letter) { return .correct }
        incorrectLetters.insert(letter)
        return .incorrect
    }

    @discardableResult
    mutating func revealHint() -> Bool {
        guard hintIsAvailable else { return false }
        hintWasRevealed = true
        return true
    }
}
