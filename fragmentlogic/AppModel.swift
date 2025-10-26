//
//  AppModel.swift
//  fragmentlogic
//
//  Created by HARES on 10/26/25.
//

import SwiftUI
import RealityKit

/// Maintains app-wide state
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
    var shouldAddPlane = false 
    // Replaced non-existent RealityKit.CameraController with a generic reference.
    // Replace `AnyObject?` with the correct controller type (or a platform-specific type) when available.
    var cameraController: AnyObject?
}
