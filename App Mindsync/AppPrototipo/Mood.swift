//
//  Mood.swift
//  App prototipo
//
//  Created by AFP FED 28 on 15/12/25.
//
import SwiftUI

struct Mood: Identifiable {
    let id = UUID()
    let imageName: String
    let name: String
    let color: Color
    
    var fallbackIcon: String {
        switch name {
        case "Felicità": return "face.smiling"
        case "Tristezza": return "cloud.rain"
        case "Rabbia": return "flame"
        case "Ansioso": return "wind"
        default: return "zzz"
        }
    }
    
    static let allMoods: [Mood] = [
        .init(imageName: "koala_happy", name: "Happy", color: .yellow),
        .init(imageName: "koala_sad", name: "Sad", color: .blue),
        .init(imageName: "koala_angry", name: "Angry", color: .red),
        .init(imageName: "koala_anxious", name: "Anxious", color: .purple),
        .init(imageName: "koala_tired", name: "Tired", color: .gray)
    ]
}
