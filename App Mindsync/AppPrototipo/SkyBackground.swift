//
//  SkyBackground.swift
//  App prototipo
//
//  Created by AFP FED 28 on 15/12/25.
//
import SwiftUI

struct SkyBackground: View {
    @State private var moveClouds = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.55, green: 0.75, blue: 0.95),
                    Color(red: 0.25, green: 0.45, blue: 0.75)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            // Usa l'immagine "clouds" se esiste, altrimenti un placeholder trasparente
            if UIImage(named: "clouds") != nil {
                Image("clouds")
                    .resizable()
                    .scaledToFill()
                    .opacity(0.35)
                    .offset(x: moveClouds ? -120 : 120)
            } else {
                // Fallback nuvole stilizzate se manca l'asset
                Image(systemName: "cloud.fill")
                    .font(.system(size: 150))
                    .foregroundColor(.white.opacity(0.3))
                    .offset(x: moveClouds ? -120 : 120, y: -100)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.linear(duration: 60).repeatForever(autoreverses: true)) {
                moveClouds.toggle()
            }
        }
    }
}
