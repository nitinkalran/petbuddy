import SwiftUI


//class ReminderManager: ObservableObject {
//    @Published var reminders: [Reminder] = [
//        Reminder(reminderName: "Morning Walk", upcomingEvents: "Tomorrow at 7:00 AM", reminderDescription: "Take the dog for a walk in the park."),
//        Reminder(reminderName: "Vet Appointment", upcomingEvents: "March 30 at 10:00 AM", reminderDescription: "Annual check-up for vaccinations.")
//    ]
    
//    func addReminder(name: String, event: String, description: String) {
//        let newReminder = Reminder(reminderName: name, upcomingEvents: event, reminderDescription: description)
//        reminders.append(newReminder)
//    }
//
//    func deleteReminder(at offsets: IndexSet) {
//        reminders.remove(atOffsets: offsets)
//    }
//}

//struct Reminder: Identifiable {
//    let id = UUID()
//    var reminderName: String
//    var upcomingEvents: String
//    var reminderDescription: String
//}

struct ReminderView: View {
    @EnvironmentObject var reminderManager: ReminderManager
    @State private var showAddReminder = false

    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("Active Reminders")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)
                ) {
                    ForEach(reminderManager.reminders) { reminder in
                        VStack(alignment: .leading) {
                            Text(reminder.reminderName)
                                .font(.headline)
                            Text(reminder.upcomingEvents)
                                .font(.subheadline)
                                .foregroundColor(.blue)
                            Text(reminder.reminderDescription)
                                .font(.footnote)
                                .foregroundColor(.gray)
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete(perform: reminderManager.deleteReminder)
                }
            }
            .navigationTitle("Reminders")
            .toolbar {
                Button(action: { showAddReminder.toggle() }) {
                    Image(systemName: "plus")
                }
            }
            .sheet(isPresented: $showAddReminder) {
                AddReminderView { name, event, description in
                    reminderManager.addReminder(name: name, event: event, description: description)
                }
            }
        }
    }
}

//struct AddReminderView: View {
//    @Environment(\.dismiss) var dismiss
//    @State private var name = ""
//    @State private var event = ""
//    @State private var description = ""
//    var onSave: (String, String, String) -> Void
//    
//    var body: some View {
//        NavigationStack {
//            Form {
//                Section(header: Text("Reminder Details")) {
//                    TextField("Reminder Name", text: $name)
//                    TextField("Upcoming Event", text: $event)
//                    TextField("Description", text: $description)
//                }
//            }
//            .navigationTitle("New Reminder")
//            .toolbar {
//                ToolbarItem(placement: .confirmationAction) {
//                    Button("Save") {
//                        onSave(name, event, description)
//                        dismiss()
//                    }
//                    .disabled(name.isEmpty || event.isEmpty || description.isEmpty)
//                }
//                ToolbarItem(placement: .cancellationAction) {
//                    Button("Cancel") {
//                        dismiss()
//                    }
//                }
//            }
//        }
//    }
//}

struct MainView1: View {
    @StateObject var reminderManager = ReminderManager()

    var body: some View {
        TabView {
            NavigationStack {
                ReminderView()
                    .environmentObject(reminderManager)
            }
            .tabItem {
                Image(systemName: "bell.fill")
                Text("Reminders")
            }
        }
    }
}

struct RemindersView_Previews: PreviewProvider {
    static var previews: some View {
        RemindersView()
    }
}
