import Foundation

// MARK: - SpanRecording

package protocol SpanRecording: Sendable {
    func recordEndedSpan(_ span: SpanData) async
}
