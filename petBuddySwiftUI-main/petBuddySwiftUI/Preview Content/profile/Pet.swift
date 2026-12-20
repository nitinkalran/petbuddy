import SwiftUI

//struct Pet: Identifiable {
//    let id = UUID()
//    let name: String
//    let breed: String
//    let age: String
//    let gender: String
//    let size: String
//    let hobby: String
//    let image: UIImage?
//}
//extension Pet {
//        static var mockPet: Pet {
//            Pet(name: "Buddy", breed: "Golden Retriever", age: "3", gender: "Male", size: "Large", hobby: "Fetching", image: nil)
//        }
//    }
    
    
    
    
    struct Reminder: Identifiable {
        let id = UUID()
        let reminderName: String
        let upcomingEvents: String
        let reminderDescription: String
    }
    
    // ObservableObject to manage reminders
    class ReminderManager: ObservableObject {
        @Published var reminders: [Reminder] = [
            Reminder(reminderName: "Morning Walk", upcomingEvents: "Tomorrow at 7:00 AM", reminderDescription: "Take the dog for a walk in the park."),
            Reminder(reminderName: "Vet Appointment", upcomingEvents: "March 30 at 10:00 AM", reminderDescription: "Annual check-up for vaccinations.")
        ]
        
        func addReminder(name: String, event: String, description: String) {
            let newReminder = Reminder(reminderName: name, upcomingEvents: event, reminderDescription: description)
            reminders.append(newReminder)
        }
        
        func deleteReminder(at offsets: IndexSet) {
            reminders.remove(atOffsets: offsets)
        }
    }

