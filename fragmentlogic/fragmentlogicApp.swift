//
//  fragmentlogicApp.swift
//  fragmentlogic
//
//  Created by HARES on 10/26/25.
//

import SwiftUI
import ARKit

@main
struct fragmentlogicApp: App {

    @State private var appModel = AppModel()

    init() {
        print("fragmentlogicApp: Initializing application.")
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appModel)
        }

        ImmersiveSpace(id: appModel.immersiveSpaceID) {
            ImmersiveView()
                .environment(appModel)
                .onAppear {
                    print("ImmersiveSpace: ImmersiveView appeared.")
                    appModel.immersiveSpaceState = .open
                    Task {
                        await appModel.startARSession()
                    }
                }
                .onDisappear {
                    print("ImmersiveSpace: ImmersiveView disappeared.")
                    appModel.immersiveSpaceState = .closed
                    appModel.stopARSession()
                }
        }
        .immersionStyle(selection: .constant(.full), in: .full)
     }
}
