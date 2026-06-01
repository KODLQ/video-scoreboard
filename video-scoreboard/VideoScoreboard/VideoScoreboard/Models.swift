import Foundation
import CoreGraphics

struct OverlayTransform: Codable, Equatable {
    var x: Double
    var y: Double
    var scale: Double
    var anchor: OverlayAnchor

    static let `default` = OverlayTransform(x: 0.1, y: 0.1, scale: 1.0, anchor: .topLeading)
}

enum OverlayAnchor: String, Codable, CaseIterable, Identifiable {
    case topLeading
    case topTrailing
    case center
    case bottomLeading
    case bottomTrailing

    var id: String { rawValue }
}

enum SportMode: String, Codable, CaseIterable, Identifiable {
    case tennis
    case padel
    case badminton
    case tableTennis
    case squash
    case racketlon
    case custom

    var id: String { rawValue }
    var label: String {
        switch self {
        case .tableTennis:
            return "Table Tennis"
        default:
            return rawValue.capitalized
        }
    }
}

enum SquashScoringMode: String, Codable, CaseIterable, Identifiable {
    case to9 = "To 9 (traditional)"
    case to11 = "To 11 (PAR)"

    var id: String { rawValue }
}

struct ScoreboardStyle: Codable, Equatable {
    var backgroundHex: String
    var textHex: String
    var opacity: Double
    var cornerRadius: Double

    static let standard = ScoreboardStyle(backgroundHex: "#101820", textHex: "#FFFFFF", opacity: 0.82, cornerRadius: 10)
}

struct ScoreboardTemplate: Codable, Equatable, Identifiable {
    var id: UUID
    var name: String
    var sportMode: SportMode
    var fields: [String]
    var style: ScoreboardStyle
    var pointsToWinGame: Int?
    var cappedFields: [String]?

    func validate() -> [String] {
        var errors: [String] = []
        if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append("Template name is required")
        }
        if fields.isEmpty {
            errors.append("At least one score field is required")
        }
        if !(0...1).contains(style.opacity) {
            errors.append("Opacity must be between 0 and 1")
        }
        if style.cornerRadius < 0 {
            errors.append("Corner radius must be >= 0")
        }
        return errors
    }
}

struct VideoProjectState: Codable, Equatable {
    var sourceVideoPath: String?
    var durationMs: Double
    var canvasSize: CGSizeData
    var activeTemplateId: UUID?
    var overlayTransform: OverlayTransform
    var scoreState: [String: Int]
    var setsToWin: Int
    var squashScoringMode: SquashScoringMode
    var tennisGamesPerSet: Int
    var tennisSetsToWin: Int
    var completedSets: [CompletedSetScore]
}

struct CompletedSetScore: Codable, Equatable {
    var playerA: Int
    var playerB: Int
}

struct CGSizeData: Codable, Equatable {
    var width: Double
    var height: Double

    static let zero = CGSizeData(width: 0, height: 0)
}

enum ExportState: Equatable {
    case idle
    case running(progress: Float)
    case done(outputPath: String)
    case failed(message: String)
}
