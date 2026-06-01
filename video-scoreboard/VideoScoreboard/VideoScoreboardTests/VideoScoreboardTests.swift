import Testing
import CoreGraphics
import Foundation
@testable import VideoScoreboard

struct VideoScoreboardTests {

    @Test func overlay_is_constrained_to_preview_bounds() async throws {
        let result = OverlayMath.constrainedPosition(
            CGPoint(x: 900, y: -40),
            in: CGSize(width: 640, height: 360),
            overlaySize: CGSize(width: 260, height: 120)
        )

        #expect(result.x == 380)
        #expect(result.y == 0)
    }

    @Test func invalid_template_fails_validation() async throws {
        let template = ScoreboardTemplate(
            id: UUID(),
            name: "",
            sportMode: .custom,
            fields: [],
            style: ScoreboardStyle(backgroundHex: "#000000", textHex: "#FFFFFF", opacity: 1.2, cornerRadius: -1),
            pointsToWinGame: nil,
            cappedFields: nil
        )

        let errors = template.validate()
        #expect(errors.count >= 3)
    }

    @Test func template_switch_preserves_shared_fields() async throws {
        let vm = await MainActor.run { AppViewModel() }

        let first = await MainActor.run { vm.templates[0] }
        await MainActor.run {
            vm.applyTemplate(first)
            vm.project.scoreState[first.fields[0]] = 4
        }

        let replacement = ScoreboardTemplate(
            id: UUID(),
            name: "Custom Switch",
            sportMode: .custom,
            fields: [first.fields[0], "New Field"],
            style: .standard,
            pointsToWinGame: nil,
            cappedFields: nil
        )

        await MainActor.run {
            vm.applyTemplate(replacement)
        }

        let kept = await MainActor.run { vm.project.scoreState[first.fields[0]] }
        let newField = await MainActor.run { vm.project.scoreState["New Field"] }

        #expect(kept == 4)
        #expect(newField == 0)
    }
}
