import SwiftUI

@main
struct MindSyncApp: App {
    // Creiamo qui l'oggetto che contiene i dati dell'utente
    // UserData.swift gestirà il salvataggio automatico (AppStorage)
    @StateObject private var userData = UserData()
    
    var body: some Scene {
        WindowGroup {
            // Qui avviene la magia:
            // Se l'intro è già finita -> Vai alla Home
            // Altrimenti -> Vai all'Onboarding
            if userData.isOnboardingComplete {
                HomeView()
                    .environmentObject(userData)
            } else {
                OnboardingView()
                    .environmentObject(userData)
            }
        }
    }
}

