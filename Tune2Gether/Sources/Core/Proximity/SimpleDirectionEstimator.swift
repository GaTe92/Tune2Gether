import Foundation

// NOTE: This is a naive placeholder using temporal RSSI deltas + device heading proxy.
// Real implementation would fuse accelerometer, gyroscope, magnetometer, and multi-antenna phase/UWB.
public struct SimpleDirectionEstimator: DirectionEstimating {
    private struct Sample { let rssi: Int; let heading: Double; let time: Date }
    private var window: [Sample] = []
    private let maxWindow = 8
    private let minVarianceThreshold: Double = 3
    private let minSamples = 5
    public init() {}
    public mutating func addSample(rssi: Int, headingDegrees: Double, timestamp: Date) -> (bearing: Double?, confidence: Double) {
        window.append(Sample(rssi: rssi, heading: headingDegrees, time: timestamp))
        if window.count > maxWindow { window.removeFirst(window.count - maxWindow) }
        guard window.count >= minSamples else { return (nil, 0) }
        // Compute weighted average heading where stronger signal (higher RSSI) weighs more
        let maxRSSI = window.map { $0.rssi }.max() ?? rssi
        let weights = window.map { exp(Double($0.rssi - maxRSSI) / 8.0) } // emphasize strongest
        let sumW = weights.reduce(0,+)
        var x = 0.0, y = 0.0
        for (s, w) in zip(window, weights) {
            let rad = s.heading * .pi / 180
            x += cos(rad) * w
            y += sin(rad) * w
        }
        let bearing = fmod((atan2(y, x) * 180 / .pi + 360), 360)
        // Confidence: inverse of RSSI variance scaled by sample count
        let mean = window.map { Double($0.rssi) }.reduce(0,+) / Double(window.count)
        let variance = window.map { pow(Double($0.rssi)-mean,2) }.reduce(0,+) / Double(window.count)
        let confidenceRaw = max(0, 1 - (variance / 50))
        let confidence = min(1.0, confidenceRaw * (Double(window.count) / Double(maxWindow)))
        guard variance < minVarianceThreshold else { return (nil, confidence * 0.2) }
        return (bearing, confidence)
    }
}