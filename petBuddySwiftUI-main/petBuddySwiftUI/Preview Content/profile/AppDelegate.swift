//
//  AppDelegate.swift
//  petBuddySwiftUI
//
//  Created by Sethi on 08/04/25.
//

import Foundation
import UIKit
import Supabase

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        return true
    }

    func application(_ application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let tokenString = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
        print("Device Token: \(tokenString)")

        Task {
            do {
                try await saveDeviceTokenToSupabase(tokenString)
            } catch {
                print("Failed to save device token: \(error.localizedDescription)")
            }
        }
    }

    func application(_ application: UIApplication,
                     didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Failed to register for notifications: \(error.localizedDescription)")
    }

    func saveDeviceTokenToSupabase(_ token: String) async throws {
        guard let session = try? await supabase.auth.session else {
            throw NSError(domain: "Auth", code: 0, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }

        let userID = session.user.id

        let payload = [
            "user_id": userID.uuidString,
            "token": token
        ]

        _ = try await supabase
            .from("device_tokens")
            .upsert(payload)
            .execute()
    }
}

