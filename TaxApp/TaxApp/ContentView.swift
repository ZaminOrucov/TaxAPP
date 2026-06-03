import SwiftUI
import MapKit
enum AppScreen {
    case auth
    case main
}

enum TabSelection {
    case home, trips, profile
}

enum TaxiPackage: String, CaseIterable, Identifiable {
    case basic = "Basic"
    case standard = "Standard"
    case comfort = "Comfort"
    
    var id: String { self.rawValue }
    
    var pricePerKm: Double {
        switch self {
        case .basic: return 0.3
        case .standard: return 0.4
        case .comfort: return 0.5
        }
    }
    
    var icon: String {
        switch self {
        case .basic: return "car"
        case .standard: return "car.side"
        case .comfort: return "car.side.arrowtriangle.up.fill"
        }
    }
}

struct Trip: Identifiable {
    let id = UUID()
    let date: String
    let from: String
    let to: String
    let price: Double
}

// MARK: - Main ContentView Controller
struct ContentView: View {
    @State private var currentScreen: AppScreen = .auth
    @State private var balance: Double = 25.50
    
    // Keçmiş yolculuqlar mətni üçün simulyasiya datası
    @State private var tripHistory: [Trip] = [
        Trip(date: "28 May 2026", from: "Gənclik Mall", to: "Nizami Küçəsi", price: 4.20),
        Trip(date: "01 İyun 2026", from: "28 Mall", to: "Bakı Ağ Şəhər", price: 5.50)
    ]
    
    var body: some View {
        Group {
            if currentScreen == .auth {
                AuthView(isLoggedIn: Binding(
                    get: { currentScreen == .main },
                    set: { newValue in currentScreen = newValue ? .main : .auth }
                ))
            } else {
                MainTabView(balance: $balance, tripHistory: $tripHistory)
            }
        }
    }
}

// MARK: - 1. Auth View (Giriş / Qeydiyyat Ekranı)
struct AuthView: View {
    @Binding var isLoggedIn: Bool
    
    var body: some View {
        VStack(spacing: 25) {
            Spacer()
            
            // Logo / Başlıq
            VStack(spacing: 10) {
                Image(systemName: "car.circle.fill")
                    .resizable()
                    .frame(width: 100, height: 100)
                    .foregroundColor(.yellow)
                
                Text("NeoTaxi")
                    .font(.largeTitle)
                    .bold()
                    .tracking(2)
            }
            
            Spacer()
            
            // Giriş Seçimləri Buttonları
            VStack(spacing: 15) {
                AuthButton(title: "Telefon nömrəsi ilə daxil ol", icon: "phone.fill", color: .blue) {
                    isLoggedIn = true
                }
                
                AuthButton(title: "Google ilə davam et", icon: "g.circle.fill", color: .red) {
                    isLoggedIn = true
                }
                
                AuthButton(title: "Gmail ilə davam et", icon: "envelope.fill", color: .gray) {
                    isLoggedIn = true
                }
            }
            .padding(.horizontal, 30)
            
            Spacer()
        }
        .background(Color(.systemBackground))
    }
}

struct AuthButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                Text(title)
                    .font(.headline)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(color)
            .cornerRadius(12)
            .shadow(radius: 3)
        }
    }
}

// MARK: - 2. Main Tab View (Əsas Naviqasiya Paneli)
struct MainTabView: View {
    @Binding var balance: Double
    @Binding var tripHistory: [Trip]
    @State private var selectedTab: TabSelection = .home
    @State private var showMapSheet = false
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Ana Səhifə
            HomeTabView(balance: $balance, showMapSheet: $showMapSheet)
                .tabItem {
                    VStack {
                        Image(systemName: "house.fill")
                        Text("Ana Səhifə")
                    }
                }
                .tag(TabSelection.home)
            
            // Yolculuqlar Səhifəsi
            TripsTabView(tripHistory: $tripHistory)
                .tabItem {
                    VStack {
                        Image(systemName: "clock.fill")
                        Text("Yolculuqlar")
                    }
                }
                .tag(TabSelection.trips)
            
            // Hesab Səhifəsi
            ProfileTabView(balance: $balance)
                .tabItem {
                    VStack {
                        Image(systemName: "person.fill")
                        Text("Hesab")
                    }
                }
                .tag(TabSelection.profile)
        }
        .accentColor(.yellow) // Aktiv tabın rəngi
        .sheet(isPresented: $showMapSheet) {
            MapOrderView()
        }
    }
}
// MARK: - 3. Home Tab View (Dolu Ana Səhifə)
struct HomeTabView: View {
    @Binding var balance: Double
    @Binding var showMapSheet: Bool
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 25) {
                    
                    // Balans Kartı
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Cari Balansınız")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text(String(format: "%.2f AZN", balance))
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(16)
                    
                    // Sifariş Buttonu
                    Button(action: { showMapSheet = true }) {
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .font(.title2)
                            Text("Hara gedəcəyini seç...")
                                .font(.headline)
                            Spacer()
                            Image(systemName: "arrow.right.circle.fill")
                                .font(.title)
                        }
                        .foregroundColor(.black)
                        .padding()
                        .background(Color.yellow)
                        .cornerRadius(14)
                        .shadow(color: .yellow.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    
                    // Kampaniyalar və ya Reklam banneri (Dolu görünməsi üçün)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Xüsusi Təkliflər")
                            .font(.title2)
                            .bold()
                        
                        RoundedRectangle(cornerRadius: 12)
                            .fill(LinearGradient(colors: [.purple, .blue], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(height: 120)
                            .overlay(
                                Text("Comfort ilə 3 gediş edin,\n10% keşbek qazanın!")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.center)
                            )
                    }
                }
                .padding()
            }
            .navigationTitle("Xoş gəldiniz 👋")
        }
    }
}

