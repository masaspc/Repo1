//
//  SettingsView.swift
//  iOSFileManager
//
//  Created by Claude
//  Copyright © 2025 iOSFileManager. All rights reserved.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var fileManager: FileManagerService
    @State private var showingStorageAnalysis = false

    var body: some View {
        NavigationStack {
            List {
                // ストレージセクション
                Section(header: Text("ストレージ")) {
                    storageInfoRow

                    NavigationLink(destination: StorageAnalysisView()) {
                        Label("ストレージ分析", systemImage: "chart.pie.fill")
                    }
                }

                // 表示設定セクション
                Section(header: Text("表示")) {
                    HStack {
                        Label("デフォルト表示", systemImage: "eye.fill")
                        Spacer()
                        Text("リスト")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Label("ソート順", systemImage: "arrow.up.arrow.down")
                        Spacer()
                        Text("名前順")
                            .foregroundColor(.secondary)
                    }
                }

                // データ管理セクション
                Section(header: Text("データ管理")) {
                    Button(action: clearRecentFiles) {
                        Label("最近使用したファイルをクリア", systemImage: "clock.arrow.circlepath")
                            .foregroundColor(.red)
                    }

                    Button(action: clearFavorites) {
                        Label("お気に入りをクリア", systemImage: "star.slash")
                            .foregroundColor(.red)
                    }
                }

                // アプリ情報セクション
                Section(header: Text("アプリ情報")) {
                    HStack {
                        Text("バージョン")
                        Spacer()
                        Text("1.0.0 (MVP)")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("ビルド")
                        Spacer()
                        Text("1")
                            .foregroundColor(.secondary)
                    }

                    Link(destination: URL(string: "https://github.com")!) {
                        Label("GitHub", systemImage: "link")
                    }
                }
            }
            .navigationTitle("設定")
        }
    }

    private var storageInfoRow: some View {
        let storageInfo = fileManager.getStorageInfo()
        let usedGB = Double(storageInfo.used) / 1_000_000_000
        let totalGB = Double(storageInfo.total) / 1_000_000_000
        let usedPercentage = totalGB > 0 ? (Double(storageInfo.used) / Double(storageInfo.total)) * 100 : 0

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("使用容量", systemImage: "internaldrive.fill")
                Spacer()
                Text(String(format: "%.1f / %.1f GB", usedGB, totalGB))
                    .foregroundColor(.secondary)
            }

            ProgressView(value: usedPercentage, total: 100)
                .tint(usedPercentage > 90 ? .red : usedPercentage > 70 ? .orange : .blue)

            Text(String(format: "%.1f%% 使用中", usedPercentage))
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private func clearRecentFiles() {
        // UserDefaultsから最近使用したファイルをクリア
        UserDefaults.standard.removeObject(forKey: "recentFiles")
        fileManager.recentFiles.removeAll()
    }

    private func clearFavorites() {
        // UserDefaultsからお気に入りをクリア
        UserDefaults.standard.removeObject(forKey: "favorites")
        fileManager.favorites.removeAll()
    }
}

#Preview {
    SettingsView()
        .environmentObject(FileManagerService.shared)
}
