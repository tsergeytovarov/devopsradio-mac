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
            persist()
        }
    }
    @Published var asmrVolume: Float = 0.3 {
        didSet {
            applyASMRVolume()
            persist()
        }
    }
    @Published var keyboardOn: Bool = false {
        didSet {
            applyAudibility()
            persist()
        }
    }
    @Published var cafeOn: Bool = false {
        didSet {
            applyAudibility()
            persist()
        }
    }

    // MARK: - Players
    private var main: AVPlayer
    private var kbd: AVAudioPlayer?
    private var cafe: AVAudioPlayer?
    private var cancellables: Set<AnyCancellable> = []
    private let logger = Logger(subsystem: "dev.devopsradio.menubar", category: "engine")

    // MARK: - Persistence keys
    private enum Key {
        static let mainVolume = "mainVolume"
        static let asmrVolume = "asmrVolume"
        static let keyboardOn = "keyboardOn"
        static let cafeOn = "cafeOn"
    }

    private init() {
        let item = AVPlayerItem(url: RadioEndpoints.mainStream)
        self.main = AVPlayer(playerItem: item)
        self.main.automaticallyWaitsToMinimizeStalling = true
        restore()
        self.main.volume = mainVolume
        observePlayer()
        prefetchASMR()
    }

    // MARK: - Main stream commands
    func play() {
        if main.currentItem == nil {
            main.replaceCurrentItem(with: AVPlayerItem(url: RadioEndpoints.mainStream))
        }
        main.play()
        isPlaying = true
        applyAudibility()
    }

    func stop() {
        main.pause()
        main.replaceCurrentItem(with: nil)
        isPlaying = false
        isBuffering = false
        applyAudibility()
    }

    func toggle() { isPlaying ? stop() : play() }

    // MARK: - ASMR
    /// Drives the ASMR layers off (isPlaying, keyboardOn, cafeOn).
    /// When the main stream is stopped, all ASMR layers are silent regardless of toggles.
    private func applyAudibility() {
        if isPlaying {
            applyASMRVolume()
            if keyboardOn { kbd?.play() } else { kbd?.pause() }
            if cafeOn { cafe?.play() } else { cafe?.pause() }
        } else {
            kbd?.pause()
            cafe?.pause()
        }
    }

    private func applyASMRVolume() {
        kbd?.volume = asmrVolume
        cafe?.volume = asmrVolume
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

    // MARK: - Prefetch
    private func prefetchASMR() {
        Task { [weak self] in
            do {
                let kbdURL = try await CacheService.shared.fetch(RadioEndpoints.keyboardASMR)
                let cafeURL = try await CacheService.shared.fetch(RadioEndpoints.cafeASMR)
                guard let self else { return }
                await MainActor.run {
                    self.kbd = self.makeLoopingPlayer(url: kbdURL)
                    self.cafe = self.makeLoopingPlayer(url: cafeURL)
                    self.applyAudibility()
                }
            } catch {
                self?.logger.error("ASMR prefetch failed: \(error.localizedDescription, privacy: .public)")
            }
        }
    }

    private func makeLoopingPlayer(url: URL) -> AVAudioPlayer? {
        let p = try? AVAudioPlayer(contentsOf: url)
        p?.numberOfLoops = -1
        p?.volume = asmrVolume
        p?.prepareToPlay()
        return p
    }

    // MARK: - Persistence
    private func restore() {
        let d = UserDefaults.standard
        if let v = d.object(forKey: Key.mainVolume) as? Double { mainVolume = Float(v) }
        if let v = d.object(forKey: Key.asmrVolume) as? Double { asmrVolume = Float(v) }
        keyboardOn = d.bool(forKey: Key.keyboardOn)
        cafeOn = d.bool(forKey: Key.cafeOn)
    }

    private func persist() {
        let d = UserDefaults.standard
        d.set(Double(mainVolume), forKey: Key.mainVolume)
        d.set(Double(asmrVolume), forKey: Key.asmrVolume)
        d.set(keyboardOn, forKey: Key.keyboardOn)
        d.set(cafeOn, forKey: Key.cafeOn)
    }
}
