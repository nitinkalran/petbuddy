//
//  addFriendView.swift
//  petBuddySwiftUI
//
//  Created by NITIN KALIRAMAN on 24/03/25.
//

import SwiftUI
import Foundation

struct AddFriendView: View {
    @State private var selectedSegment = 0
    @State private var searchText = ""
    
    @State private var friendsList = [
        Friend(name: "Ruby", location: "Lives near you"),
        Friend(name: "Martin", location: "Lives in your hometown"),
        Friend(name: "John", location: "Lives in Downtown"),
        Friend(name: "Sophia", location: "Lives nearby"),
        Friend(name: "Emma", location: "Lives in Uptown")
    ]
    
    @State private var friendRequests = [
        FriendRequest(friend: Friend(name: "Alice", location: "Sent you a request", isRequestReceived: true)),
        FriendRequest(friend: Friend(name: "Bob", location: "Sent you a request", isRequestReceived: true)),
        FriendRequest(friend: Friend(name: "Charlie", location: "Sent you a request", isRequestReceived: true)),
        FriendRequest(friend: Friend(name: "Diana", location: "Sent you a request", isRequestReceived: true)),
        FriendRequest(friend: Friend(name: "Ethan", location: "Sent you a request", isRequestReceived: true))
    ]
    
    @Binding var privateChats: [CommunityCellModel]
    
    var body: some View {
        NavigationView {
            VStack {
                // Search Bar
                TextField("Search friends", text: $searchText)
                    .padding(10)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                    .padding(.horizontal)
                
                // Segmented Control
                Picker("Options", selection: $selectedSegment) {
                    Text("Add new Friend").tag(0)
                    Text("Friend Request").tag(1)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                
                // List of friends or friend requests
                List {
                    if selectedSegment == 0 {
                        ForEach(friendsList) { friend in
                            FriendRow(friend: friend, actionText: friend.isRequestSent ? "Request Sent" : "Add") {
                                sendFriendRequest(to: friend)
                            }
                            .disabled(friend.isRequestSent)
                        }
                    } else {
                        ForEach(friendRequests) { request in
                            FriendRequestRow(friend: request.friend,
                            acceptAction: {
                                acceptFriendRequest(request)
                            }, rejectAction: {
                                rejectFriendRequest(request)
                            })
                        }
                    }
                }
            }
            .navigationTitle("Add Friend")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func sendFriendRequest(to friend: Friend) {
        guard let index = friendsList.firstIndex(where: { $0.id == friend.id }) else { return }
        friendsList[index].isRequestSent = true
        print("Friend request sent to: \(friend.name)")
    }

    private func acceptFriendRequest(_ request: FriendRequest) {
        // Create a new private chat first
        let newPrivateChat = CommunityCellModel(
            communityName: request.friend.name,
            communityImage: UIImage(systemName: "person.circle"),
            description: "Private chat with \(request.friend.name)",
            members: [request.friend.name],
            chatMessages: []
        )
        
        // Update the UI
        DispatchQueue.main.async {
            // Add the new chat
            privateChats.append(newPrivateChat)
            
            // Remove only the specific request
            if let index = friendRequests.firstIndex(where: { $0.id == request.id }) {
                friendRequests.remove(at: index)
            }
        }
    }

    private func rejectFriendRequest(_ request: FriendRequest) {
        // Remove only the specific request
        DispatchQueue.main.async {
            if let index = friendRequests.firstIndex(where: { $0.id == request.id }) {
                friendRequests.remove(at: index)
            }
        }
    }
}

struct FriendRow: View {
    var friend: Friend
    var actionText: String
    var action: () -> Void
    
    var body: some View {
        HStack {
            Image(systemName: "person.circle")
                .resizable()
                .frame(width: 40, height: 40)
            
            VStack(alignment: .leading) {
                Text(friend.name).font(.headline)
                Text(friend.location).font(.subheadline).foregroundColor(.gray)
            }
            Spacer()
            Button(action: action) {
                Text(actionText)
                    .font(.system(size: 13))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(actionText == "Request Sent" ? Color.gray : Color.blue)
                    .cornerRadius(4)
            }
            .disabled(actionText == "Request Sent")
        }
        .contentShape(Rectangle())
    }
}

struct FriendRequestRow: View {
    var friend: Friend
    var acceptAction: () -> Void
    var rejectAction: () -> Void
    
    var body: some View {
        HStack {
            Image(systemName: "person.circle")
                .resizable()
                .frame(width: 40, height: 40)
            
            VStack(alignment: .leading) {
                Text(friend.name).font(.headline)
                Text("Sent you a request").font(.subheadline).foregroundColor(.gray)
            }
            Spacer()
            
            HStack(spacing: 6) {
                Button(action: acceptAction) {
                    Text("Accept")
                        .font(.system(size: 13))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.blue)
                        .cornerRadius(4)
                }
                
                Button(action: rejectAction) {
                    Text("Reject")
                        .font(.system(size: 13))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.red)
                        .cornerRadius(4)
                }
            }
        }
        .contentShape(Rectangle())
    }
}


