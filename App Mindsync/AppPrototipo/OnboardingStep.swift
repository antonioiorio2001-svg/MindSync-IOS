//
//  OnboardingStep.swift
//  App Mindsync
//
//  Created by AFP FED 28 on 15/12/25.
//

import Foundation

struct OnboardingStep: Identifiable {
    let id = UUID()
    let image: String
    let title: String
    let description: String
    
    // Manteniamo compatibilità se servisse, ma opzionale
    var showInput: Bool = false
}

