//
//  ContentView.swift
//  iOSFileManager
//
//  Created by Claude
//  Copyright © 2025 iOSFileManager. All rights reserved.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var fileManager: FileManagerService

    var body: some View {
        TabView {
            FileListView()
                .tabItem {
                    Label("ファイル", systemImage: "folder.fill")
                }

            RecentFilesView()
                .tabItem {
                    Label("最近", systemImage: "clock.fill")
                }

            FavoritesView()
                .tabItem {
                    Label("お気に入り", systemImage: "star.fill")
                }

            SettingsView()
                .tabItem {
                    Label("設定", systemImage: "gear")
                }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(FileManagerService.shared)
}
