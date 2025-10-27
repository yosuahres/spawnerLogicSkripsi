//
//  AppModel.swift
//  fragmentlogic
//
//  Created by HARES on 10/26/25.
//

import SwiftUI
import RealityKit
import ARKit 

// Helper function to normalize a SIMD3<Float> vector
func normalize(_ vector: SIMD3<Float>) -> SIMD3<Float> {
    let length = sqrt(vector.x * vector.x + vector.y * vector.y + vector.z * vector.z)
    return length == 0 ? .zero : vector / length
}

@MainActor
@Observable
class AppModel {
    let immersiveSpaceID = "ImmersiveSpace"
    enum ImmersiveSpaceState {
        case closed
        case inTransition
        case open
    }
    var immersiveSpaceState = ImmersiveSpaceState.closed
    var cameraController: AnyObject?

    // ARKit Session Management
    private let arkitSession = ARKitSession()
    private let worldTracking = WorldTrackingProvider()
    var currentWorldTrackingProvider: WorldTrackingProvider?
    var planeEntities: [Entity] = [] // Moved from ImmersiveView to AppModel for centralized management

    func startARSession() async {
        do {
            try await arkitSession.run([worldTracking])
            self.currentWorldTrackingProvider = worldTracking
            print("AppModel: ARKitSession with WorldTrackingProvider started.")
        } catch {
            print("AppModel: Error starting ARKitSession: \(error)")
        }
    }

    func stopARSession() {
        arkitSession.stop()
        self.currentWorldTrackingProvider = nil
        print("AppModel: ARKitSession stopped.")
    }

    // Function to spawn a plane, callable from anywhere with access to AppModel
    func spawnPlane(at position: SIMD3<Float>, normal: SIMD3<Float>) {
        guard currentWorldTrackingProvider != nil else {
            print("AppModel: Cannot spawn plane, WorldTrackingProvider not available.")
            return
        }

        let plane = ModelEntity(
            mesh: .generatePlane(width: 0.05, height: 0.05),
            materials: [SimpleMaterial(color: .blue, isMetallic: false)]
        )
        if var material = plane.model?.materials.first as? SimpleMaterial {
            material.faceCulling = .none
            plane.model?.materials = [material]
        }
        plane.generateCollisionShapes(recursive: false)
        plane.components.set(InputTargetComponent())
        plane.components.set(HoverEffectComponent())
        print("AppModel: Created double-sided ModelEntity plane with SimpleMaterial.")

        plane.transform.translation = position
        plane.transform.rotation = simd_quatf(from: [0,0,1], to: normal)
        planeEntities.append(plane)
        print("AppModel: planeEntities count after spawn: \(planeEntities.count). Spawned plane translation: \(plane.transform.translation)")
    }

    func spawnPlaneFromCameraRaycast() async {
        print("AppModel: 'Spawn Plane (Raycast)' triggered from AppModel.")
        guard let worldTrackingProvider = currentWorldTrackingProvider else {
            print("AppModel: WorldTrackingProvider not available. AR session might not be active.")
            return
        }
        print("AppModel: WorldTrackingProvider is available.")

        let originTransform = worldTrackingProvider.queryDeviceAnchor(atTimestamp: CACurrentMediaTime())?.originFromAnchorTransform
        let origin = SIMD3<Float>(originTransform?.columns.3.x ?? 0, originTransform?.columns.3.y ?? 0, originTransform?.columns.3.z ?? 0)
        print("AppModel: Camera Position (origin): \(origin)")

        let cameraForward = SIMD3<Float>(originTransform?.columns.2.x ?? 0, originTransform?.columns.2.y ?? 0, originTransform?.columns.2.z ?? 0)
        let rayDirection = normalize(-cameraForward)

        let defaultPlacementDistance: Float = 0.5
        let defaultPlacementPosition = origin + rayDirection * defaultPlacementDistance
        let defaultPlacementNormal = -rayDirection

        spawnPlane(at: defaultPlacementPosition, normal: defaultPlacementNormal)
    }

}
