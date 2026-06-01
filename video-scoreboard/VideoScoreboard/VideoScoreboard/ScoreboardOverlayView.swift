import SwiftUI

struct ScoreboardOverlayView: View {
    let template: ScoreboardTemplate
    let scoreState: [String: Int]
    let tennisSetsToWin: Int
    let squashSetsToWin: Int
    let completedSets: [CompletedSetScore]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(template.name)
                .font(.headline.weight(.semibold))
                .foregroundStyle(foregroundColor)

            if template.sportMode == .racketlon {
                racketlonRows
            } else {
                setRows
            }
        }
        .padding(12)
        .frame(width: 320)
        .background(backgroundColor.opacity(template.style.opacity))
        .clipShape(RoundedRectangle(cornerRadius: template.style.cornerRadius, style: .continuous))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Scoreboard overlay")
    }

    private var setRows: some View {
        let slots = setSlots()
        return VStack(alignment: .leading, spacing: 8) {
            setRow(label: "Player 1", player: "A", slots: slots)
            setRow(label: "Player 2", player: "B", slots: slots)
        }
    }

    private func setRow(label: String, player: String, slots: Int) -> some View {
        HStack(spacing: 8) {
            Text("\(label):")
                .foregroundStyle(foregroundColor)
                .frame(width: 74, alignment: .leading)
            ForEach(0..<slots, id: \.self) { idx in
                let value = setValue(player: player, slotIndex: idx)
                let isWon = idx < completedSets.count
                let isCurrent = idx == completedSets.count
                SetCell(value: value, isWon: isWon, isCurrent: isCurrent, textColor: foregroundColor)
            }
        }
    }

    private var racketlonRows: some View {
        VStack(alignment: .leading, spacing: 6) {
            racketlonRow(title: "Table Tennis", aKey: "TT A", bKey: "TT B")
            racketlonRow(title: "Badminton", aKey: "BD A", bKey: "BD B")
            racketlonRow(title: "Squash", aKey: "SQ A", bKey: "SQ B")
            racketlonRow(title: "Tennis", aKey: "TN A", bKey: "TN B")
        }
    }

    private func racketlonRow(title: String, aKey: String, bKey: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(foregroundColor)
                .frame(width: 105, alignment: .leading)
            Text("\(scoreState[aKey, default: 0])")
                .monospacedDigit()
                .frame(width: 30)
            Text("-")
                .foregroundStyle(foregroundColor.opacity(0.8))
            Text("\(scoreState[bKey, default: 0])")
                .monospacedDigit()
                .frame(width: 30)
            Spacer()
        }
        .foregroundStyle(foregroundColor)
    }

    private var foregroundColor: Color {
        Color(hex: template.style.textHex) ?? .white
    }

    private var backgroundColor: Color {
        Color(hex: template.style.backgroundHex) ?? .black
    }

    private func setValue(player: String, slotIndex: Int) -> Int {
        if slotIndex < completedSets.count {
            return player == "A" ? completedSets[slotIndex].playerA : completedSets[slotIndex].playerB
        }
        if slotIndex == completedSets.count {
            return currentSetLiveValue(player: player)
        }
        return 0
    }

    private func currentSetLiveValue(player: String) -> Int {
        switch template.sportMode {
        case .tennis:
            return scoreState[player == "A" ? "Player A Games" : "Player B Games", default: 0]
        case .squash, .tableTennis:
            return scoreState[player == "A" ? "Player A Points" : "Player B Points", default: 0]
        case .padel:
            return scoreState[player == "A" ? "Team A Games" : "Team B Games", default: 0]
        default:
            return 0
        }
    }

    private func setSlots() -> Int {
        switch template.sportMode {
        case .tennis:
            return max(1, tennisSetsToWin * 2 - 1)
        case .squash:
            return max(1, squashSetsToWin * 2 - 1)
        default:
            return 3
        }
    }

    private func setsWon(player: String) -> Int {
        if template.sportMode == .tableTennis {
            let key = player == "A" ? "Player A Games" : "Player B Games"
            return scoreState[key, default: 0]
        }
        if template.sportMode == .tennis || template.sportMode == .squash || template.sportMode == .padel {
            if let field = template.fields.first(where: { $0.contains("\(player) Sets") }) {
                return scoreState[field, default: 0]
            }
        }
        return 0
    }
}

private struct SetCell: View {
    let value: Int
    let isWon: Bool
    let isCurrent: Bool
    let textColor: Color

    var body: some View {
        Text("\(value)")
            .monospacedDigit()
            .font(.subheadline.weight(.bold))
            .foregroundStyle(isWon ? Color.white : textColor)
            .frame(width: 30, height: 22)
            .background(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(fillColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .stroke(isCurrent ? Color.yellow : Color.clear, lineWidth: 1)
            )
    }

    private var fillColor: Color {
        if isWon { return Color.green.opacity(0.75) }
        if isCurrent { return Color.yellow.opacity(0.35) }
        return Color.white.opacity(0.08)
    }
}

private extension Color {
    init?(hex: String) {
        var value = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        value = value.replacingOccurrences(of: "#", with: "")
        guard value.count == 6, let int = UInt64(value, radix: 16) else { return nil }
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self = Color(.sRGB, red: r, green: g, blue: b, opacity: 1)
    }
}
