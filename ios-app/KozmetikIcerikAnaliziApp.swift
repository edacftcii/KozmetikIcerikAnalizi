//
//  KozmetikIcerikAnaliziApp.swift
//  KozmetikIcerikAnalizi
//
//  Created by Eda on 19.12.2025.
//

import SwiftUI
import Firebase

@main
struct KozmetikIcerikAnaliziApp: App {

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

