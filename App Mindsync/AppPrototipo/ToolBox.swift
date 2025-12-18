//
//  ToolBox.swift
//  App prototipo
//
//  Created by AFP FED 28 on 15/12/25.
//
import SwiftUI

// In questo file teniamo SOLO le viste grafiche ToolBox, AssetOrSystemImage.
// Rimuoviamo UserData e Mood da qui per evitare duplicazioni.

struct ToolBox: View {
    let title: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title2)
            Text(title)
                .font(.caption.bold())
        }
        .foregroundColor(.white)
        .frame(width: 120, height: 110)
        .background(color.opacity(0.85))
        .cornerRadius(28)
        .shadow(color: color.opacity(0.4), radius: 10, x: 0, y: 5)
    }
}

struct AssetOrSystemImage: View {
    let named: String
    let systemName: String
    let width: CGFloat
    
    var body: some View {
        if UIImage(named: named) != nil {
            Image(named)
                .resizable()
                .scaledToFit()
                .frame(width: width, height: width)
        } else {
            Image(systemName: systemName)
                .resizable()
                .scaledToFit()
                .frame(width: width * 0.5)
                .foregroundColor(.blue)
                .padding(40)
                .background(Color.white.opacity(0.5))
                .clipShape(Circle())
        }
    }
}
// ... (codice esistente di ToolBox) ...

// AGGIUNGI QUESTA ESTENSIONE ALLA FINE DEL FILE
extension UIImage {
    func overlayWatermark(image: UIImage) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: self.size)
        return renderer.image { context in
            // 1. Disegna la foto originale
            self.draw(in: CGRect(origin: .zero, size: self.size))
            
            // 2. Calcola dimensioni del watermark (es. 20% della larghezza foto)
            let watermarkWidth = self.size.width * 0.25
            let aspectRatio = image.size.height / image.size.width
            let watermarkHeight = watermarkWidth * aspectRatio
            
            // 3. Calcola posizione (In basso a destra con un po' di margine)
            let padding: CGFloat = self.size.width * 0.05
            let x = self.size.width - watermarkWidth - padding
            let y = self.size.height - watermarkHeight - padding
            
            let rect = CGRect(x: x, y: y, width: watermarkWidth, height: watermarkHeight)
            
            // 4. Disegna il Koala (Watermark)
            image.draw(in: rect)
        }
    }
    
    // Helper per caricare l'immagine corretta (Asset o SF Symbol)
    static func resolveMoodImage(named: String, systemName: String) -> UIImage? {
        if let assetImage = UIImage(named: named) {
            return assetImage
        } else {
            return UIImage(systemName: systemName)?.withTintColor(.white, renderingMode: .alwaysOriginal)
        }
    }
}
