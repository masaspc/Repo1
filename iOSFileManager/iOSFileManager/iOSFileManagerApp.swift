//
//  iOSFileManagerApp.swift
//  iOSFileManager
//
//  Created by Claude
//  Copyright © 2025 iOSFileManager. All rights reserved.
//

import SwiftUI

@main
struct iOSFileManagerApp: App {
    @StateObject private var fileManager = FileManagerService.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(fileManager)
        }
    }
}
