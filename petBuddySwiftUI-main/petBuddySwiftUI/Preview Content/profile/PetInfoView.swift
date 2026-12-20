import SwiftUI
import Supabase

struct PetInfoView: View {
    @State private var pet: Pet?
    @State private var isLoading = true
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            VStack {
                if isLoading {
                    ProgressView("Loading pet info...")
                } else if let pet = pet {
                    VStack(spacing: 16) {
                        if let imageUrlString = pet.image,
                           let imageUrl = URL(string: imageUrlString) {
                            AsyncImage(url: imageUrl) { phase in
                                switch phase {
                                case .empty:
                                    ProgressView()
                                case .success(let image):
                                    image
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 100, height: 100)
                                        .clipShape(Circle())
                                        .shadow(radius: 5)
                                case .failure:
                                    Image(systemName: "photo")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 100, height: 100)
                                        .clipShape(Circle())
                                        .shadow(radius: 5)
                                @unknown default:
                                    EmptyView()
                                }
                            }
                        } else {
                            Image(systemName: "photo")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 100, height: 100)
                                .clipShape(Circle())
                                .shadow(radius: 5)
                        }
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                            InfoTile(title: "Breed", subtitle: pet.breed, iconName: "pawprint.circle")
                            InfoTile(title: "Age", subtitle: "\(pet.age)", iconName: "calendar")
                            InfoTile(title: "Gender", subtitle: pet.gender, iconName: "person")
                            InfoTile(title: "Size", subtitle: pet.size, iconName: "scalemass")
                            InfoTile(title: "Hobby", subtitle: pet.hobby, iconName: "sportscourt")
                        }
                        .padding(.horizontal, 16)
                        
                        Spacer()
                    }
                    .padding(.top, 20)
                    .background(Color(.systemGray6).edgesIgnoringSafeArea(.all))
                } else if showError {
                    VStack {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .padding()
                        Button("Retry") {
                            loadPetFromSupabase()
                        }
                    }
                }

            }
            .onAppear {
                loadPetFromSupabase()
            }
        }
    }
    private func loadPetFromSupabase() {
        Task {
            do {
                let session = try await supabase.auth.session
                print("✅ Got session: \(session)")
                
                let userId = session.user.id.uuidString
                print("✅ User ID: \(userId)")
                
                print("🟡 Fetching pet for user id: \(userId)")
                let fetchedPet: Pet = try await supabase
                    .from("pets")
                    .select()
                    .eq("user_id", value: userId)
                    .single()
                    .execute()
                    .value
                
                print("✅ Pet fetched: \(fetchedPet)")
                self.pet = fetchedPet
                self.isLoading = false

            } catch {
                print("❌ Error loading pet data: \(error)")
                self.errorMessage = "Could not load pet info. \(error.localizedDescription)"
                self.showError = true
                self.isLoading = false
            }
        }
    }


    
    
    // MARK: - InfoTile Component
    struct InfoTile: View {
        let title: String
        let subtitle: String
        let iconName: String
        
        var body: some View {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: iconName)
                        .foregroundColor(.black)
                        .imageScale(.large)
                    Text(title)
                        .font(.headline)
                }
                
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            .padding()
            .frame(maxWidth: .infinity, minHeight: 100)
            .background(Color.white)
            .cornerRadius(12)
            .shadow(radius: 4)
        }
    }
}
