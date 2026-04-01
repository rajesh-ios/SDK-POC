import Foundation
import Security

// MARK: - TraceID / SpanID

public struct TraceID: Hashable, Sendable, Codable {
    public let hexString: String

    package init(hexString: String) {
        self.hexString = hexString
    }

    package static func generate() -> TraceID {
        TraceID(hexString: randomHex(byteCount: 16))
    }
}

public struct SpanID: Hashable, Sendable, Codable {
    public let hexString: String

    package init(hexString: String) {
        self.hexString = hexString
    }

    package static func generate() -> SpanID {
        SpanID(hexString: randomHex(byteCount: 8))
    }
}

// MARK: - Private

private func randomHex(byteCount: Int) -> String {
    var bytes = [UInt8](repeating: 0, count: byteCount)
    let status = SecRandomCopyBytes(kSecRandomDefault, byteCount, &bytes)
    guard status == errSecSuccess else {
        return (0 ..< byteCount).map { _ in String(format: "%02x", UInt8.random(in: .min ... .max)) }.joined()
    }
    return bytes.map { String(format: "%02x", $0) }.joined()
}