// MARK: - 4. Map & Order Processing View (Xəritə və Paket Seçimi)
struct MapOrderView: View {
    @Environment(\.dismiss) var dismiss
    
    @State private var currentAddress: String = "Mənim indiki konumum (Cari Yer)"
    @State private var destinationAddress: String = ""
    @State private var isLocationSelected: Bool = false
    @State private var selectedPackage: TaxiPackage = .basic
    
    let simulatedDistance: Double = 12.5
    
    @State private var cameraPosition = MapCameraPosition.region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 40.4093, longitude: 49.8671),
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        )
    )
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                
                VStack(spacing: 10) {
                    HStack {
                        Image(systemName: "circle.fill").foregroundColor(.green).font(.caption)
                        TextField("Cari yeriniz", text: $currentAddress)
                            .textFieldStyle(.roundedBorder)
                            .disabled(true) // Simulyasiya üçün kilidli
                    }
                    
                    HStack {
                        Image(systemName: "square.fill").foregroundColor(.red).font(.caption)
                        TextField("Haraya gedirsiniz?", text: $destinationAddress)
                            .textFieldStyle(.roundedBorder)
                            .submitLabel(.done)
                            .onSubmit {
                                if !destinationAddress.isEmpty {
                                    withAnimation { isLocationSelected = true }
                                }
                            }
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                
                // Xəritə Modulu
                ZStack(alignment: .bottom) {
                    Map(position: $cameraPosition) {
                        // Əgər ünvan daxil edilibsə xəritədə nöqtələri göstəririk
                        if isLocationSelected {
                            Marker("Cari Yer", coordinate: CLLocationCoordinate2D(latitude: 40.4000, longitude: 49.8600))
                            Marker(destinationAddress, coordinate: CLLocationCoordinate2D(latitude: 40.4300, longitude: 49.8900))
                        }
                    }
                    if isLocationSelected {
                        Text("🗺️ Yol xəritəsi hesablandı (\(String(format: "%.1f", simulatedDistance)) km)")
                            .font(.caption)
                            .bold()
                            .padding(8)
                            .background(.ultraThinMaterial)
                            .cornerRadius(8)
                            .padding(.bottom, 10)
                    }
                }
                if isLocationSelected {
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Taksi Paketini Seçin")
                            .font(.headline)
                            .padding(.horizontal)
                            .padding(.top, 10)
                        
                        HStack(spacing: 12) {
                            ForEach(TaxiPackage.allCases) { package in
                                let calculatedPrice = simulatedDistance * package.pricePerKm
                                
                                VStack(spacing: 8) {
                                    Image(systemName: package.icon)
                                        .font(.title2)
                                    Text(package.rawValue)
                                        .font(.subheadline)
                                        .bold()
                                    Text(String(format: "%.2f AZN", calculatedPrice))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(selectedPackage == package ? Color.yellow.opacity(0.3) : Color(.secondarySystemBackground))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(selectedPackage == package ? Color.yellow : Color.clear, lineWidth: 2)
                                )
                                .onTapGesture {
                                    selectedPackage = package
                                }
                            }
                        }
                        .padding(.horizontal)
                        
                        Button(action: {
                            dismiss()
                        }) {
                            Text("Sifarişi Təsdiqlə (\(String(format: "%.2f", simulatedDistance * selectedPackage.pricePerKm)) AZN)")
                                .font(.headline)
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.yellow)
                                .cornerRadius(12)
                        }
                        .padding([.horizontal, .bottom])
                    }
                    .background(Color(.systemBackground))
                    .transition(.move(edge: .bottom))
                }
            }
            .navigationTitle("Yol Marşrutu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("İmtina et") { dismiss() }
                }
            }
        }
    }
}
struct TripsTabView: View {
    @Binding var tripHistory: [Trip]
    
    var body: some View {
        NavigationStack {
            List(tripHistory) { trip in
                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(trip.date)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        HStack {
                            Image(systemName: "arrow.right.circle.fill").foregroundColor(.green).font(.caption)
                            Text(trip.from).font(.body)
                        }
                        HStack {
                            Image(systemName: "arrow.down.right.circle.fill").foregroundColor(.red).font(.caption)
                            Text(trip.to).font(.body).foregroundColor(.secondary)
                        }
                    }
                    Spacer()
                    Text(String(format: "%.2f AZN", trip.price))
                        .font(.headline)
                        .bold()
                }
                .padding(.vertical, 4)
            }
            .navigationTitle("Yolculuqlarım")
        }
    }
}
struct ProfileTabView: View {
    @Binding var balance: Double
    
    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("İstifadəçi Məlumatları")) {
                    HStack {
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .frame(width: 50, height: 50)
                            .foregroundColor(.gray)
                        VStack(alignment: .leading) {
                            Text("Müştəri")
                                .font(.headline)
                            Text("user@gmail.com")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Section(header: Text("Ödəniş Məlumatı")) {
                    HStack {
                        Text("Cari Balans")
                        Spacer()
                        Text(String(format: "%.2f AZN", balance))
                            .bold()
                    }
                }
                
                Section {
                    Button(action: {}) {
                        Text("Çıxış et")
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Profil")
        }
    }
}
#Preview {
    ContentView()
}
