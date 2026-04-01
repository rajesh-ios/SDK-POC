import Foundation

// MARK: - OTLPExportRetry

enum OTLPExportRetry {
    static func isRetryableHTTPStatus(_ statusCode: Int) -> Bool {
        if statusCode == 429 { return true }
        return (500 ... 599).contains(statusCode)
    }
}
