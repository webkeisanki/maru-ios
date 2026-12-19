import ActivityKit
import SwiftUI

struct ContentView: View {
    @State private var isAwake = false
    @State private var endsAt: Date?
    @State private var lastError: String?
    @State private var busy = false

    private var mood: (imageName: String, message: String) { MaruMood.current() }

    var body: some View {
        ZStack {
            Color(red: 0.97, green: 0.95, blue: 0.93).ignoresSafeArea()
            VStack(spacing: 20) {
                Spacer()
                Image(isAwake ? mood.imageName : "maru-sleep")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 280, maxHeight: 280)
                Text(isAwake ? mood.message : "マルは寝てるで")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.primary)
                statusLine
                if let lastError {
                    Text(lastError)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                Spacer()
                Button(action: { isAwake ? sleep() : wake() }) {
                    Group {
                        if busy { ProgressView().tint(.white) }
                        else { Text(isAwake ? "マルを寝かせる" : "マルを起こす").font(.headline) }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.white)
                .background(isAwake ? Color.gray : Color.orange, in: Capsule())
                .disabled(busy)
                .padding(.horizontal, 32)
                Text("起こすと、ロック画面とダイナミックアイランドに最大8時間おるで")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .padding(.bottom, 24)
            }
        }
        .onAppear { refreshState() }
    }

    @ViewBuilder private var statusLine: some View {
        HStack(spacing: 6) {
            Circle().fill(isAwake ? Color.orange : Color.gray.opacity(0.5)).frame(width: 8, height: 8)
            if isAwake, let endsAt {
                Text("起きてる ・ ") + Text(endsAt, style: .time) + Text("まで")
            } else {
                Text("寝てる")
            }
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }

    private func refreshState() {
        if let activity = Activity<MaruAttributes>.activities.first {
            isAwake = true
            endsAt = activity.content.state.endsAt
        } else {
            isAwake = false
            endsAt = nil
        }
    }

    private func wake() {
        lastError = nil
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            lastError = "Live Activityがオフになってるみたい。設定 > マル でオンにしてな"
            return
        }
        busy = true
        let now = Date()
        let end = now.addingTimeInterval(8 * 60 * 60)
        let m = MaruMood.current(at: now)
        let state = MaruAttributes.ContentState(imageName: m.imageName, message: m.message, endsAt: end)
        do {
            _ = try Activity.request(
                attributes: MaruAttributes(startedAt: now),
                content: ActivityContent(state: state, staleDate: end),
                pushType: nil
            )
            isAwake = true
            endsAt = end
        } catch {
            lastError = "起こせへんかった: \(error.localizedDescription)"
            refreshState()
        }
        busy = false
    }

    private func sleep() {
        busy = true
        lastError = nil
        Task {
            for activity in Activity<MaruAttributes>.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
            await MainActor.run {
                isAwake = false
                endsAt = nil
                busy = false
            }
        }
    }
}
