//
//  ImmersiveView.swift
//  fragmentlogic
//
//  Created by HARES on 10/26/25.
//

import SwiftUI
import RealityKit
import RealityKitContent

struct ImmersiveView: View {
    @Environment(AppModel.self) private var appModel
    
    
    @State private var planeEntities: [Entity] = []
    @State private var rootEntity = Entity() 
    @State private var mandibleEntity: Entity?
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
                    
                    mandibleEntity = loadedMandible
                    
                    loadedMandible.components.set(InputTargetComponent())
                    print("ImmersiveView: InputTargetComponent added to mandibleEntity.")
                }
            }
        } update: { content in
            print("RealityView update closure executed. Plane entities count: \(planeEntities.count)")
            for plane in planeEntities where plane.parent == nil {
                print("ImmersiveView: Adding new plane to rootEntity.")
                rootEntity.addChild(plane)
            }
        }
        .onAppear {
            print("ImmersiveView: RealityView appeared.")
        }
        .onDisappear {
            print("ImmersiveView: RealityView disappeared.")
        }
        .onChange(of: appModel.shouldAddPlane) { newValue in
            if newValue {
                print("ImmersiveView: appModel.shouldAddPlane triggered. Creating new plane.")
                let plane = ModelEntity(
                    mesh: .generatePlane(width: 0.05, height: 0.05), 
                    materials: [SimpleMaterial(color: .red, isMetallic: false)]
                )
                if var material = plane.model?.materials.first as? SimpleMaterial {
                    material.faceCulling = .none
                    plane.model?.materials = [material]
                }
                plane.generateCollisionShapes(recursive: false)
                plane.components.set(InputTargetComponent())
                plane.components.set(HoverEffectComponent())
                print("ImmersiveView: Created double-sided ModelEntity plane with SimpleMaterial.")

                if let mandible = mandibleEntity {
                    let worldMatrix = mandible.transformMatrix(relativeTo: nil)
                    let worldPos = SIMD3<Float>(worldMatrix.columns.3.x, worldMatrix.columns.3.y, worldMatrix.columns.3.z)
                    
                    var forward = SIMD3<Float>(worldMatrix.columns.2.x, worldMatrix.columns.2.y, worldMatrix.columns.2.z)
                    if simd_length(forward) > 0 {
                        forward = simd_normalize(forward)
                    } else {
                        forward = SIMD3<Float>(0, 0, -1) 
                    }
                    
                    let forwardOffset: Float = 0.02
                    let placement = worldPos + forward * forwardOffset
                    
                    let upright = simd_quatf(angle: -Float.pi / 2, axis: SIMD3<Float>(1, 0, 0))
                    let combinedRotation = mandible.transform.rotation * upright
                    plane.transform.rotation = combinedRotation
                    plane.transform.translation = placement
                    rootEntity.addChild(plane)
                    print("ImmersiveView: Plane placed upright at mandible world position. Translation: \(plane.transform.translation), Rotation: \(plane.transform.rotation)")
                } else {
                    plane.transform.rotation = simd_quatf(angle: -Float.pi / 2, axis: SIMD3<Float>(1, 0, 0))
                    plane.transform.translation = SIMD3<Float>(x: 0, y: 1.0, z: -0.5)
                    rootEntity.addChild(plane)
                    print("ImmersiveView: Plane placed upright at fallback position. Translation: \(plane.transform.translation), Rotation: \(plane.transform.rotation)")
                }
                
                planeEntities.append(plane)
                appModel.shouldAddPlane = false 
            }
        }
        .gesture(
            SpatialTapGesture()
                .targetedToAnyEntity()
                .onEnded { event in
                    print("ImmersiveView: Spatial tap gesture ended at \(event.location3D).")
                    let plane = ModelEntity(
                        mesh: .generatePlane(width: 0.2, height: 0.2),
                        materials: [SimpleMaterial(color: .blue, isMetallic: false)]
                    )
                    if var material = plane.model?.materials.first as? SimpleMaterial {
                        material.faceCulling = .none
                        plane.model?.materials = [material]
                    }
                    plane.generateCollisionShapes(recursive: false)
                    plane.components.set(InputTargetComponent())
                    plane.components.set(HoverEffectComponent())
                    print("ImmersiveView: Created double-sided tapped ModelEntity plane with SimpleMaterial.")

                    let hitLocation = SIMD3<Float>(event.location3D)
                    plane.transform.translation = hitLocation
                    planeEntities.append(plane)
                    print("ImmersiveView: planeEntities count after tap: \(planeEntities.count). Tapped plane translation: \(plane.transform.translation)")
                }
        )
        .gesture(Gestures.dragGesture(modelEntity: $hoveredEntity, initialTransform: $initialTransform))
        .gesture(Gestures.rotationGesture(modelEntity: $hoveredEntity, initialRotation: $initialRotation))
    }
}
