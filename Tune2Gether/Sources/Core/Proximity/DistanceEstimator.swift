import Foundation

public final class DistanceEstimator: DistanceEstimating {
    private var samples: [Int] = []
    private let maxSamples = 12
    public init() {}
    public func addSample(rssi: Int) -> (DistanceBucket, Double) {
        samples.append(rssi)
        if samples.count > maxSamples { samples.removeFirst(samples.count - maxSamples) }
        // Median filter
        let median: Double = {
            let sorted = samples.sorted()
            if sorted.isEmpty { return -100 }
            let mid = sorted.count / 2
            if sorted.count % 2 == 0 { return Double(sorted[mid-1] + sorted[mid]) / 2 } else { return Double(sorted[mid]) }
        }()
        // Variance
        let mean = Double(samples.reduce(0,+)) / Double(samples.count)
        let variance = samples.map { pow(Double($0) - mean, 2) }.reduce(0,+) / Double(samples.count)
        let stdDev = sqrt(variance)
        // Confidence: more samples + lower variance -> higher confidence
        let sampleFactor = min(1.0, Double(samples.count) / 8.0)
        let stabilityFactor = max(0.0, 1.0 - (stdDev / 10.0))
        let confidence = max(0.0, min(1.0, 0.5 * sampleFactor + 0.5 * stabilityFactor))
        let bucket: DistanceBucket
        switch median {
        case let m where m > -55: bucket = .immediate
        case -70...(-55): bucket = .near
        case -95...(-70): bucket = .far
        default: bucket = .unknown
        }
        return (bucket, confidence)
    }
}
