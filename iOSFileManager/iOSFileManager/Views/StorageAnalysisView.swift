//
//  StorageAnalysisView.swift
//  iOSFileManager
//
//  Created by Claude
//  Copyright © 2025 iOSFileManager. All rights reserved.
//

import SwiftUI

struct StorageAnalysisView: View {
    @EnvironmentObject var fileManager: FileManagerService
    @State private var storageByType: [FileType: Int64] = [:]
    @State private var isLoading = true

    var body: some View {
        List {
            Section(header: Text("ファイルタイプ別使用容量")) {
                if isLoading {
                    HStack {
                        Spacer()
                        ProgressView()
                        Spacer()
                    }
                } else if storageByType.isEmpty {
                    Text("データがありません")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(sortedStorageData, id: \.0) { type, size in
                        storageRow(type: type, size: size)
                    }
                }
            }

            Section(header: Text("総使用容量")) {
                let totalSize = storageByType.values.reduce(0, +)
                HStack {
                    Text("合計")
                        .font(.headline)
                    Spacer()
                    Text(formatBytes(totalSize))
                        .font(.headline)
                        .foregroundColor(.blue)
                }
            }
        }
        .navigationTitle("ストレージ分析")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            analyzeStorage()
        }
    }

    private var sortedStorageData: [(FileType, Int64)] {
        storageByType.sorted { $0.value > $1.value }
    }

    private func storageRow(type: FileType, size: Int64) -> some View {
        let totalSize = storageByType.values.reduce(0, +)
        let percentage = totalSize > 0 ? (Double(size) / Double(totalSize)) * 100 : 0

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: type.iconName)
                    .foregroundColor(type.iconColor)
                    .frame(width: 24)

                Text(typeDisplayName(type))

                Spacer()

                Text(formatBytes(size))
                    .foregroundColor(.secondary)
            }

            ProgressView(value: percentage, total: 100)
                .tint(type.iconColor)

            Text(String(format: "%.1f%%", percentage))
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }

    private func analyzeStorage() {
        isLoading = true

        DispatchQueue.global(qos: .userInitiated).async {
            let analysis = fileManager.analyzeStorageByType()

            DispatchQueue.main.async {
                self.storageByType = analysis
                self.isLoading = false
            }
        }
    }

    private func formatBytes(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB, .useTB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }

    private func typeDisplayName(_ type: FileType) -> String {
        switch type {
        case .folder:
            return "フォルダ"
        case .text:
            return "テキスト"
        case .image:
            return "画像"
        case .video:
            return "動画"
        case .audio:
            return "音楽"
        case .pdf:
            return "PDF"
        case .zip:
            return "圧縮ファイル"
        case .document:
            return "ドキュメント"
        case .unknown:
            return "その他"
        }
    }
}

#Preview {
    NavigationStack {
        StorageAnalysisView()
            .environmentObject(FileManagerService.shared)
    }
}
