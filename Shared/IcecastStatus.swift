import Foundation

struct IcecastStatus: Decodable {
    let source: Source?

    struct Source: Decodable {
        let listeners: Int
        let serverName: String
        let streamStart: Date?

        enum CodingKeys: String, CodingKey {
            case listeners
            case serverName = "server_name"
            case streamStartIso8601 = "stream_start_iso8601"
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            self.listeners = (try? c.decode(Int.self, forKey: .listeners)) ?? 0
            self.serverName = (try? c.decode(String.self, forKey: .serverName)) ?? ""
            if let iso = try? c.decode(String.self, forKey: .streamStartIso8601) {
                self.streamStart = ISO8601DateFormatter.icecast.date(from: iso)
            } else {
                self.streamStart = nil
            }
        }
    }

    enum RootKeys: String, CodingKey { case icestats }
    enum StatsKeys: String, CodingKey { case source }

    init(from decoder: Decoder) throws {
        let root = try decoder.container(keyedBy: RootKeys.self)
        let stats = try root.nestedContainer(keyedBy: StatsKeys.self, forKey: .icestats)

        // `source` may be a single Source, an array of Source, or missing entirely.
        if let single = try? stats.decode(Source.self, forKey: .source) {
            self.source = single
        } else if let array = try? stats.decode([Source].self, forKey: .source) {
            self.source = array.first
        } else {
            self.source = nil
        }
    }
}

extension ISO8601DateFormatter {
    static let icecast: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()
}
