import Foundation

/// PGA Tour average expected strokes data for strokes gained calculations.
/// Data sourced from publicly available PGA Tour strokes gained baselines.
enum BaselineData {

    // MARK: - Tee Shots (distance in yards)

    static let teeData: [(distance: Double, expectedStrokes: Double)] = [
        (100, 2.92),
        (120, 2.99),
        (140, 2.97),
        (150, 2.99),
        (160, 3.04),
        (170, 3.08),
        (180, 3.12),
        (190, 3.17),
        (200, 3.21),
        (220, 3.32),
        (240, 3.45),
        (260, 3.58),
        (280, 3.71),
        (300, 3.84),
        (320, 3.97),
        (340, 4.08),
        (360, 4.17),
        (380, 4.28),
        (400, 4.41),
        (420, 4.54),
        (440, 4.65),
        (460, 4.74),
        (480, 4.82),
        (500, 4.89),
        (520, 4.96),
        (540, 5.03),
        (560, 5.10),
        (580, 5.17),
        (600, 5.24),
    ]

    // MARK: - Fairway (distance in yards)

    static let fairwayData: [(distance: Double, expectedStrokes: Double)] = [
        (20, 2.40),
        (30, 2.43),
        (40, 2.51),
        (50, 2.58),
        (60, 2.62),
        (70, 2.66),
        (80, 2.70),
        (90, 2.75),
        (100, 2.80),
        (110, 2.82),
        (120, 2.85),
        (130, 2.88),
        (140, 2.91),
        (150, 2.95),
        (160, 2.99),
        (170, 3.03),
        (180, 3.08),
        (190, 3.15),
        (200, 3.21),
        (210, 3.28),
        (220, 3.35),
        (230, 3.42),
        (240, 3.50),
        (250, 3.58),
        (260, 3.66),
        (270, 3.73),
        (280, 3.81),
    ]

    // MARK: - Rough (distance in yards)

    static let roughData: [(distance: Double, expectedStrokes: Double)] = [
        (20, 2.55),
        (30, 2.60),
        (40, 2.66),
        (50, 2.72),
        (60, 2.77),
        (70, 2.82),
        (80, 2.87),
        (90, 2.92),
        (100, 2.97),
        (110, 3.01),
        (120, 3.05),
        (130, 3.09),
        (140, 3.14),
        (150, 3.18),
        (160, 3.23),
        (170, 3.28),
        (180, 3.34),
        (190, 3.42),
        (200, 3.49),
        (210, 3.56),
        (220, 3.64),
        (230, 3.72),
        (240, 3.80),
        (250, 3.88),
    ]

    // MARK: - Sand / Bunker (distance in yards)

    static let sandData: [(distance: Double, expectedStrokes: Double)] = [
        (10, 2.33),
        (20, 2.53),
        (30, 2.65),
        (40, 2.78),
        (50, 2.90),
        (60, 2.99),
        (70, 3.07),
        (80, 3.14),
        (90, 3.22),
        (100, 3.30),
        (110, 3.38),
        (120, 3.46),
        (130, 3.53),
        (140, 3.60),
        (150, 3.68),
        (160, 3.76),
    ]

    // MARK: - Recovery (distance in yards)

    static let recoveryData: [(distance: Double, expectedStrokes: Double)] = [
        (20, 2.78),
        (40, 2.90),
        (60, 3.02),
        (80, 3.14),
        (100, 3.26),
        (120, 3.38),
        (140, 3.48),
        (160, 3.58),
        (180, 3.68),
        (200, 3.78),
        (220, 3.88),
        (240, 3.98),
    ]

    // MARK: - Green / Putting (distance in feet)

    static let greenData: [(distance: Double, expectedStrokes: Double)] = [
        (1, 1.001),
        (2, 1.009),
        (3, 1.040),
        (4, 1.100),
        (5, 1.150),
        (6, 1.210),
        (7, 1.260),
        (8, 1.310),
        (9, 1.350),
        (10, 1.390),
        (11, 1.430),
        (12, 1.470),
        (13, 1.500),
        (14, 1.530),
        (15, 1.560),
        (16, 1.590),
        (17, 1.610),
        (18, 1.630),
        (19, 1.650),
        (20, 1.670),
        (21, 1.690),
        (22, 1.710),
        (23, 1.720),
        (24, 1.740),
        (25, 1.760),
        (30, 1.840),
        (35, 1.910),
        (40, 1.960),
        (45, 2.000),
        (50, 2.040),
        (55, 2.070),
        (60, 2.100),
        (70, 2.150),
        (80, 2.190),
        (90, 2.220),
    ]

    // MARK: - Lookup

    /// Look up expected strokes for a given lie type and distance.
    /// Distance should be in yards for all lies except green (which uses feet).
    static func expectedStrokes(lieType: LieType, distance: Double) -> Double {
        let data: [(distance: Double, expectedStrokes: Double)]

        switch lieType {
        case .tee:
            data = teeData
        case .fairway:
            data = fairwayData
        case .rough:
            data = roughData
        case .sand:
            data = sandData
        case .recovery:
            data = recoveryData
        case .green:
            data = greenData
        }

        return interpolate(data: data, distance: distance)
    }

    /// Linear interpolation between data points
    private static func interpolate(
        data: [(distance: Double, expectedStrokes: Double)],
        distance: Double
    ) -> Double {
        guard !data.isEmpty else { return 3.0 }

        // Clamp to data range
        if distance <= data.first!.distance {
            return data.first!.expectedStrokes
        }
        if distance >= data.last!.distance {
            // Extrapolate linearly beyond the last point
            let last = data.last!
            let secondLast = data[data.count - 2]
            let slope = (last.expectedStrokes - secondLast.expectedStrokes) /
                        (last.distance - secondLast.distance)
            return last.expectedStrokes + slope * (distance - last.distance)
        }

        // Find surrounding data points and interpolate
        for i in 0..<(data.count - 1) {
            let lower = data[i]
            let upper = data[i + 1]

            if distance >= lower.distance && distance <= upper.distance {
                let fraction = (distance - lower.distance) / (upper.distance - lower.distance)
                return lower.expectedStrokes + fraction * (upper.expectedStrokes - lower.expectedStrokes)
            }
        }

        return data.last!.expectedStrokes
    }

    /// Expected strokes when holed out (in the hole)
    static let holedOut: Double = 0.0
}
