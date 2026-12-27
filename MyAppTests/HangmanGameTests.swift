import XCTest
@testable import MyApp

@MainActor
final class HangmanGameTests: XCTestCase {
    func testVowelsAreRevealedAtTheStartWithoutMistakes() {
        let game = makeGame("EDUCATION")

        XCTAssertEqual(game.displayedAnswer, "E_U_A_IO_")
        XCTAssertEqual(game.remainingLetterPositions, 4)
        XCTAssertEqual(game.mistakeCount, 0)
        for vowel in HangmanGame.vowels {
            XCTAssertEqual(game.state(for: vowel), .revealed)
        }
    }

    func testRepeatedLettersAreRevealedTogether() {
        var game = makeGame("BANANA")

        XCTAssertEqual(game.guess("N"), .correct)
        XCTAssertEqual(game.displayedAnswer, "_ANANA")
        XCTAssertEqual(game.remainingLetterPositions, 1)
    }

    func testCorrectGuessRevealsEveryMatchingPositionAndCanWin() {
        var game = makeGame("COCOA")

        XCTAssertEqual(game.guess("C"), .correct)
        XCTAssertEqual(game.displayedAnswer, "COCOA")
        XCTAssertEqual(game.status, .won)
        XCTAssertEqual(game.mistakeCount, 0)
    }

    func testWrongGuessAddsOneMistakeAndMarksKeyIncorrect() {
        var game = makeGame("CAT")

        XCTAssertEqual(game.guess("B"), .incorrect)
        XCTAssertEqual(game.mistakeCount, 1)
        XCTAssertEqual(game.stageIndex, 1)
        XCTAssertEqual(game.state(for: "B"), .incorrect)
    }

    func testDuplicateGuessCannotAddAnotherMistake() {
        var game = makeGame("CAT")

        XCTAssertEqual(game.guess("B"), .incorrect)
        XCTAssertEqual(game.guess("B"), .alreadyUsed)
        XCTAssertEqual(game.mistakeCount, 1)
    }

    func testHintUnlocksAtTwoPositionsAndStaysAvailableAtOne() {
        var game = makeGame("ABCDEF", hint: "A small clue")
        XCTAssertFalse(game.hintIsAvailable)

        _ = game.guess("B")
        _ = game.guess("C")
        XCTAssertEqual(game.remainingLetterPositions, 2)
        XCTAssertTrue(game.hintIsAvailable)

        _ = game.guess("D")
        XCTAssertEqual(game.remainingLetterPositions, 1)
        XCTAssertTrue(game.hintIsAvailable)
        XCTAssertTrue(game.revealHint())
        XCTAssertFalse(game.hintIsAvailable)
    }

    func testRoundIsWonWhenEveryLetterPositionIsRevealed() {
        var game = makeGame("CAT")

        _ = game.guess("C")
        _ = game.guess("T")

        XCTAssertEqual(game.status, .won)
        XCTAssertEqual(game.displayedAnswer, "CAT")
    }

    func testSevenIncorrectGuessesLoseTheRound() {
        var game = makeGame("CAT")

        for letter: Character in ["B", "D", "F", "G", "H", "J", "K"] {
            XCTAssertEqual(game.guess(letter), .incorrect)
        }

        XCTAssertEqual(game.mistakeCount, 7)
        XCTAssertEqual(game.stageIndex, 7)
        XCTAssertEqual(game.status, .lost)
    }

    private func makeGame(_ answer: String, hint: String = "") -> HangmanGame {
        HangmanGame(category: .other, answer: answer, hint: hint, setter: .player1)
    }
}
