import Foundation
import MediaPlayer
import Combine

@MainActor
final class NowPlayingController {
    static let shared = NowPlayingController()

    private weak var engine: RadioEngine?
    private var cancellables: Set<AnyCancellable> = []

    func attach(to engine: RadioEngine) {
        self.engine = engine
        configureCommands()
        updateNowPlaying()

        engine.$isPlaying
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.updateNowPlaying() }
            .store(in: &cancellables)
    }

    private func configureCommands() {
        let cc = MPRemoteCommandCenter.shared()
        cc.playCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.engine?.play() }
            return .success
        }
        cc.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.engine?.stop() }
            return .success
        }
        cc.togglePlayPauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.engine?.toggle() }
            return .success
        }
        cc.stopCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.engine?.stop() }
            return .success
        }
        cc.nextTrackCommand.isEnabled = false
        cc.previousTrackCommand.isEnabled = false
        cc.changePlaybackPositionCommand.isEnabled = false
        cc.seekForwardCommand.isEnabled = false
        cc.seekBackwardCommand.isEnabled = false
    }

    private func updateNowPlaying() {
        var info: [String: Any] = [:]
        info[MPMediaItemPropertyTitle] = "DevOpsRadio"
        info[MPMediaItemPropertyArtist] = "AI-generated ambient"
        info[MPNowPlayingInfoPropertyIsLiveStream] = true
        let playing = engine?.isPlaying ?? false
        info[MPNowPlayingInfoPropertyPlaybackRate] = playing ? 1.0 : 0.0
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
        MPNowPlayingInfoCenter.default().playbackState = playing ? .playing : .paused
    }
}
