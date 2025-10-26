import SwiftUI
import RealityKit
import RealityKitContent
import ARKit

struct Gestures {
    static func dragGesture(modelEntity: Binding<ModelEntity?>, initialTransform: Binding<Transform?>) -> some Gesture {
        DragGesture()
            .targetedToAnyEntity()
            .onChanged { value in
                if modelEntity.wrappedValue == nil {
                    modelEntity.wrappedValue = value.entity as? ModelEntity
                }
                guard let model = modelEntity.wrappedValue else { return }
                
                if initialTransform.wrappedValue == nil {
                    initialTransform.wrappedValue = model.transform
                }
                let convertedTranslation: SIMD3<Float>
                if let parent = model.parent {
                    let v = value.convert(value.translation3D, from: .local, to: parent) 
                    convertedTranslation = SIMD3<Float>(Float(v.x), Float(v.y), Float(v.z))
                } else {
                    let v = value.translation3D 
                    convertedTranslation = SIMD3<Float>(Float(v.x), Float(v.y), Float(v.z))
                }

                var newTransform = initialTransform.wrappedValue!
                newTransform.translation += convertedTranslation
                model.transform = newTransform
            }
            .onEnded { _ in
                initialTransform.wrappedValue = nil
                modelEntity.wrappedValue = nil
            }
    }

    static func rotationGesture(modelEntity: Binding<ModelEntity?>, initialRotation: Binding<simd_quatf?>) -> some Gesture {
        RotateGesture3D(constrainedToAxis: .z, minimumAngleDelta: .degrees(1)) 
            .targetedToAnyEntity()
            .onChanged { value in
                if modelEntity.wrappedValue == nil {
                    modelEntity.wrappedValue = value.entity as? ModelEntity
                }
                
                guard let model = modelEntity.wrappedValue else { return }

                if initialRotation.wrappedValue == nil {
                    initialRotation.wrappedValue = model.transform.rotation
                }

                let gestureRotation = simd_quatf(value.rotation)
                model.transform.rotation = initialRotation.wrappedValue! * gestureRotation
            }
            .onEnded { _ in
                initialRotation.wrappedValue = nil
                modelEntity.wrappedValue = nil
            }
    }
}
