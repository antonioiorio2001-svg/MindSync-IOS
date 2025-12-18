import SwiftUI
import UIKit




struct AnimatedMindsyncText: View {
    @State private var pulseOpacity: Double = 0.8

    var body: some View {
        Text("Mindsync")
            .font(.custom("HelveticaNeue-Bold", size: 48))
            .fontWeight(.heavy)
            .foregroundColor(.primaryWhite)
            .shadow(color: .neonGlow, radius: 15, x: 0, y: 0)
            .shadow(color: .black.opacity(0.5), radius: 5, x: 2, y: 2)
            .opacity(pulseOpacity)
            .onAppear {
                withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                    pulseOpacity = 1.0
                }
            }
    }
}

struct StarView: View {
    let size: CGFloat; let color: Color; let rotation: Double; let offset: (CGFloat, CGFloat)
    var body: some View {
        Image(systemName: "star.fill")
            .font(.system(size: size))
            .foregroundColor(color)
            .rotationEffect(.degrees(rotation))
            .offset(x: offset.0, y: offset.1)
            .shadow(color: color.opacity(0.7), radius: 8)
    }
}
