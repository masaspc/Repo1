//
//  FileManagerService.swift
//  iOSFileManager
//
//  Created by Claude
//  Copyright © 2025 iOSFileManager. All rights reserved.
//

import Foundation
import Combine
import UIKit

/// ファイル管理サービス
class FileManagerService: ObservableObject {
    static let shared = FileManagerService()

    @Published var currentDirectory: URL
    @Published var files: [FileItem] = []
    @Published var favorites: [FileItem] = []
    @Published var recentFiles: [FileItem] = []
    @Published var searchResults: [FileItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let fileManager = Foundation.FileManager.default
    private let documentsDirectory: URL
    private var favoritesKey = "favorites"
    private var recentFilesKey = "recentFiles"

    private init() {
        // Documents ディレクトリを取得
        self.documentsDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        self.currentDirectory = documentsDirectory

        // 初期化
        loadFavorites()
        loadRecentFiles()
        loadFiles()
    }

    // MARK: - ファイル読み込み

    /// 現在のディレクトリのファイル一覧を読み込む
    func loadFiles(at directory: URL? = nil) {
        isLoading = true
        errorMessage = nil

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }

            let targetDirectory = directory ?? self.currentDirectory

            do {
                let urls = try self.fileManager.contentsOfDirectory(
                    at: targetDirectory,
                    includingPropertiesForKeys: [
                        .nameKey,
                        .isDirectoryKey,
                        .fileSizeKey,
                        .creationDateKey,
                        .contentModificationDateKey
                    ],
                    options: [.skipsHiddenFiles]
                )

                let items = urls.compactMap { FileItem(url: $0) }

                DispatchQueue.main.async {
                    self.files = items
                    self.isLoading = false
                    if let directory = directory {
                        self.currentDirectory = directory
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "ファイルの読み込みに失敗しました: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }

    /// ディレクトリを変更
    func navigateTo(directory: URL) {
        loadFiles(at: directory)
    }

    /// 親ディレクトリに移動
    func navigateToParent() {
        let parent = currentDirectory.deletingLastPathComponent()
        if parent.path.hasPrefix(documentsDirectory.path) {
            navigateTo(directory: parent)
        }
    }

    /// ルートディレクトリに移動
    func navigateToRoot() {
        navigateTo(directory: documentsDirectory)
    }

    // MARK: - ファイル操作

    /// フォルダを作成
    func createFolder(name: String, at directory: URL? = nil) throws {
        let targetDirectory = directory ?? currentDirectory
        let folderURL = targetDirectory.appendingPathComponent(name)

        try fileManager.createDirectory(at: folderURL, withIntermediateDirectories: false)
        loadFiles()
    }

    /// ファイルを作成
    func createFile(name: String, content: String = "", at directory: URL? = nil) throws {
        let targetDirectory = directory ?? currentDirectory
        let fileURL = targetDirectory.appendingPathComponent(name)

        guard fileManager.createFile(atPath: fileURL.path, contents: content.data(using: .utf8)) else {
            throw NSError(domain: "FileManagerService", code: -1, userInfo: [
                NSLocalizedDescriptionKey: "ファイルの作成に失敗しました"
            ])
        }

        loadFiles()
    }

    /// ファイルまたはフォルダを削除
    func delete(item: FileItem) throws {
        let url = URL(fileURLWithPath: item.path)
        try fileManager.trashItem(at: url, resultingItemURL: nil)
        loadFiles()

        // お気に入りと最近使用したファイルからも削除
        favorites.removeAll { $0.id == item.id }
        recentFiles.removeAll { $0.id == item.id }
        saveFavorites()
        saveRecentFiles()
    }

    /// 複数のファイルまたはフォルダを削除
    func delete(items: [FileItem]) throws {
        for item in items {
            try delete(item: item)
        }
    }

    /// ファイルまたはフォルダをコピー
    func copy(item: FileItem, to destination: URL) throws {
        let sourceURL = URL(fileURLWithPath: item.path)
        let destinationURL = destination.appendingPathComponent(item.name)

        try fileManager.copyItem(at: sourceURL, to: destinationURL)
        loadFiles()
    }

    /// ファイルまたはフォルダを移動
    func move(item: FileItem, to destination: URL) throws {
        let sourceURL = URL(fileURLWithPath: item.path)
        let destinationURL = destination.appendingPathComponent(item.name)

        try fileManager.moveItem(at: sourceURL, to: destinationURL)
        loadFiles()
    }

    /// ファイルまたはフォルダの名前を変更
    func rename(item: FileItem, newName: String) throws {
        let sourceURL = URL(fileURLWithPath: item.path)
        let destinationURL = sourceURL.deletingLastPathComponent().appendingPathComponent(newName)

        try fileManager.moveItem(at: sourceURL, to: destinationURL)
        loadFiles()

        // お気に入りと最近使用したファイルも更新
        if let index = favorites.firstIndex(where: { $0.id == item.id }) {
            favorites[index].name = newName
            favorites[index].path = destinationURL.path
            saveFavorites()
        }

        if let index = recentFiles.firstIndex(where: { $0.id == item.id }) {
            recentFiles[index].name = newName
            recentFiles[index].path = destinationURL.path
            saveRecentFiles()
        }
    }

    // MARK: - お気に入り機能

    /// お気に入りに追加
    func addToFavorites(item: FileItem) {
        if !favorites.contains(where: { $0.id == item.id }) {
            var updatedItem = item
            updatedItem.isFavorite = true
            favorites.append(updatedItem)
            saveFavorites()
        }
    }

    /// お気に入りから削除
    func removeFromFavorites(item: FileItem) {
        favorites.removeAll { $0.id == item.id }
        saveFavorites()
    }

    /// お気に入りの切り替え
    func toggleFavorite(item: FileItem) {
        if favorites.contains(where: { $0.id == item.id }) {
            removeFromFavorites(item: item)
        } else {
            addToFavorites(item: item)
        }
    }

    /// お気に入りを保存
    private func saveFavorites() {
        if let encoded = try? JSONEncoder().encode(favorites) {
            UserDefaults.standard.set(encoded, forKey: favoritesKey)
        }
    }

    /// お気に入りを読み込み
    private func loadFavorites() {
        if let data = UserDefaults.standard.data(forKey: favoritesKey),
           let decoded = try? JSONDecoder().decode([FileItem].self, from: data) {
            favorites = decoded
        }
    }

    // MARK: - 最近使用したファイル

    /// 最近使用したファイルに追加
    func addToRecentFiles(item: FileItem) {
        // 既存のエントリーを削除
        recentFiles.removeAll { $0.id == item.id }

        // 先頭に追加
        recentFiles.insert(item, at: 0)

        // 最大20件まで保持
        if recentFiles.count > 20 {
            recentFiles = Array(recentFiles.prefix(20))
        }

        saveRecentFiles()
    }

    /// 最近使用したファイルを保存
    private func saveRecentFiles() {
        if let encoded = try? JSONEncoder().encode(recentFiles) {
            UserDefaults.standard.set(encoded, forKey: recentFilesKey)
        }
    }

    /// 最近使用したファイルを読み込み
    private func loadRecentFiles() {
        if let data = UserDefaults.standard.data(forKey: recentFilesKey),
           let decoded = try? JSONDecoder().decode([FileItem].self, from: data) {
            recentFiles = decoded
        }
    }

    // MARK: - 検索機能

    /// ファイルを検索
    func search(query: String, in directory: URL? = nil) {
        guard !query.isEmpty else {
            searchResults = []
            return
        }

        isLoading = true
        let targetDirectory = directory ?? currentDirectory

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }

            var results: [FileItem] = []
            let enumerator = self.fileManager.enumerator(
                at: targetDirectory,
                includingPropertiesForKeys: [
                    .nameKey,
                    .isDirectoryKey,
                    .fileSizeKey,
                    .creationDateKey,
                    .contentModificationDateKey
                ],
                options: [.skipsHiddenFiles]
            )

            while let url = enumerator?.nextObject() as? URL {
                if url.lastPathComponent.localizedCaseInsensitiveContains(query) {
                    if let item = FileItem(url: url) {
                        results.append(item)
                    }
                }
            }

            DispatchQueue.main.async {
                self.searchResults = results
                self.isLoading = false
            }
        }
    }

    // MARK: - ソート機能

    /// ファイルをソート
    func sortFiles(_ files: [FileItem], by sortOrder: SortOrder) -> [FileItem] {
        switch sortOrder {
        case .nameAscending:
            return files.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        case .nameDescending:
            return files.sorted { $0.name.localizedStandardCompare($1.name) == .orderedDescending }
        case .dateAscending:
            return files.sorted { $0.modifiedAt < $1.modifiedAt }
        case .dateDescending:
            return files.sorted { $0.modifiedAt > $1.modifiedAt }
        case .sizeAscending:
            return files.sorted { $0.size < $1.size }
        case .sizeDescending:
            return files.sorted { $0.size > $1.size }
        case .typeAscending:
            return files.sorted { $0.type.rawValue < $1.type.rawValue }
        }
    }

    // MARK: - ストレージ管理

    /// 使用容量を取得
    func getStorageInfo() -> (used: Int64, total: Int64, available: Int64) {
        do {
            let systemAttributes = try fileManager.attributesOfFileSystem(forPath: documentsDirectory.path)
            let totalSpace = systemAttributes[.systemSize] as? Int64 ?? 0
            let freeSpace = systemAttributes[.systemFreeSize] as? Int64 ?? 0
            let usedSpace = totalSpace - freeSpace

            return (used: usedSpace, total: totalSpace, available: freeSpace)
        } catch {
            return (used: 0, total: 0, available: 0)
        }
    }

    /// ディレクトリのサイズを計算
    func calculateDirectorySize(at url: URL) -> Int64 {
        var totalSize: Int64 = 0

        if let enumerator = fileManager.enumerator(at: url, includingPropertiesForKeys: [.fileSizeKey]) {
            for case let fileURL as URL in enumerator {
                do {
                    let resourceValues = try fileURL.resourceValues(forKeys: [.fileSizeKey])
                    totalSize += Int64(resourceValues.fileSize ?? 0)
                } catch {
                    continue
                }
            }
        }

        return totalSize
    }

    /// ファイルタイプ別の容量を分析
    func analyzeStorageByType() -> [FileType: Int64] {
        var storageByType: [FileType: Int64] = [:]

        let enumerator = fileManager.enumerator(
            at: documentsDirectory,
            includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey]
        )

        while let url = enumerator?.nextObject() as? URL {
            if let item = FileItem(url: url), !item.isFolder {
                storageByType[item.type, default: 0] += item.size
            }
        }

        return storageByType
    }
}
