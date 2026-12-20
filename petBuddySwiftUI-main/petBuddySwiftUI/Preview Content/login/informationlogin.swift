import SwiftUI
import Supabase

// MARK: - Pet Model
struct Pet: Identifiable, Decodable {
    var id: UUID
    
    let breed: String
    let age: Int
    let gender: String
    let size: String
    let hobby: String
    let image: String?
}
let breeds = ["German Shepherd", "Labrador", "Husky", "Rotweiler", "Pit Bull"]
let genders = ["Male", "Female"]
let sizes = ["Small", "Medium", "Large"]
let ages = Array(1...20).map { "\($0)" } // Or use months if needed


struct InformationLoginView: View {
    @State private var breed: String = ""
    @State private var ageText: String = ""
    @State private var gender: String = ""
    @State private var size: String = ""
    @State private var hobby: String = ""
    
    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false
    @State private var navigateToContentView = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Profile Image
                ZStack {
                    if let image = selectedImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                    } else {
                        Image(systemName: "plus.circle.fill")
                            .resizable()
                            .frame(width: 100, height: 100)
                            .foregroundColor(.gray)
                    }
                }
                .onTapGesture { showImagePicker = true }
                
                Text("Add Photo")
                    .foregroundColor(.blue)
                    .onTapGesture { showImagePicker = true }
                
                // Input Fields
                PickerTextField(title: "Dog's Breed", selection: $breed, options: breeds)
                PickerTextField(title: "Age", selection: $ageText, options: ages)
                PickerTextField(title: "Gender", selection: $gender, options: genders)
                PickerTextField(title: "Size", selection: $size, options: sizes)
                DogInfoTextField(placeholder: "Hobby", text: $hobby)

                
                // Done Button
                Button("Done") {
                    savePetData()
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .cornerRadius(8)
                .disabled(isLoading)
                
                if isLoading {
                    ProgressView()
                        .padding(.top, 10)
                }
                
                if showError {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.system(size: 14))
                        .padding(.top, 5)
                }
                
                Spacer()
            }
            .padding()
            .sheet(isPresented: $showImagePicker) {
                ImagePickerView(selectedImage: $selectedImage)
            }
            .fullScreenCover(isPresented: $navigateToContentView) {
                MainView()
                    .navigationBarBackButtonHidden(true)
            }
        }
    }
    
    private func savePetData() {
        guard !breed.isEmpty else {
            showError = true
            errorMessage = "Please enter dog's breed"
            return
        }
        
        guard let age = Int(ageText) else {
            showError = true
            errorMessage = "Age must be a valid number"
            return
        }
        
        guard !gender.isEmpty else {
            showError = true
            errorMessage = "Please enter dog's gender"
            return
        }
        
        guard !size.isEmpty else {
            showError = true
            errorMessage = "Please enter dog's size"
            return
        }
        
        guard !hobby.isEmpty else {
            showError = true
            errorMessage = "Please enter dog's hobby"
            return
        }
        
        isLoading = true
        showError = false
        
        Task {
            do {
                let session = try await supabase.auth.session
                let userId = session.user.id.uuidString
                _ = session.user.email ?? ""
                
                // Upload image if available
                var imageUrl: String? = nil
                if let image = selectedImage,
                   let imageData = image.jpegData(compressionQuality: 0.5) {
                    let fileName = "pet_\(Date().timeIntervalSince1970).jpg"
                    let path = "pet-images/\(fileName)"
                    
                    try await supabase.storage
                        .from("pets")
                        .upload(path, data: imageData, options: FileOptions(contentType: "image/jpeg"))
                    
                    let signedUrl = try await supabase.storage
                        .from("pets")
                        .createSignedURL(path: path, expiresIn: 3600 * 24 * 365)
                    imageUrl = signedUrl.absoluteString
                }
                
                // Insert pet into Supabase
                try await supabase
                    .from("pets")
                    .insert([
                        "user_id": userId,
                        "breed": breed,
                        "age": String(age),  // Convert here ✅
                        "gender": gender,
                        "size": size,
                        "hobby": hobby,
                        "image": imageUrl ?? ""
                    ])
                    .execute()
                
                
                DispatchQueue.main.async {
                    isLoading = false
                    navigateToContentView = true
                }
                
            } catch {
                DispatchQueue.main.async {
                    isLoading = false
                    showError = true
                    if let authError = error as? AuthError {
                        errorMessage = "Error: \(authError.message)"
                    } else {
                        errorMessage = "Failed to save pet information. Please try again."
                    }
                    print("Debug error: \(error)")
                }
            }
        }
    }
    
    
    // MARK: - Custom TextField for Dog Info
    struct DogInfoTextField: View {
        let placeholder: String
        @Binding var text: String
        var keyboardType: UIKeyboardType = .default
        
        var body: some View {
            VStack(alignment: .leading, spacing: 5) {
                Text(placeholder)
                    .foregroundColor(.gray)
                    .font(.subheadline)
                
                TextField(placeholder, text: $text)
                    .keyboardType(keyboardType)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            .padding(.horizontal)
        }
    }
    struct PickerTextField: View {
        let title: String
        @Binding var selection: String
        let options: [String]
        
        var body: some View {
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .foregroundColor(.gray)
                    .font(.subheadline)
                
                Menu {
                    ForEach(options, id: \.self) { option in
                        Button(action: { selection = option }) {
                            Text(option)
                        }
                    }
                } label: {
                    HStack {
                        Text(selection.isEmpty ? "Select \(title)" : selection)
                            .foregroundColor(selection.isEmpty ? .gray : .primary)
                        Spacer()
                        Image(systemName: "chevron.down")
                            .foregroundColor(.gray)
                    }
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 5).stroke(Color.gray.opacity(0.5)))
                }
            }
            .padding(.horizontal)
        }
    }

    // MARK: - Image Picker
    struct ImagePickerView: UIViewControllerRepresentable {
        @Binding var selectedImage: UIImage?
        
        func makeCoordinator() -> Coordinator {
            Coordinator(self)
        }
        
        func makeUIViewController(context: Context) -> UIImagePickerController {
            let picker = UIImagePickerController()
            picker.delegate = context.coordinator
            picker.sourceType = .photoLibrary
            return picker
        }
        
        func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
        
        class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
            let parent: ImagePickerView
            
            init(_ parent: ImagePickerView) {
                self.parent = parent
            }
            
            func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
                if let uiImage = info[.originalImage] as? UIImage {
                    parent.selectedImage = uiImage
                }
                picker.dismiss(animated: true)
            }
            
            func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
                picker.dismiss(animated: true)
            }
        }
    }
    
    // MARK: - Preview
    struct InformationLoginView_Previews: PreviewProvider {
        static var previews: some View {
            InformationLoginView()
                .previewDevice("iPhone 14")
        }
    }
}
