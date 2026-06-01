import SwiftUI
import AVFoundation
import AVKit
import AppKit
import Combine

@MainActor
final class AppViewModel: ObservableObject {
    @Published var player: AVPlayer?
    @Published var project = VideoProjectState(
        sourceVideoPath: nil,
        durationMs: 0,
        canvasSize: .zero,
        activeTemplateId: nil,
        overlayTransform: .default,
        scoreState: [:],
        setsToWin: 3,
        squashScoringMode: .to11,
        tennisGamesPerSet: 6,
        tennisSetsToWin: 2,
        completedSets: []
    )
    @Published var templates: [ScoreboardTemplate] = []
    @Published var customTemplates: [ScoreboardTemplate] = []
    @Published var selectedTemplateId: UUID?
    @Published var exportState: ExportState = .idle
    @Published var shouldSnap = true
    @Published var validationMessage: String?

    private let templateStore = TemplateStore()
    private var exportTask: Task<Void, Never>?

    init() {
        templates = Self.builtInTemplates
        selectedTemplateId = templates.first?.id
        if let first = templates.first {
            applyTemplate(first)
        }
        Task {
            let persisted = await templateStore.loadCustomTemplates()
            await MainActor.run {
                self.customTemplates = persisted
                self.templates.append(contentsOf: persisted)
            }
        }
    }

    var activeTemplate: ScoreboardTemplate? {
        templates.first { $0.id == selectedTemplateId }
    }

