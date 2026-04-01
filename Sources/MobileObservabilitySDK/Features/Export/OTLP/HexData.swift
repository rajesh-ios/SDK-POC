import Foundation

// MARK: - HexData

enum HexDataError: Error, Sendable {
    case invalidHexDigit
    case oddLength
}

enum HexData {
    static func data(fromHex hex: String) throws -> Data {
        let cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleaned.count % 2 == 0 else { throw HexDataError.oddLength }
        var data = Data()
        data.reserveCapacity(cleaned.count / 2)
        var index = cleaned.startIndex
        while index < cleaned.endIndex {
            let next = cleaned.index(index, offsetBy: 2, limitedBy: cleaned.endIndex) ?? cleaned.endIndex
            let pair = cleaned[index ..< next]
            guard pair.count == 2, let byte = UInt8(pair, radix: 16) else {
                throw HexDataError.invalidHexDigit
            }
            data.append(byte)
            index = next
        }
        return data
    }

    /// OTLP JSON encodes trace/span ids as base64 of raw bytes (protobuf JSON mapping for `bytes`).
    static func otlpBase64ID(hex: String, expectedByteCount: Int) throws -> String {
        let data = try data(fromHex: hex)
        guard data.count == expectedByteCount else {
            throw HexDataError.invalidHexDigit
        }
        return data.base64EncodedString()
    }
}
