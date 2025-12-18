import SwiftUI

// MARK: - 1. SISTEMA DI FRASI
struct QuoteProvider {
    static func getQuote(for emoji: String) -> String {
        let quotes: [String: [String]] = [
            "🥰": ["Love is in the air.", "Cherish this moment."],
            "😂": ["Laughter is the best medicine.", "Keep smiling!"],
            "🔥": ["You are on fire!", "Unstoppable energy."],
            "🥺": ["Soft hearts feel most.", "It's okay to be vulnerable."],
            "😎": ["Too cool for school.", "Vibes are immaculate."],
            "😴": ["Rest is productive.", "Dream big."],
            "🥳": ["Let's celebrate!", "Life is a party."],
            "😭": ["It's okay not to be okay.", "Tears cleanse the soul."],
            "🧘‍♂️": ["Inner peace.", "Breathe in, breathe out."],
            "🌈": ["Hope is powerful.", "Color your world."]
        ]
        let fallback = ["A moment frozen in time.", "Remember this feeling."]
        return quotes[emoji]?.randomElement() ?? fallback.randomElement()!
    }
}

// MARK: - 2. HOME VIEW
struct HomeView: View {
    @EnvironmentObject var userData: UserData
    @StateObject private var galleryVM = GalleryViewModel()
    
    // Navigazione
    @State private var showCamera = false
    @State private var showGallery = false
    @State private var capturedImageToPass: UIImage? = nil
    
    // Stati
    @State private var randomMemory: GalleryItem? = nil
    @State private var randomQuote: String = ""
    @State private var welcomeMessage: String = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [Color(hex: "0f0c29"), Color(hex: "302b63"), Color(hex: "24243e")], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                
                VStack {
                    // HEADER
                    HStack {
                        VStack(alignment: .leading) {
                            Text(welcomeMessage).font(.title3.weight(.medium)).foregroundColor(.white.opacity(0.7))
                            Text(userData.username.isEmpty ? "Friend" : userData.username).font(.largeTitle.bold()).foregroundColor(.white)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 10)
                    
                    Spacer()
                    
                    // CONTENUTO CENTRALE
                    if let memory = randomMemory {
                        // C'è un ricordo
                        VStack(spacing: 25) {
                            Text("MEMORY LANE").font(.caption).bold().tracking(3).foregroundColor(.white.opacity(0.5))
                            Button { showGallery = true } label: {
                                ZStack(alignment: .bottomTrailing) {
                                    if let img = memory.uiImage {
                                        Image(uiImage: img).resizable().aspectRatio(contentMode: .fill)
                                            .frame(width: 300, height: 380).clipShape(RoundedRectangle(cornerRadius: 30))
                                    } else { Rectangle().fill(Color.gray.opacity(0.3)).frame(width: 300, height: 380) }
                                    Text(memory.moodEmoji).font(.system(size: 50)).shadow(radius: 5).padding(15)
                                }
                                .overlay(RoundedRectangle(cornerRadius: 30).stroke(Color.white.opacity(0.2), lineWidth: 1))
                                .shadow(color: .black.opacity(0.4), radius: 20, y: 10)
                            }
                            Text(randomQuote).font(.title3.italic()).foregroundColor(.white.opacity(0.9)).multilineTextAlignment(.center).padding(.horizontal, 40).frame(height: 60)
                        }.transition(.scale.combined(with: .opacity))
                    } else {
                        // NESSUN RICORDO: RIPRISTINATO IL BOTTONE CAMERA ORIGINALE
                        VStack(spacing: 30) {
                            Button {
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                showCamera = true
                            } label: {
                                ZStack {
                                    Circle().fill(LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                                        .frame(width: 140, height: 140)
                                        .shadow(color: Color.blue.opacity(0.5), radius: 20, x: 0, y: 10)
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 50))
                                        .foregroundColor(.white)
                                }
                                .overlay(Circle().stroke(Color.white.opacity(0.2), lineWidth: 1).scaleEffect(1.1))
                            }
                            Text("Capture your first memory").font(.headline).foregroundColor(.white.opacity(0.8))
                        }
                    }
                    
                    Spacer()
                    
                    // FOOTER
                    if randomMemory != nil {
                        HStack(spacing: 20) {
                            Button { showCamera = true } label: { Label("Capture", systemImage: "camera.fill").font(.headline).foregroundColor(.black).padding().frame(maxWidth: .infinity).background(Color.white).cornerRadius(25) }
                            Button { showGallery = true } label: { Label("Gallery", systemImage: "photo.on.rectangle").font(.headline).foregroundColor(.white).padding().frame(maxWidth: .infinity).background(Color.white.opacity(0.15)).cornerRadius(25) }
                        }.padding(.horizontal, 30).padding(.bottom, 40)
                    } else {
                        Button { showGallery = true } label: { Label("Open Gallery", systemImage: "photo.on.rectangle.angled").font(.headline).foregroundColor(.white).padding(.vertical, 16).frame(maxWidth: .infinity).background(Color.white.opacity(0.1)).cornerRadius(20).padding(.horizontal, 30) }.padding(.bottom, 50)
                    }
                }
            }
            .onAppear {
                refreshMemory()
                if welcomeMessage.isEmpty {
                    if userData.isFirstLaunch { welcomeMessage = "Welcome,"; userData.isFirstLaunch = false }
                    else { welcomeMessage = "Welcome back," }
                }
            }
            .fullScreenCover(isPresented: $showCamera) {
                CameraScreen { image in capturedImageToPass = image; DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { showGallery = true } }.ignoresSafeArea()
            }
            .fullScreenCover(isPresented: $showGallery) {
                NavigationStack {
                    ResponsiveGalleryView(vm: galleryVM, showGallery: $showGallery, newCapturedImage: $capturedImageToPass)
                }
                .onDisappear { refreshMemory(); capturedImageToPass = nil }
            }
        }
    }
    
    func refreshMemory() {
        if galleryVM.items.count >= 1 {
            randomMemory = galleryVM.items.randomElement()
            if let item = randomMemory { randomQuote = QuoteProvider.getQuote(for: item.moodEmoji) }
        } else { randomMemory = nil }
    }
}

