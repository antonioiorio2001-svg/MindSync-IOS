import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var userData: UserData
    @State private var nameInput: String = ""
    @State private var appear = false
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "0f0c29"), Color(hex: "302b63"), Color(hex: "24243e")],
                startPoint: .top, endPoint: .bottom
            ).ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                Image(systemName: "sparkles")
                    .font(.system(size: 80))
                    .foregroundColor(.yellow.opacity(0.8))
                    .scaleEffect(appear ? 1.1 : 0.9)
                    .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: appear)
                
                VStack(spacing: 16) {
                    Text("Welcome").font(.system(size: 42, weight: .bold)).foregroundColor(.white)
                    Text("Let's start your journey.\nWhat should we call you?")
                        .font(.title3).multilineTextAlignment(.center).foregroundColor(.white.opacity(0.7))
                }
                
                TextField("Your Name", text: $nameInput)
                    .font(.title2.bold()).multilineTextAlignment(.center).padding()
                    .background(Color.white.opacity(0.1)).cornerRadius(16).foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(nameInput.isEmpty ? 0.3 : 1), lineWidth: 1).padding(.horizontal, 40))
                
                Spacer()
                
                Button(action: {
                    withAnimation {
                        userData.username = nameInput
                        userData.isOnboardingComplete = true
                    }
                }) {
                    Text("GET STARTED")
                        .font(.headline.bold()).foregroundColor(.black).frame(maxWidth: .infinity)
                        .padding(.vertical, 18).background(Color.white).cornerRadius(30)
                        .padding(.horizontal, 40).opacity(nameInput.isEmpty ? 0.5 : 1)
                }
                .disabled(nameInput.isEmpty).padding(.bottom, 50)
            }
        }
        .onAppear { appear = true }
    }
}

