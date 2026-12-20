import SwiftUI
import UserNotifications
struct NotificationPreference: Encodable {
    let user_id: UUID
    let type: String
    let enabled: Bool
}

struct NotificationPreferencesView: View {
    @State private var notificationPreferences: [(title: String, symbol: String, isOn: Bool, key: String)] = [
        ("App Notifications", "app.badge", true, "app"),
        ("Mail Notifications", "envelope.fill", true, "mail"),
        ("Reminder Notifications", "calendar.badge.clock", false, "reminder")
    ]
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(notificationPreferences.indices, id: \.self) { index in
                    HStack {
                        Image(systemName: notificationPreferences[index].symbol)
                            .foregroundColor(.black)
                        
                        Text(notificationPreferences[index].title)
                        
                        Spacer()
                        
                        Toggle("", isOn: Binding(
                            get: { notificationPreferences[index].isOn },
                            set: { newValue in
                                notificationPreferences[index].isOn = newValue
                                handleToggleChange(
                                    type: notificationPreferences[index].key,
                                    isOn: newValue
                                )
                            }
                        ))
                        .labelsHidden()
                    }
                    .padding(.vertical, 8)
                }
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Notification Preferences")
                        .font(.headline)
                        .foregroundColor(.primary)
                }
            }
        }
    }
    
    private func handleToggleChange(type: String, isOn: Bool) {
        if type == "app" && isOn {
            requestNotificationPermission()
        }
        
        Task {
            do {
                try await savePreferenceToBackend(type: type, isOn: isOn)
                print("Preference saved for \(type): \(isOn)")
            } catch {
                print("Failed to update backend: \(error.localizedDescription)")
            }
        }
    }
    
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if let error = error {
                print("Error requesting permission: \(error.localizedDescription)")
            } else {
                DispatchQueue.main.async {
                    if granted {
                        UIApplication.shared.registerForRemoteNotifications()
                        print("Push notification permission granted ✅")
                    } else {
                        print("Permission denied ❌")
                    }
                }
            }
        }
    }
    
    private func savePreferenceToBackend(type: String, isOn: Bool) async throws {
        guard let session = try? await supabase.auth.session else {
            throw NSError(domain: "Auth", code: 0, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }

        let userID = session.user.id

        let preference = NotificationPreference(user_id: userID, type: type, enabled: isOn)

        _ = try await supabase
            .from("notification_preferences")
            .upsert(preference)
            .execute()
    }

}
