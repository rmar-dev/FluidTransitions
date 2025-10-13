//
//  DemoAppApp.swift
//  DemoApp
//
//  Created by Rabeto, Ricardo (Developer) on 10/10/2025.
//

import SwiftUI
import FluidTransitions

@main
struct DemoAppApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .edgeGestureProxy(actions: [])  // Global edge gesture handler
        }
    }
}
