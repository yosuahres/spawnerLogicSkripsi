//
//  ImmersiveView.swift
//  fragmentlogic
//
//  Created by HARES on 10/26/25.
//

import SwiftUI
import RealityKit
import RealityKitContent
import ARKit

struct ImmersiveView: View {
    @Environment(AppModel.self) private var appModel
    
    @State private var rootEntity = Entity()
    @State private var mandibleEntity: ModelEntity?
    @State private var hoveredEntity: ModelEntity?
    @State private var initialTransform: Transform?
    @State private var initialRotation: simd_quatf?

    init() {
        print("ImmersiveView: Initializing ImmersiveView.")
    }

    var body: some View {
        RealityView { content in
            print("RealityView make closure executed.")
            content.add(rootEntity)

            Task {
                if let loadedMandible = try? await Entity(named: "CHARIS KRISNA MUKTI_ TN_Mandibula_001", in: .main) {
                    print("ImmersiveView: Mandible entity loaded.")
                    
                    loadedMandible.transform.translation = SIMD3<Float>(x: 0, y: 1.5, z: -1.0)
                    loadedMandible.transform.scale = [0.001, 0.001, 0.001]
                    
                    rootEntity.addChild(loadedMandible)
                    
                    if let model = loadedMandible as? ModelEntity {
                        mandibleEntity = model
                    } else {
                        mandibleEntity = nil
                    }
                    
                    loadedMandible.components.set(InputTargetComponent())
                    print("ImmersiveView: InputTargetComponent added to mandibleEntity.")
                }
            }
        } update: { content in
            print("RealityView update closure executed. AppModel plane entities count: \(appModel.planeEntities.count)")
            for plane in appModel.planeEntities where plane.parent == nil {
                print("ImmersiveView: Adding new plane from AppModel to rootEntity.")
                rootEntity.addChild(plane)
            }
        }
        .onAppear {
            print("ImmersiveView: RealityView appeared.")
        }
        .onDisappear {
            print("ImmersiveView: RealityView disappeared.")
        }
        .gesture(Gestures.dragGesture(modelEntity: $hoveredEntity, initialTransform: $initialTransform))
        .gesture(Gestures.rotationGesture(modelEntity: $hoveredEntity, initialRotation: $initialRotation))
    }
}