    func openVideo() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.movie]
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowsMultipleSelection = false

        if panel.runModal() == .OK, let url = panel.url {
            loadVideo(url)
        }
    }

    func loadVideo(_ url: URL) {
        let asset = AVAsset(url: url)
        let item = AVPlayerItem(asset: asset)
        self.player = AVPlayer(playerItem: item)
        project.sourceVideoPath = url.path
        project.durationMs = asset.duration.seconds.isFinite ? asset.duration.seconds * 1000 : 0
    }

    func play() { player?.play() }
    func pause() { player?.pause() }

    func seek(by deltaSeconds: Double) {
        guard let player else { return }
        let current = player.currentTime().seconds
        let next = max(0, current + deltaSeconds)
        player.seek(to: CMTime(seconds: next, preferredTimescale: 600))
    }

    func stepFrame() {
        seek(by: 1.0 / 30.0)
    }

    func setAnchor(_ anchor: OverlayAnchor) {
        project.overlayTransform.anchor = anchor
    }

    func updateOverlayPosition(_ point: CGPoint, previewSize: CGSize, overlaySize: CGSize) {
        var p = OverlayMath.constrainedPosition(point, in: previewSize, overlaySize: overlaySize)
        if shouldSnap {
            p = OverlayMath.snapPosition(p, in: previewSize, overlaySize: overlaySize)
        }

        project.overlayTransform.x = p.x / max(1, previewSize.width)
        project.overlayTransform.y = p.y / max(1, previewSize.height)
        project.canvasSize = CGSizeData(width: previewSize.width, height: previewSize.height)
    }

    func overlayPixelPosition(previewSize: CGSize) -> CGPoint {
        CGPoint(
            x: project.overlayTransform.x * previewSize.width,
            y: project.overlayTransform.y * previewSize.height
        )
    }

    func applyTemplate(_ template: ScoreboardTemplate) {
        let errors = template.validate()
        guard errors.isEmpty else {
            validationMessage = errors.joined(separator: "\n")
            return
        }
        validationMessage = nil

        let oldState = project.scoreState
        var next: [String: Int] = [:]
        for key in template.fields {
            next[key] = oldState[key] ?? 0
        }

        project.scoreState = next
        project.completedSets = []
        selectedTemplateId = template.id
        project.activeTemplateId = template.id
    }

    func increment(_ field: String) {
        guard let template = activeTemplate else {
            project.scoreState[field, default: 0] += 1
            return
        }

        project.scoreState[field, default: 0] += 1

        switch template.sportMode {
        case .squash:
            if field.contains("Points") {
                evaluateRallySetWin(
                    target: template.pointsToWinGame ?? 11,
                    playerAPointsKey: "Player A Points",
                    playerBPointsKey: "Player B Points",
                    playerASetsKey: "Player A Sets",
                    playerBSetsKey: "Player B Sets",
                    setsToWin: project.setsToWin
                )
            }
        case .tableTennis:
            if field.contains("Points") {
                evaluateRallySetWin(
                    target: template.pointsToWinGame ?? 11,
                    playerAPointsKey: "Player A Points",
                    playerBPointsKey: "Player B Points",
                    playerASetsKey: "Player A Games",
                    playerBSetsKey: "Player B Games",
                    setsToWin: project.setsToWin
                )
            } else if field.contains("Games") {
                // Manual override still allowed for games.
            }
        case .tennis:
            if field.contains("Games") {
                evaluateRallySetWin(
                    target: project.tennisGamesPerSet,
                    playerAPointsKey: "Player A Games",
                    playerBPointsKey: "Player B Games",
                    playerASetsKey: "Player A Sets",
                    playerBSetsKey: "Player B Sets",
                    setsToWin: project.tennisSetsToWin
                )
            }
        case .racketlon:
            // Racketlon fields are to 21 per discipline; no rollover.
            if let cap = template.pointsToWinGame, let capped = template.cappedFields, capped.contains(field) {
                project.scoreState[field] = min(cap, project.scoreState[field, default: 0])
            }
        default:
            break
        }
    }

    func decrement(_ field: String) {
        project.scoreState[field, default: 0] = max(0, project.scoreState[field, default: 0] - 1)
    }

    func saveAsCustomTemplate(name: String) {
        guard var t = activeTemplate else { return }
        t.id = UUID()
        t.name = name
        t.sportMode = .custom

        let errors = t.validate()
        guard errors.isEmpty else {
            validationMessage = errors.joined(separator: "\n")
            return
        }

        customTemplates.append(t)
        templates.append(t)
        Task {
            try? await templateStore.saveCustomTemplates(customTemplates)
        }
    }

    func applyStyle(backgroundHex: String? = nil, textHex: String? = nil, opacity: Double? = nil, cornerRadius: Double? = nil) {
        guard let id = selectedTemplateId, let idx = templates.firstIndex(where: { $0.id == id }) else { return }
        if let backgroundHex { templates[idx].style.backgroundHex = backgroundHex }
        if let textHex { templates[idx].style.textHex = textHex }
        if let opacity { templates[idx].style.opacity = opacity }
        if let cornerRadius { templates[idx].style.cornerRadius = cornerRadius }

        if let cidx = customTemplates.firstIndex(where: { $0.id == id }) {
            customTemplates[cidx] = templates[idx]
            Task { try? await templateStore.saveCustomTemplates(customTemplates) }
        }
    }

    func exportWithOverlay() {
        guard project.sourceVideoPath != nil else {
            exportState = .failed(message: "Import a video first")
            return
        }

        let panel = NSSavePanel()
        panel.allowedContentTypes = [.mpeg4Movie]
        panel.nameFieldStringValue = "VideoScoreboard-Export.mp4"

        guard panel.runModal() == .OK, let destination = panel.url else { return }

        exportTask?.cancel()
        exportTask = Task { [weak self] in
            await self?.runExport(destination: destination)
        }
    }

    func cancelExport() {
        exportTask?.cancel()
        exportTask = nil
        exportState = .idle
    }

    private func runExport(destination: URL) async {
        guard let sourcePath = project.sourceVideoPath else { return }
        let sourceURL = URL(fileURLWithPath: sourcePath)
        let asset = AVAsset(url: sourceURL)

        do {
            let composition = AVMutableComposition()
            guard let videoTrack = try await asset.loadTracks(withMediaType: .video).first,
                  let compTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else {
                exportState = .failed(message: "No video track found")
                return
            }

            let duration = try await asset.load(.duration)
            try compTrack.insertTimeRange(CMTimeRange(start: .zero, duration: duration), of: videoTrack, at: .zero)
            compTrack.preferredTransform = try await videoTrack.load(.preferredTransform)

            let renderSize = try await videoTrack.load(.naturalSize)
            let videoComposition = AVMutableVideoComposition()
            videoComposition.renderSize = renderSize
            videoComposition.frameDuration = CMTime(value: 1, timescale: 30)

            let instruction = AVMutableVideoCompositionInstruction()
            instruction.timeRange = CMTimeRange(start: .zero, duration: duration)
            let layerInstruction = AVMutableVideoCompositionLayerInstruction(assetTrack: compTrack)
            instruction.layerInstructions = [layerInstruction]
            videoComposition.instructions = [instruction]

            let parentLayer = CALayer()
            parentLayer.frame = CGRect(origin: .zero, size: renderSize)
            let videoLayer = CALayer()
            videoLayer.frame = parentLayer.frame
            parentLayer.addSublayer(videoLayer)

            let overlayLayer = CATextLayer()
            overlayLayer.string = overlaySummaryText()
            overlayLayer.foregroundColor = NSColor.white.cgColor
            overlayLayer.backgroundColor = NSColor.black.withAlphaComponent(0.7).cgColor
            overlayLayer.cornerRadius = 8
            overlayLayer.alignmentMode = .left
            overlayLayer.fontSize = 20
            overlayLayer.contentsScale = NSScreen.main?.backingScaleFactor ?? 2
            overlayLayer.frame = CGRect(
                x: CGFloat(project.overlayTransform.x) * max(1, renderSize.width - 260),
                y: CGFloat(project.overlayTransform.y) * max(1, renderSize.height - 90),
                width: 260,
                height: 90
            )
            parentLayer.addSublayer(overlayLayer)

            videoComposition.animationTool = AVVideoCompositionCoreAnimationTool(postProcessingAsVideoLayer: videoLayer, in: parentLayer)

            if FileManager.default.fileExists(atPath: destination.path) {
                try FileManager.default.removeItem(at: destination)
            }

            guard let export = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
                exportState = .failed(message: "Export session failed to initialize")
                return
            }

            export.outputURL = destination
            export.outputFileType = .mp4
            export.videoComposition = videoComposition

            exportState = .running(progress: 0)
            try await monitor(export: export)

            if export.status == .completed {
                exportState = .done(outputPath: destination.path)
            } else if export.status == .cancelled {
                exportState = .idle
            } else {
                exportState = .failed(message: export.error?.localizedDescription ?? "Unknown export failure")
            }
        } catch {
            exportState = .failed(message: error.localizedDescription)
        }
    }

    private func monitor(export: AVAssetExportSession) async throws {
        await withTaskGroup(of: Void.self) { group in
            group.addTask {
                while !Task.isCancelled {
                    await MainActor.run {
                        if case .running = self.exportState {
                            self.exportState = .running(progress: export.progress)
                        }
                    }
                    if export.status != .unknown && export.status != .waiting && export.status != .exporting {
                        break
                    }
                    try? await Task.sleep(nanoseconds: 120_000_000)
                }
            }

            group.addTask {
                await export.export()
            }

            await group.waitForAll()
        }
    }

    private func overlaySummaryText() -> String {
        guard let template = activeTemplate else { return "Scoreboard" }
        let fields = template.fields.map { "\($0): \(project.scoreState[$0, default: 0])" }.joined(separator: "   ")
        if template.sportMode == .squash {
            let mode = project.squashScoringMode == .to9 ? "To9" : "To11"
            return "Squash \(mode), Best of \(project.setsToWin * 2 - 1)   \(fields)"
        }
        if template.sportMode == .tennis {
            return "Tennis Set: \(project.tennisGamesPerSet) games, Best of \(project.tennisSetsToWin * 2 - 1)   \(fields)"
        }
        if template.sportMode == .racketlon {
            let totalA = (project.scoreState["TT A"] ?? 0) + (project.scoreState["BD A"] ?? 0) + (project.scoreState["SQ A"] ?? 0) + (project.scoreState["TN A"] ?? 0)
            let totalB = (project.scoreState["TT B"] ?? 0) + (project.scoreState["BD B"] ?? 0) + (project.scoreState["SQ B"] ?? 0) + (project.scoreState["TN B"] ?? 0)
            return "Racketlon 4x21   Total A: \(totalA)   Total B: \(totalB)   \(fields)"
        }
        return fields
    }

    private func evaluateRallySetWin(
        target: Int,
        playerAPointsKey: String,
        playerBPointsKey: String,
        playerASetsKey: String,
        playerBSetsKey: String,
        setsToWin: Int
    ) {
        let aPoints = project.scoreState[playerAPointsKey, default: 0]
        let bPoints = project.scoreState[playerBPointsKey, default: 0]
        let margin = abs(aPoints - bPoints)

        guard max(aPoints, bPoints) >= target && margin >= 2 else { return }

        if aPoints > bPoints {
            project.scoreState[playerASetsKey, default: 0] += 1
        } else {
            project.scoreState[playerBSetsKey, default: 0] += 1
        }
        project.completedSets.append(CompletedSetScore(playerA: aPoints, playerB: bPoints))

        let aSets = project.scoreState[playerASetsKey, default: 0]
        let bSets = project.scoreState[playerBSetsKey, default: 0]
        let matchWon = aSets >= setsToWin || bSets >= setsToWin

        // If match is still live, reset current set points/games for the next set.
        if !matchWon {
            project.scoreState[playerAPointsKey] = 0
            project.scoreState[playerBPointsKey] = 0
        }
    }

    static let builtInTemplates: [ScoreboardTemplate] = [
        ScoreboardTemplate(
            id: UUID(),
            name: "Tennis Match",
            sportMode: .tennis,
            fields: ["Player A Games", "Player B Games", "Player A Sets", "Player B Sets"],
            style: .standard,
            pointsToWinGame: nil,
            cappedFields: nil
        ),
        ScoreboardTemplate(
            id: UUID(),
            name: "Padel Match",
            sportMode: .padel,
            fields: ["Team A Games", "Team B Games", "Team A Sets", "Team B Sets"],
            style: .standard,
            pointsToWinGame: nil,
            cappedFields: nil
        ),
        ScoreboardTemplate(
            id: UUID(),
            name: "Badminton Match",
            sportMode: .badminton,
            fields: ["Player A Points", "Player B Points", "Game"],
            style: .standard,
            pointsToWinGame: nil,
            cappedFields: nil
        ),
        ScoreboardTemplate(
            id: UUID(),
            name: "Table Tennis (To 11)",
            sportMode: .tableTennis,
            fields: ["Player A Points", "Player B Points", "Player A Games", "Player B Games"],
            style: .standard,
            pointsToWinGame: 11,
            cappedFields: ["Player A Points", "Player B Points"]
        ),
        ScoreboardTemplate(
            id: UUID(),
            name: "Table Tennis (To 21)",
            sportMode: .tableTennis,
            fields: ["Player A Points", "Player B Points", "Player A Games", "Player B Games"],
            style: .standard,
            pointsToWinGame: 21,
            cappedFields: ["Player A Points", "Player B Points"]
        ),
        ScoreboardTemplate(
            id: UUID(),
            name: "Squash Traditional (To 9)",
            sportMode: .squash,
            fields: ["Player A Points", "Player B Points", "Player A Sets", "Player B Sets"],
            style: .standard,
            pointsToWinGame: 9,
            cappedFields: ["Player A Points", "Player B Points"]
        ),
        ScoreboardTemplate(
            id: UUID(),
            name: "Squash PAR (To 11)",
            sportMode: .squash,
            fields: ["Player A Points", "Player B Points", "Player A Sets", "Player B Sets"],
            style: .standard,
            pointsToWinGame: 11,
            cappedFields: ["Player A Points", "Player B Points"]
        ),
        ScoreboardTemplate(
            id: UUID(),
            name: "Racketlon (4 x 21)",
            sportMode: .racketlon,
            fields: ["TT A", "TT B", "BD A", "BD B", "SQ A", "SQ B", "TN A", "TN B"],
            style: .standard,
            pointsToWinGame: 21,
            cappedFields: ["TT A", "TT B", "BD A", "BD B", "SQ A", "SQ B", "TN A", "TN B"]
        ),
    ]
}
