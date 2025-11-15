//
//  FavoritesView.swift
//  iOSFileManager
//
//  Created by Claude
//  Copyright © 2025 iOSFileManager. All rights reserved.
//

import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject var fileManager: FileManagerService
    @State private var selectedFileURL: URL?
    @State private var showingQuickLook = false

    var body: some View {
        NavigationStack {
            Group {
                if fileManager.favorites.isEmpty {
                    emptyStateView
                } else {
                    fileList
                }
            }
            .navigationTitle("お気に入り")
            .sheet(isPresented: $showingQuickLook) {
                if let url = selectedFileURL {
                    QuickLookView(url: url)
                }
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "star")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("お気に入りがありません")
                .font(.title2)
                .foregroundColor(.gray)
            Text("ファイルをお気に入りに追加すると、ここに表示されます")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    private var fileList: some View {
        List {
            ForEach(fileManager.favorites) { file in
                FileRowView(
                    file: file,
                    isSelected: false,
                    isSelectionMode: false
                ) {
                    handleFileTap(file)
                } onLongPress: {
                    // 長押し処理なし
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        fileManager.removeFromFavorites(item: file)
                    } label: {
                        Label("削除", systemImage: "trash")
                    }
                }
            }
        }
    }

    private func handleFileTap(_ file: FileItem) {
        if file.isFolder {
            fileManager.navigateTo(directory: URL(fileURLWithPath: file.path))
        } else {
            fileManager.addToRecentFiles(item: file)
            selectedFileURL = URL(fileURLWithPath: file.path)
            showingQuickLook = true
        }
    }
}

#Preview {
    FavoritesView()
        .environmentObject(FileManagerService.shared)
}
