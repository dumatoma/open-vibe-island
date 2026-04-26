import SwiftUI
import UserNotifications

struct ContentView: View {
    @EnvironmentObject var sessionManager: WatchSessionManager

    var body: some View {
        NavigationStack {
            Group {
                if sessionManager.pendingEvents.isEmpty {
                    emptyState
                } else {
                    eventList
                }
            }
            .navigationTitle("Open Island")
        }
    }

    private var emptyState: some View {
        ScrollView {
            VStack(spacing: 12) {
                Image(systemName: "applewatch.radiowaves.left.and.right")
                    .font(.system(size: 40))
                    .foregroundStyle(.blue)
                    .symbolEffect(.pulse, isActive: !sessionManager.isPhoneReachable)

                Text("一切就绪")
                    .font(.headline)

                Text(sessionManager.isPhoneReachable ? "iPhone 已连接" : "iPhone 未连接")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if sessionManager.notificationAuthStatus != .authorized {
                    notificationBanner
                }
            }
            .padding(.vertical, 8)
        }
    }

    private var notificationBanner: some View {
        VStack(spacing: 6) {
            Label("通知未开启", systemImage: "bell.slash")
                .font(.caption2)
                .foregroundStyle(.orange)

            if sessionManager.notificationAuthStatus == .denied {
                Text("请在手表设置中手动开启通知")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            } else {
                Button("开启通知") {
                    sessionManager.requestNotificationAuth()
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
                .font(.caption2)
            }
        }
        .padding(8)
        .background(.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
    }

    private var eventList: some View {
        List(sessionManager.pendingEvents.sorted(by: { $0.receivedAt > $1.receivedAt })) { event in
            EventCardView(event: event)
        }
        .safeAreaInset(edge: .bottom) {
            if let error = sessionManager.lastError {
                Text(error)
                    .font(.caption2)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.red.opacity(0.85), in: RoundedRectangle(cornerRadius: 6))
                    .padding(.bottom, 4)
            }
        }
    }
}
