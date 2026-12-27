import AVFoundation
import Foundation

enum GameSound: String, CaseIterable {
    case correctLetter = "correct-letter"
    case incorrectLetter = "incorrect-letter"
    case playerWins = "player-wins"
    case playerLoses = "player-loses"
    case uiSelection = "ui-selection"
}

@MainActor
final class SoundEffectsPlayer: NSObject, AVAudioPlayerDelegate {
    private var enabled: Bool
    private var players: [GameSound: AVAudioPlayer] = [:]
    private var queuedSounds: [GameSound] = []
    private var activePlayer: AVAudioPlayer?
    private var activeSound: GameSound?
    private var volume: Float

    init(enabled: Bool, volume: Float = 0.75) {
        self.enabled = enabled
        self.volume = min(max(volume, 0), 1)
        super.init()
        preloadSounds()
    }

    func setEnabled(_ enabled: Bool) {
        self.enabled = enabled
        guard !enabled else { return }
        queuedSounds.removeAll()
        activePlayer?.stop()
        activePlayer?.currentTime = 0
        activePlayer = nil
        activeSound = nil
    }

    func setVolume(_ volume: Float) {
        self.volume = min(max(volume, 0), 1)
        for player in players.values {
            player.volume = self.volume
        }
    }

    func play(_ sound: GameSound) {
        guard enabled, players[sound] != nil else { return }
        if sound == .uiSelection {
            guard activePlayer == nil, queuedSounds.isEmpty else { return }
        }
        queuedSounds.append(sound)
        playNextIfNeeded()
    }

    private func preloadSounds() {
        for sound in GameSound.allCases {
            let url = Bundle.main.url(forResource: sound.rawValue, withExtension: "wav", subdirectory: "Sounds")
                ?? Bundle.main.url(forResource: sound.rawValue, withExtension: "wav")
            guard let url, let player = try? AVAudioPlayer(contentsOf: url) else { continue }
            player.delegate = self
            player.volume = volume
            player.prepareToPlay()
            players[sound] = player
        }
    }

    private func playNextIfNeeded() {
        guard enabled, activePlayer == nil, !queuedSounds.isEmpty else { return }
        let nextSound = queuedSounds.removeFirst()
        guard let player = players[nextSound] else {
            playNextIfNeeded()
            return
        }

        player.currentTime = 0
        activePlayer = player
        activeSound = nextSound
        if !player.play() {
            activePlayer = nil
            activeSound = nil
            playNextIfNeeded()
        }
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        guard activePlayer === player else { return }
        activePlayer = nil
        activeSound = nil
        playNextIfNeeded()
    }

    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        guard activePlayer === player else { return }
        activePlayer = nil
        activeSound = nil
        playNextIfNeeded()
    }
}
