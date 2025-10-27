//
//  ContentView.swift
//  fragmentlogic
//
//  Created by HARES on 10/26/25.
//

import SwiftUI
import RealityKit
import RealityKitContent

struct ContentView: View {
    @Environment(AppModel.self) private var appModel

    init() {
        print("ContentView: Initializing ContentView.")
    }

    var body: some View {
        VStack {    
            Text("Mandible Osteotomy Planner")
                .font(.largeTitle)
                .padding(.bottom, 20)

            ToggleImmersiveSpaceButton()
                .padding()

            Button("Spawn Plane (Window UI)") {
                Task { await appModel.spawnPlaneFromCameraRaycast() }
            }
            .padding()
            .disabled(appModel.immersiveSpaceState != .open) // Only enable if immersive space is open

        }
        .padding()
        .onAppear {
            print("ContentView: ContentView appeared.")
        }
        .onDisappear {
            print("ContentView: ContentView disappeared.")
        }
    }
}
