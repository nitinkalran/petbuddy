import SwiftUI
import MapKit
import CoreLocation

// MARK: - Make CLLocationCoordinate2D Equatable
extension CLLocationCoordinate2D: Equatable {
    public static func == (lhs: CLLocationCoordinate2D, rhs: CLLocationCoordinate2D) -> Bool {
        lhs.latitude == rhs.latitude && lhs.longitude == rhs.longitude
    }
}

// MARK: - Model
struct Clinic: Identifiable {
    let id = UUID()
    let name: String
    let coordinate: CLLocationCoordinate2D
    let address: String
    let phoneNumber: String
}

// MARK: - Location Manager
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 28.6139, longitude: 77.2090),
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        )
    )
    @Published var userLocation: CLLocationCoordinate2D?
    @Published var locationError: String?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined

    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
    }

    func requestLocation() {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .restricted, .denied:
            locationError = "Location access denied. Please enable in Settings."
            setFallbackLocation()
        case .authorizedAlways, .authorizedWhenInUse:
            manager.requestLocation()
        @unknown default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        authorizationStatus = status
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            manager.requestLocation()
        } else {
            locationError = "Location access denied. Using default location."
            setFallbackLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        userLocation = location.coordinate
        cameraPosition = .region(MKCoordinateRegion(
            center: location.coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        ))
        locationError = nil
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        locationError = error.localizedDescription
        setFallbackLocation()
    }

    private func setFallbackLocation() {
        let fallback = CLLocationCoordinate2D(latitude: 28.6139, longitude: 77.2090)
        userLocation = fallback
        cameraPosition = .region(MKCoordinateRegion(
            center: fallback,
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        ))
    }
}

// MARK: - CLAuthorizationStatus Description
extension CLAuthorizationStatus: CustomStringConvertible {
    public var description: String {
        switch self {
        case .notDetermined: return "Not Determined"
        case .restricted: return "Restricted"
        case .denied: return "Denied"
        case .authorizedAlways: return "Authorized Always"
        case .authorizedWhenInUse: return "Authorized When In Use"
        @unknown default: return "Unknown"
        }
    }
}

// MARK: - Clinic Fetcher
class ClinicFetcher: ObservableObject {
    @Published var clinics: [Clinic] = []
    @Published var isLoading = false
    @Published var error: String?

    private let mockClinics = [
        Clinic(
            name: "PetCare Veterinary Clinic",
            coordinate: CLLocationCoordinate2D(latitude: 28.6139, longitude: 77.2090),
            address: "123 Main St, Delhi",
            phoneNumber: "+911234567890"
        ),
        Clinic(
            name: "Animal Hospital",
            coordinate: CLLocationCoordinate2D(latitude: 28.6239, longitude: 77.2190),
            address: "456 Park Ave, Delhi",
            phoneNumber: "+919876543210"
        )
    ]

    func fetchNearbyClinics(at coordinate: CLLocationCoordinate2D) {
#if targetEnvironment(simulator)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.clinics = self.mockClinics
            self.isLoading = false
        }
        return
#endif

        isLoading = true
        error = nil

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = "vet clinic"
        request.region = MKCoordinateRegion(center: coordinate, latitudinalMeters: 5000, longitudinalMeters: 5000)

        let search = MKLocalSearch(request: request)
        search.start { [weak self] response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                if let error = error {
                    self?.error = error.localizedDescription
                    return
                }

                self?.clinics = response?.mapItems.map {
                    Clinic(
                        name: $0.name ?? "Unknown",
                        coordinate: $0.placemark.coordinate,
                        address: $0.placemark.title ?? "No address",
                        phoneNumber: $0.phoneNumber ?? "N/A"
                    )
                } ?? []
            }
        }
    }
}

// MARK: - VetSetView
struct VetSetView: View {
    @StateObject private var locationManager = LocationManager()
    @StateObject private var clinicFetcher = ClinicFetcher()
    @State private var searchText = ""
    
    var filteredClinics: [Clinic] {
        searchText.isEmpty ? clinicFetcher.clinics : clinicFetcher.clinics.filter {
            $0.name.lowercased().contains(searchText.lowercased()) ||
            $0.address.lowercased().contains(searchText.lowercased())
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                HStack {
                    Image(systemName: "magnifyingglass")
                    TextField("Search clinics", text: $searchText)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                }
                .padding(10)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding(.horizontal)
                
                Map(position: $locationManager.cameraPosition) {
                    ForEach(filteredClinics) { clinic in
                        Annotation(clinic.name, coordinate: clinic.coordinate) {
                            VStack(spacing: 2) {
                                Image(systemName: "cross.case.fill")
                                    .font(.title)
                                    .foregroundColor(.red)
                                Text(clinic.name)
                                    .font(.caption2)
                                    .padding(2)
                                    .background(Color.white.opacity(0.8))
                                    .cornerRadius(4)
                            }
                        }
                    }
                    
                    if let userLocation = locationManager.userLocation {
                        Annotation("Your Location", coordinate: userLocation) {
                            Image(systemName: "location.circle.fill")
                                .font(.title2)
                                .foregroundColor(.blue)
                        }
                    }
                }
                .frame(height: 300)
                .cornerRadius(12)
                .padding(.horizontal)
                
                if clinicFetcher.isLoading {
                    ProgressView("Finding nearby clinics...")
                        .padding()
                }
                
                List(filteredClinics) { clinic in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(clinic.name).font(.headline)
                            Text(clinic.address).font(.subheadline).foregroundColor(.gray)
                        }
                        
                        Spacer()
                        
                        if clinic.phoneNumber != "N/A" {
                            Button(action: {
                                let digits = clinic.phoneNumber.filter(\.isNumber)
                                if let url = URL(string: "tel://\(digits)") {
                                    UIApplication.shared.open(url)
                                }
                            }) {
                                Image(systemName: "phone.circle.fill")
                                    .font(.system(size: 30))
                                    .foregroundColor(.green)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
                .listStyle(.plain)
            }
            .navigationTitle("VetSet")
            .onAppear {
                locationManager.requestLocation()
                
#if targetEnvironment(simulator)
                // Manually fetch mock clinics using fallback Delhi location
                let fallbackLocation = CLLocationCoordinate2D(latitude: 28.6139, longitude: 77.2090)
                clinicFetcher.fetchNearbyClinics(at: fallbackLocation)
#endif
            }
            
        }
    }
    
    // MARK: - Preview
    struct VetSetView_Previews: PreviewProvider {
        static var previews: some View {
            VetSetView()
        }
    }
}
