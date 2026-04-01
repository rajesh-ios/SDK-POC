import Foundation

// MARK: - BatchSpanProcessor

package actor BatchSpanProcessor: SpanRecording {
    private var buffer: [SpanData] = []
    private let exporter: SpanExporter
    private let maxBatchSize: Int
    private let exportInterval: Duration
    private let isDebugLoggingEnabled: Bool
    private var exportLoopTask: Task<Void, Never>?

    package init(
        exporter: SpanExporter,
        maxBatchSize: Int,
        exportInterval: Duration,
        isDebugLoggingEnabled: Bool
    ) {
        self.exporter = exporter
        self.maxBatchSize = max(1, maxBatchSize)
        self.exportInterval = exportInterval
        self.isDebugLoggingEnabled = isDebugLoggingEnabled
    }

    package func start() {
        guard exportLoopTask == nil else { return }
        exportLoopTask = Task { [exportInterval, weak self] in
            await self?.runExportLoop(interval: exportInterval)
        }
    }

    package func recordEndedSpan(_ span: SpanData) async {
        buffer.append(span)
        if buffer.count >= maxBatchSize {
            await flushLocked(reason: "batch-size")
        }
    }

    package func shutdown() async {
        exportLoopTask?.cancel()
        exportLoopTask = nil
        await flushLocked(reason: "shutdown")
        await exporter.shutdown()
    }

    private func runExportLoop(interval: Duration) async {
        while !Task.isCancelled {
            do {
                try await Task.sleep(for: interval)
            } catch {
                return
            }
            await flushLocked(reason: "interval")
        }
    }

    private func flushLocked(reason: String) async {
        guard !buffer.isEmpty else { return }
        let batch = buffer
        buffer.removeAll(keepingCapacity: true)
        SDKLogger.debug("Export flush (\(reason)): \(batch.count) span(s)", isEnabled: isDebugLoggingEnabled)
        do {
            try await exporter.export(batch)
        } catch {
            SDKLogger.error("Export failed: \(error.localizedDescription)")
        }
    }
}
