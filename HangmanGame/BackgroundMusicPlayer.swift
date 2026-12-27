import AVFoundation
import Foundation

@MainActor
final class BackgroundMusicPlayer: NSObject, AVAudioPlayerDelegate {
    private let defaults: UserDefaults
    private let audioSession = AVAudioSession.sharedInstance()
    private var player: AVAudioPlayer?
    private var notificationTokens: [NSObjectProtocol] = []
    private var applicationIsActive = false
    private var interruptionIsActive = false
    private var shouldResumeAfterInterruption = false

    private(set) var isEnabled: Bool
    private(set) var volume: Float
    private(set) var isAvailable = false

    init(defaults: UserDefaults, enabled: Bool, volume: Float) {
        self.defaults = defaults
        self.isEnabled = enabled
        self.volume = min(max(volume, 0), 1)
        super.init()

        configureAudioSession()
        loadPlayer()
        observeAudioSessionChanges()
    }

    func setEnabled(_ enabled: Bool) {
        guard isEnabled != enabled else {
            reconcilePlayback()
            return
        }
        isEnabled = enabled
        defaults.set(enabled, forKey: "hangman.backgroundMusic.enabled")
        reconcilePlayback()
    }

    func setVolume(_ volume: Float) {
        let normalizedVolume = min(max(volume, 0), 1)
        guard self.volume != normalizedVolume else { return }
        self.volume = normalizedVolume
        defaults.set(Double(normalizedVolume), forKey: "hangman.backgroundMusic.volume")
        player?.volume = normalizedVolume
    }

    func setApplicationActive(_ active: Bool) {
        guard applicationIsActive != active else {
            reconcilePlayback()
            return
        }
        applicationIsActive = active
        reconcilePlayback()
    }

    private func configureAudioSession() {
        do {
            try audioSession.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        } catch {
            isAvailable = false
        }
    }

    private func loadPlayer() {
        guard let url = Bundle.main.url(forResource: "background-music", withExtension: "wav", subdirectory: "Sounds")
                ?? Bundle.main.url(forResource: "background-music", withExtension: "wav"),
              let audioPlayer = try? AVAudioPlayer(contentsOf: url) else {
            isAvailable = false
            return
        }

        audioPlayer.numberOfLoops = -1
        audioPlayer.volume = volume
        audioPlayer.delegate = self
        isAvailable = audioPlayer.prepareToPlay()
        player = audioPlayer
    }

    private func reconcilePlayback() {
        guard isEnabled, applicationIsActive, !interruptionIsActive, let player else {
            if player?.isPlaying == true {
                player?.pause()
            }
            return
        }

        do {
            try audioSession.setActive(true)
            guard !player.isPlaying else { return }
            player.play()
        } catch {
            player.pause()
        }
    }

    private func observeAudioSessionChanges() {
        let interruptionToken = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: audioSession,
            queue: .main
        ) { [weak self] notification in
            MainActor.assumeIsolated {
                self?.handleInterruption(notification)
            }
        }
        let routeToken = NotificationCenter.default.addObserver(
            forName: AVAudioSession.routeChangeNotification,
            object: audioSession,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.handleRouteChange()
            }
        }
        notificationTokens = [interruptionToken, routeToken]
    }

    private func handleInterruption(_ notification: Notification) {
        guard let rawType = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: rawType) else { return }

        switch type {
        case .began:
            shouldResumeAfterInterruption = player?.isPlaying == true
            interruptionIsActive = true
            player?.pause()
        case .ended:
            interruptionIsActive = false
            let rawOptions = notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            let options = AVAudioSession.InterruptionOptions(rawValue: rawOptions)
            if shouldResumeAfterInterruption && options.contains(.shouldResume) {
                reconcilePlayback()
            }
            shouldResumeAfterInterruption = false
        @unknown default:
            interruptionIsActive = false
        }
    }

    private func handleRouteChange() {
        reconcilePlayback()
    }

    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        guard self.player === player else { return }
        isAvailable = false
        player.pause()
    }
}
