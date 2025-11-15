//
//  RecentFilesView.swift
//  iOSFileManager
//
//  Created by Claude
//  Copyright © 2025 iOSFileManager. All rights reserved.
//

import SwiftUI

struct RecentFilesView: View {
    @EnvironmentObject var fileManager: FileManagerService
    @State private var selectedFileURL: URL?
    @State private var showingQuickLook = false

    var body: some View {
        NavigationStack {
            Group {
                if fileManager.recentFiles.isEmpty {
                    emptyStateView
                } else {
                    fileList
                }
            }
            .navigationTitle("最近")
            .sheet(isPresented: $showingQuickLook) {
                if let url = selectedFileURL {
                    QuickLookView(url: url)
                }
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "clock")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("最近使用したファイルがありません")
                .font(.title2)
                .foregroundColor(.gray)
            Text("ファイルを開くと、ここに表示されます")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    private var fileList: some View {
        List(fileManager.recentFiles) { file in
            FileRowView(
                file: file,
                isSelected: false,
                isSelectionMode: false
            ) {
                handleFileTap(file)
            } onLongPress: {
                // 長押し処理なし
            }
        }
    }

    private func handleFileTap(_ file: FileItem) {
        if file.isFolder {
            fileManager.navigateTo(directory: URL(fileURLWithPath: file.path))
        } else {
            selectedFileURL = URL(fileURLWithPath: file.path)
            showingQuickLook = true
        }
    }
}

#Preview {
    RecentFilesView()
        .environmentObject(FileManagerService.shared)
}
