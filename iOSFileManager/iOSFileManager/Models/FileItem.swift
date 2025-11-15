//
//  FileItem.swift
//  iOSFileManager
//
//  Created by Claude
//  Copyright © 2025 iOSFileManager. All rights reserved.
//

import Foundation
import SwiftUI

/// ファイルの種類を表す列挙型
enum FileType: String, Codable {
    case folder
    case text
    case image
    case video
    case audio
    case pdf
    case zip
    case document
    case unknown

    /// ファイル拡張子からファイルタイプを判定
    static func from(extension ext: String) -> FileType {
        switch ext.lowercased() {
        case "txt", "md", "rtf":
            return .text
        case "jpg", "jpeg", "png", "gif", "heic", "heif", "bmp", "tiff":
            return .image
        case "mp4", "mov", "avi", "mkv", "m4v":
            return .video
        case "mp3", "m4a", "wav", "aac", "flac":
            return .audio
        case "pdf":
            return .pdf
        case "zip", "rar", "7z", "tar", "gz":
            return .zip
        case "doc", "docx", "xls", "xlsx", "ppt", "pptx":
            return .document
        default:
            return .unknown
        }
    }

    /// ファイルタイプに対応するSFSymbolアイコン名
    var iconName: String {
        switch self {
        case .folder:
            return "folder.fill"
        case .text:
            return "doc.text.fill"
        case .image:
            return "photo.fill"
        case .video:
            return "video.fill"
        case .audio:
            return "music.note"
        case .pdf:
            return "doc.fill"
        case .zip:
            return "doc.zipper"
        case .document:
            return "doc.richtext.fill"
        case .unknown:
            return "doc"
        }
    }

    /// ファイルタイプに対応するアイコンカラー
    var iconColor: Color {
        switch self {
        case .folder:
            return .blue
        case .text:
            return .gray
        case .image:
            return .green
        case .video:
            return .purple
        case .audio:
            return .pink
        case .pdf:
            return .red
        case .zip:
            return .orange
        case .document:
            return .blue
        case .unknown:
            return .gray
        }
    }
}

/// ファイルまたはフォルダを表すモデル
struct FileItem: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var path: String
    var type: FileType
    var size: Int64
    var createdAt: Date
    var modifiedAt: Date
    var isFavorite: Bool
    var tags: [String]
    var isEncrypted: Bool

    init(
        id: UUID = UUID(),
        name: String,
        path: String,
        type: FileType,
        size: Int64 = 0,
        createdAt: Date = Date(),
        modifiedAt: Date = Date(),
        isFavorite: Bool = false,
        tags: [String] = [],
        isEncrypted: Bool = false
    ) {
        self.id = id
        self.name = name
        self.path = path
        self.type = type
        self.size = size
        self.createdAt = createdAt
        self.modifiedAt = modifiedAt
        self.isFavorite = isFavorite
        self.tags = tags
        self.isEncrypted = isEncrypted
    }

    /// URL から FileItem を作成
    init?(url: URL) {
        do {
            let resourceValues = try url.resourceValues(forKeys: [
                .nameKey,
                .isDirectoryKey,
                .fileSizeKey,
                .creationDateKey,
                .contentModificationDateKey
            ])

            guard let name = resourceValues.name else { return nil }

            self.id = UUID()
            self.name = name
            self.path = url.path

            if resourceValues.isDirectory == true {
                self.type = .folder
                self.size = 0
            } else {
                let fileExtension = url.pathExtension
                self.type = FileType.from(extension: fileExtension)
                self.size = Int64(resourceValues.fileSize ?? 0)
            }

            self.createdAt = resourceValues.creationDate ?? Date()
            self.modifiedAt = resourceValues.contentModificationDate ?? Date()
            self.isFavorite = false
            self.tags = []
            self.isEncrypted = false
        } catch {
            return nil
        }
    }

    /// ファイルサイズを人間が読みやすい形式に変換
    var formattedSize: String {
        if type == .folder {
            return "-"
        }

        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB, .useTB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: size)
    }

    /// 更新日時を人間が読みやすい形式に変換
    var formattedModifiedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.string(from: modifiedAt)
    }

    /// フォルダかどうかを判定
    var isFolder: Bool {
        return type == .folder
    }
}

/// フォルダを表すモデル
struct FolderItem: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var path: String
    var parentId: UUID?
    var createdAt: Date
    var modifiedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        path: String,
        parentId: UUID? = nil,
        createdAt: Date = Date(),
        modifiedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.path = path
        self.parentId = parentId
        self.createdAt = createdAt
        self.modifiedAt = modifiedAt
    }
}

/// ソート順を表す列挙型
enum SortOrder: String, CaseIterable {
    case nameAscending = "名前（昇順）"
    case nameDescending = "名前（降順）"
    case dateAscending = "日付（古い順）"
    case dateDescending = "日付（新しい順）"
    case sizeAscending = "サイズ（小さい順）"
    case sizeDescending = "サイズ（大きい順）"
    case typeAscending = "種類（昇順）"

    /// ソート順に対応するSFSymbolアイコン名
    var iconName: String {
        switch self {
        case .nameAscending, .nameDescending:
            return "textformat"
        case .dateAscending, .dateDescending:
            return "calendar"
        case .sizeAscending, .sizeDescending:
            return "arrow.up.arrow.down"
        case .typeAscending:
            return "folder"
        }
    }
}

/// 表示モードを表す列挙型
enum DisplayMode: String, CaseIterable {
    case list = "リスト"
    case grid = "グリッド"

    var iconName: String {
        switch self {
        case .list:
            return "list.bullet"
        case .grid:
            return "square.grid.2x2"
        }
    }
}
