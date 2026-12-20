//
//  communityData.swift
//  petBuddySwiftUI
//
//  Created by NITIN KALIRAMAN on 24/03/25.
//

import Foundation

//struct Friend: Identifiable, Equatable {
//    let id = UUID()  // Ensures each friend has a unique ID
//    var name: String
//    var location: String
//}


struct Friend: Identifiable, Equatable {
    let id = UUID()  // Ensures each friend has a unique ID
    var name: String
    var location: String
    var isRequestSent: Bool = false
    var isRequestReceived: Bool = false
}

struct FriendRequest: Identifiable {
    let id = UUID()
    let friend: Friend
    var status: RequestStatus = .pending
}

enum RequestStatus {
    case pending
    case accepted
    case rejected
}

