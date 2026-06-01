import SwiftUI
import AVKit

struct ContentView: View {
    @StateObject private var vm = AppViewModel()
    @State private var dragStart: CGPoint = .zero
    @State private var previewSize: CGSize = .zero
    @State private var customTemplateName = ""

    private let overlaySize = CGSize(width: 260, height: 150)

    var body: some View {
        NavigationSplitView {
            controlsPanel
                .frame(minWidth: 300)
        } detail: {
            videoWorkspace
                .padding()
        }
        .frame(minWidth: 1100, minHeight: 700)
        .alert("Template Validation", isPresented: Binding(get: { vm.validationMessage != nil }, set: { _ in vm.validationMessage = nil })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(vm.validationMessage ?? "")
        }
    }

    private var controlsPanel: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Video Scoreboard")
                    .font(.title2.bold())

                HStack {
                    Button("Import Video") { vm.openVideo() }
                    Button("Export") { vm.exportWithOverlay() }
                }

                HStack {
                    Button("Play") { vm.play() }
                    Button("Pause") { vm.pause() }
                    Button("+1 Frame") { vm.stepFrame() }
                }

                templateSelector
                gameFormatControls
                styleControls
                scoreEditor
                overlayControls
                exportStatus
            }
            .padding()
        }
    }

    private var gameFormatControls: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Game Format")
                .font(.headline)

            if vm.activeTemplate?.sportMode == .squash {
                Picker("Squash Scoring", selection: Binding(
                    get: { vm.project.squashScoringMode },
                    set: { mode in
                        vm.project.squashScoringMode = mode
                        let match = vm.templates.first {
                            $0.sportMode == .squash &&
                            (($0.pointsToWinGame == 9 && mode == .to9) || ($0.pointsToWinGame == 11 && mode == .to11))
                        }
                        if let match {
                            vm.applyTemplate(match)
                        }
                    })) {
                        ForEach(SquashScoringMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
            }

            if vm.activeTemplate?.sportMode == .squash {
                Picker("Sets To Win", selection: $vm.project.setsToWin) {
                    Text("1").tag(1)
                    Text("2").tag(2)
                    Text("3").tag(3)
                }
                .help("Best of 1/3/5 based on sets to win")
            }

            if vm.activeTemplate?.sportMode == .tennis {
                Picker("Games Per Set", selection: $vm.project.tennisGamesPerSet) {
                    Text("4").tag(4)
                    Text("6").tag(6)
                    Text("8").tag(8)
                    Text("10").tag(10)
                }
                Picker("Sets To Win", selection: $vm.project.tennisSetsToWin) {
                    Text("1").tag(1)
                    Text("2").tag(2)
                    Text("3").tag(3)
                }
                .help("Best of 1/3/5 based on sets to win")
            }

            if vm.activeTemplate?.sportMode == .racketlon {
                Text("Racketlon format: Table Tennis, Badminton, Squash, Tennis - each to 21")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var templateSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Templates")
                .font(.headline)

            Picker("Score Mode", selection: Binding(get: {
                vm.selectedTemplateId
            }, set: { newId in
                if let id = newId, let template = vm.templates.first(where: { $0.id == id }) {
                    vm.applyTemplate(template)
                }
            })) {
                ForEach(vm.templates) { t in
                    Text("\(t.name) (\(t.sportMode.label))").tag(Optional(t.id))
                }
            }

            HStack {
                TextField("Custom template name", text: $customTemplateName)
                Button("Save Current as Custom") {
                    guard !customTemplateName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
                    vm.saveAsCustomTemplate(name: customTemplateName)
                    customTemplateName = ""
                }
            }
        }
    }

    private var scoreEditor: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Score Controls")
                .font(.headline)

            if let template = vm.activeTemplate {
                ForEach(template.fields, id: \.self) { field in
                    HStack {
                        Text(field)
                        Spacer()
                        Button("-") { vm.decrement(field) }
                        Text("\(vm.project.scoreState[field, default: 0])")
                            .monospacedDigit()
                            .frame(minWidth: 24)
                        Button("+") { vm.increment(field) }
                    }
                }
            }
        }
    }

    private var styleControls: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Template Style")
                .font(.headline)

            HStack {
                Button("Dark") { vm.applyStyle(backgroundHex: "#101820", textHex: "#FFFFFF") }
                Button("Light") { vm.applyStyle(backgroundHex: "#F4F4F4", textHex: "#111111") }
                Button("Blue") { vm.applyStyle(backgroundHex: "#0B3D91", textHex: "#FFFFFF") }
                Button("Green") { vm.applyStyle(backgroundHex: "#104A2E", textHex: "#FFFFFF") }
            }

            HStack {
                Text("Opacity")
                Slider(value: Binding(
                    get: { vm.activeTemplate?.style.opacity ?? 0.82 },
                    set: { vm.applyStyle(opacity: $0) }
                ), in: 0.3...1.0)
            }

            HStack {
                Text("Corners")
                Slider(value: Binding(
                    get: { vm.activeTemplate?.style.cornerRadius ?? 10 },
                    set: { vm.applyStyle(cornerRadius: $0) }
                ), in: 0...18)
            }
        }
    }

    private var overlayControls: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Overlay")
                .font(.headline)

            Toggle("Snap guides", isOn: $vm.shouldSnap)

            Picker("Anchor", selection: Binding(get: {
                vm.project.overlayTransform.anchor
            }, set: { vm.setAnchor($0) })) {
                ForEach(OverlayAnchor.allCases) { a in
                    Text(a.rawValue).tag(a)
                }
            }
        }
    }

    private var exportStatus: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Export Status")
                .font(.headline)
            switch vm.exportState {
            case .idle:
                Text("Idle")
            case .running(let progress):
                ProgressView(value: Double(progress))
                Button("Cancel Export") { vm.cancelExport() }
            case .done(let path):
                Text("Done: \(path)")
                    .textSelection(.enabled)
            case .failed(let message):
                Text("Failed: \(message)")
                    .foregroundStyle(.red)
            }
        }
    }

    private var videoWorkspace: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                Rectangle()
                    .fill(.black.opacity(0.92))

                if let player = vm.player {
                    VideoPlayer(player: player)
                        .onAppear {
                            previewSize = geo.size
                        }
                        .onChange(of: geo.size) { _, newSize in
                            previewSize = newSize
                        }
                } else {
                    ContentUnavailableView("Import a video to start", systemImage: "video")
                }

                if let template = vm.activeTemplate {
                    ScoreboardOverlayView(
                        template: template,
                        scoreState: vm.project.scoreState,
                        tennisSetsToWin: vm.project.tennisSetsToWin,
                        squashSetsToWin: vm.project.setsToWin,
                        completedSets: vm.project.completedSets
                    )
                        .frame(width: overlaySize.width, height: overlaySize.height, alignment: .topLeading)
                        .position(x: vm.overlayPixelPosition(previewSize: previewSize).x + overlaySize.width / 2,
                                  y: vm.overlayPixelPosition(previewSize: previewSize).y + overlaySize.height / 2)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    if value.startLocation == value.location {
                                        dragStart = vm.overlayPixelPosition(previewSize: previewSize)
                                    }
                                    let next = CGPoint(
                                        x: dragStart.x + value.translation.width,
                                        y: dragStart.y + value.translation.height
                                    )
                                    vm.updateOverlayPosition(next, previewSize: previewSize, overlaySize: overlaySize)
                                }
                        )
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
