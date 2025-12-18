import SwiftUI
import Combine

class UserData: ObservableObject {
    // Dati salvati permanentemente
    @AppStorage("username") var username: String = ""
    @AppStorage("isOnboardingComplete") var isOnboardingComplete: Bool = false
    
    // Controlla se è la prima volta assoluta (Default: true)
    @AppStorage("isFirstLaunch") var isFirstLaunch: Bool = true
    
    // Palette statica
    static let palette: [Color] = [.blue, .purple]
    @Published var currentPalette: [Color] = [.blue, .purple]
}

