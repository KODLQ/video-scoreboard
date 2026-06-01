import Foundation

actor TemplateStore {
    private let filename = "scoreboard-templates.json"

    func loadCustomTemplates() -> [ScoreboardTemplate] {
        guard let url = try? fileURL(),
              let data = try? Data(contentsOf: url),
              let templates = try? JSONDecoder().decode([ScoreboardTemplate].self, from: data) else {
            return []
        }
        return templates
    }

    func saveCustomTemplates(_ templates: [ScoreboardTemplate]) throws {
        let data = try JSONEncoder().encode(templates)
        let url = try fileURL()
        try data.write(to: url, options: .atomic)
    }

    private func fileURL() throws -> URL {
        let fm = FileManager.default
        let base = try fm.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
        let appDir = base.appendingPathComponent("VideoScoreboard", isDirectory: true)
        if !fm.fileExists(atPath: appDir.path) {
            try fm.createDirectory(at: appDir, withIntermediateDirectories: true)
        }
        return appDir.appendingPathComponent(filename)
    }
}
