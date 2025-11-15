//
//  FileGridItemView.swift
//  iOSFileManager
//
//  Created by Claude
//  Copyright © 2025 iOSFileManager. All rights reserved.
//

import SwiftUI

struct FileGridItemView: View {
    let file: FileItem
    let isSelected: Bool
    let isSelectionMode: Bool
    let onTap: () -> Void
    let onLongPress: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    // ファイルアイコン
                    Image(systemName: file.type.iconName)
                        .font(.system(size: 50))
                        .foregroundColor(file.type.iconColor)
                        .frame(width: 100, height: 100)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)

                    // 選択インジケーター
                    if isSelectionMode {
                        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(isSelected ? .blue : .gray)
                            .font(.title3)
                            .padding(8)
                            .background(Color.white)
                            .clipShape(Circle())
                            .offset(x: 8, y: -8)
                    }
                }

                // ファイル名
                Text(file.name)
                    .font(.caption)
                    .foregroundColor(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .frame(height: 32)

                // ファイルサイズ
                if !file.isFolder {
                    Text(file.formattedSize)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 100)
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture {
            onLongPress()
        }
    }
}

#Preview {
    HStack(spacing: 16) {
        FileGridItemView(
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

        FileGridItemView(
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
    .padding()
}
