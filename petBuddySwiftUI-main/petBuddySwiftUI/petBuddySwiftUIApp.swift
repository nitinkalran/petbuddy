//
//  petBuddySwiftUIApp.swift
//  petBuddySwiftUI
//
//  Created by NITIN KALIRAMAN on 18/03/25.
//

import SwiftUI


@main
struct petBuddySwiftUIApp: App {
    @StateObject var reminderManager = ReminderManager()
    var body: some Scene {
        WindowGroup {

            LoginView()
                .environmentObject(reminderManager)
//            VetSetView()
        }
    }
}

