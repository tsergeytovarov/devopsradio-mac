import WidgetKit
import Foundation

struct WidgetEntry: TimelineEntry {
    let date: Date
    let source: IcecastStatus.Source?
}

struct WidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> WidgetEntry {
        WidgetEntry(date: .now, source: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (WidgetEntry) -> Void) {
        Task {
            let source = await fetchSource()
            completion(WidgetEntry(date: .now, source: source))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WidgetEntry>) -> Void) {
        Task {
            let source = await fetchSource()
            let entry = WidgetEntry(date: .now, source: source)
            let next = Date().addingTimeInterval(30)
            completion(Timeline(entries: [entry], policy: .after(next)))
        }
    }

    private func fetchSource() async -> IcecastStatus.Source? {
        let cfg = URLSessionConfiguration.ephemeral
        cfg.timeoutIntervalForRequest = 5
        let session = URLSession(configuration: cfg)
        do {
            let (data, _) = try await session.data(from: RadioEndpoints.statusJSON)
            return try JSONDecoder().decode(IcecastStatus.self, from: data).source
        } catch {
            return nil
        }
    }
}
