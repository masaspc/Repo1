//
//  FileRowView.swift
//  iOSFileManager
//
//  Created by Claude
//  Copyright © 2025 iOSFileManager. All rights reserved.
//

import SwiftUI

struct FileRowView: View {
    let file: FileItem
    let isSelected: Bool
    let isSelectionMode: Bool
    let onTap: () -> Void
    let onLongPress: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // 選択インジケーター
                if isSelectionMode {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(isSelected ? .blue : .gray)
                        .font(.title3)
                }

                // ファイルアイコン
                Image(systemName: file.type.iconName)
                    .font(.title2)
                    .foregroundColor(file.type.iconColor)
                    .frame(width: 40, height: 40)

                // ファイル情報
                VStack(alignment: .leading, spacing: 4) {
                    Text(file.name)
                        .font(.body)
                        .foregroundColor(.primary)
                        .lineLimit(1)

                    HStack(spacing: 8) {
                        Text(file.formattedModifiedDate)
                            .font(.caption)
                            .foregroundColor(.secondary)

                        if !file.isFolder {
                            Text("•")
                                .foregroundColor(.secondary)
                            Text(file.formattedSize)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }

                Spacer()

                // フォルダの場合は矢印を表示
                if file.isFolder && !isSelectionMode {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture {
            onLongPress()
        }
    }
}

#Preview {
    List {
        FileRowView(
            file: FileItem(
                name: "サンプルフォルダ",
                path: "/path/to/folder",
                type: .folder
            ),
            isSelected: false,
            isSelectionMode: false,
            onTap: {},
            onLongPress: {}
        )

        FileRowView(
            file: FileItem(
                name: "サンプル画像.jpg",
                path: "/path/to/image.jpg",
                type: .image,
                size: 1024000
            ),
            isSelected: true,
            isSelectionMode: true,
            onTap: {},
            onLongPress: {}
        )
    }
}
