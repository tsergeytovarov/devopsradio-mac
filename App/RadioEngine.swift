import AVFoundation
import Combine
import SwiftUI
import os

@MainActor
final class RadioEngine: ObservableObject {
    static let shared = RadioEngine()

    // MARK: - Published state
    @Published private(set) var isPlaying: Bool = false
    @Published private(set) var isBuffering: Bool = false
    @Published var mainVolume: Float = 0.7 {
        didSet {
            main.volume = mainVolume
            persistVolumes()
        }
    }

    // MARK: - Private players & state
    private var main: AVPlayer
    private var cancellables: Set<AnyCancellable> = []
    private let logger = Logger(subsystem: "dev.devopsradio.menubar", category: "engine")

    private static let mainVolumeKey = "mainVolume"

    private init() {
        let item = AVPlayerItem(url: RadioEndpoints.mainStream)
        self.main = AVPlayer(playerItem: item)
        self.main.automaticallyWaitsToMinimizeStalling = true
        restoreVolumes()
        self.main.volume = mainVolume
        observePlayer()
    }

    // MARK: - Commands
    func play() {
        // Recreate the item if we've stopped — live streams don't resume cleanly.
        if main.currentItem == nil {
            main.replaceCurrentItem(with: AVPlayerItem(url: RadioEndpoints.mainStream))
        }
        main.play()
        isPlaying = true
        logger.info("play")
    }

    func stop() {
        main.pause()
        main.replaceCurrentItem(with: nil)
        isPlaying = false
        isBuffering = false
        logger.info("stop")
    }

    func toggle() {
        isPlaying ? stop() : play()
    }

    // MARK: - Observation
    private func observePlayer() {
        main.publisher(for: \.timeControlStatus)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                guard let self else { return }
                self.isBuffering = (status == .waitingToPlayAtSpecifiedRate) && self.isPlaying
            }
            .store(in: &cancellables)
    }

    // MARK: - Persistence
    private func restoreVolumes() {
        let v = UserDefaults.standard.object(forKey: Self.mainVolumeKey) as? Double
        if let v { mainVolume = Float(v) }
    }

    private func persistVolumes() {
        UserDefaults.standard.set(Double(mainVolume), forKey: Self.mainVolumeKey)
    }
}
