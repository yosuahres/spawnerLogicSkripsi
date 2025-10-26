//
//  fragmentlogicApp.swift
//  fragmentlogic
//
//  Created by HARES on 10/26/25.
//

import SwiftUI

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
                }
                .onDisappear {
                    print("ImmersiveSpace: ImmersiveView disappeared.")
                    appModel.immersiveSpaceState = .closed
                }
        }
        .immersionStyle(selection: .constant(.full), in: .full)
     }
}
