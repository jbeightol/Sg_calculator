import Foundation

enum ExportManager {

    /// Export a round as a CSV string
    static func exportCSV(round: Round) -> String {
        var csv = "Hole,Par,Shot,Lie,Distance to Pin,Unit,Strokes Gained,SG Category\n"

        for hole in round.sortedHoles {
            for shot in hole.sortedShots {
                let unit = shot.lieType == .green ? "ft" : "yds"
                let sgValue = shot.strokesGained.map { String(format: "%.3f", $0) } ?? ""
                let category = shot.sgCategory?.rawValue ?? ""

                csv += "\(hole.number),\(hole.par),\(shot.sequence),"
                csv += "\(shot.lieType.displayName),"
                csv += String(format: "%.1f", shot.distanceToPin) + ","
                csv += "\(unit),\(sgValue),\(category)\n"
            }
        }

        // Summary rows
        csv += "\nSummary\n"
        csv += "Category,Strokes Gained\n"
        for category in SGCategory.allCases {
            let sg = round.strokesGained(for: category)
            csv += "\(category.rawValue),\(String(format: "%.3f", sg))\n"
        }
        csv += "Total,\(String(format: "%.3f", round.totalStrokesGained))\n"

        return csv
    }

    /// Export a round as JSON string
    static func exportJSON(round: Round) -> String {
        var data: [String: Any] = [
            "courseName": round.courseName,
            "date": ISO8601DateFormatter().string(from: round.date),
            "totalStrokes": round.totalStrokes,
            "scoreToPar": round.scoreToPar,
            "totalStrokesGained": round.totalStrokesGained,
        ]

        var categories: [String: Double] = [:]
        for category in SGCategory.allCases {
            categories[category.rawValue] = round.strokesGained(for: category)
        }
        data["strokesGainedByCategory"] = categories

        var holesData: [[String: Any]] = []
        for hole in round.sortedHoles where !hole.shots.isEmpty {
            var holeDict: [String: Any] = [
                "number": hole.number,
                "par": hole.par,
                "strokes": hole.totalStrokes,
                "strokesGained": hole.totalStrokesGained,
            ]

            var shotsData: [[String: Any]] = []
            for shot in hole.sortedShots {
                var shotDict: [String: Any] = [
                    "sequence": shot.sequence,
                    "lie": shot.lieType.displayName,
                    "distanceToPin": shot.distanceToPin,
                    "unit": shot.lieType == .green ? "ft" : "yds",
                    "latitude": shot.latitude,
                    "longitude": shot.longitude,
                ]
                if let sg = shot.strokesGained {
                    shotDict["strokesGained"] = sg
                }
                if let cat = shot.sgCategory {
                    shotDict["category"] = cat.rawValue
                }
                shotsData.append(shotDict)
            }
            holeDict["shots"] = shotsData
            holesData.append(holeDict)
        }
        data["holes"] = holesData

        if let jsonData = try? JSONSerialization.data(withJSONObject: data, options: .prettyPrinted),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            return jsonString
        }
        return "{}"
    }
}
