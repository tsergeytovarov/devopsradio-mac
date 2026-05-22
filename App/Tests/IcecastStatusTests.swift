import XCTest
@testable import DevOpsRadio

final class IcecastStatusTests: XCTestCase {
    func test_decodes_single_source_object() throws {
        let json = """
        {
            "icestats": {
                "source": {
                    "listeners": 3,
                    "server_name": "DevOpsRadio",
                    "stream_start_iso8601": "2026-05-22T10:00:00+0000"
                }
            }
        }
        """.data(using: .utf8)!

        let decoded = try JSONDecoder().decode(IcecastStatus.self, from: json)
        XCTAssertEqual(decoded.source?.listeners, 3)
        XCTAssertEqual(decoded.source?.serverName, "DevOpsRadio")
        XCTAssertNotNil(decoded.source?.streamStart)
    }

    func test_decodes_array_source_takes_first() throws {
        let json = """
        {
            "icestats": {
                "source": [
                    {"listeners": 5, "server_name": "Primary", "stream_start_iso8601": "2026-05-22T10:00:00+0000"},
                    {"listeners": 2, "server_name": "Secondary", "stream_start_iso8601": "2026-05-22T09:00:00+0000"}
                ]
            }
        }
        """.data(using: .utf8)!

        let decoded = try JSONDecoder().decode(IcecastStatus.self, from: json)
        XCTAssertEqual(decoded.source?.listeners, 5)
        XCTAssertEqual(decoded.source?.serverName, "Primary")
    }

    func test_decodes_missing_source_as_nil() throws {
        let json = """
        { "icestats": {} }
        """.data(using: .utf8)!

        let decoded = try JSONDecoder().decode(IcecastStatus.self, from: json)
        XCTAssertNil(decoded.source)
    }
}
