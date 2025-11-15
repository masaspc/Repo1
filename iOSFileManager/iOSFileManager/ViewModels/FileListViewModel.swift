//
//  FileListViewModel.swift
//  iOSFileManager
//
//  Created by Claude
//  Copyright © 2025 iOSFileManager. All rights reserved.
//

import Foundation
import SwiftUI
import Combine

/// ファイルリストのViewModel
class FileListViewModel: ObservableObject {
    @Published var sortOrder: SortOrder = .nameAscending
    @Published var displayMode: DisplayMode = .list
    @Published var selectedItems: Set<UUID> = []
    @Published var searchQuery: String = ""
    @Published var showingSortOptions = false
    @Published var showingNewFolderAlert = false
    @Published var showingNewFileAlert = false
    @Published var showingRenameAlert = false
    @Published var showingDeleteAlert = false
    @Published var newItemName = ""
    @Published var itemToRename: FileItem?
    @Published var itemsToDelete: [FileItem] = []

    private let fileManager = FileManagerService.shared
    private var cancellables = Set<AnyCancellable>()

    /// ソート済みファイルリスト
    var sortedFiles: [FileItem] {
        let files = searchQuery.isEmpty ? fileManager.files : fileManager.searchResults
        return fileManager.sortFiles(files, by: sortOrder)
    }

    /// 選択モードかどうか
    var isSelectionMode: Bool {
        !selectedItems.isEmpty
    }

    /// アイテムが選択されているかどうか
    func isSelected(_ item: FileItem) -> Bool {
        selectedItems.contains(item.id)
    }

    /// アイテムの選択を切り替え
    func toggleSelection(_ item: FileItem) {
        if selectedItems.contains(item.id) {
            selectedItems.remove(item.id)
        } else {
            selectedItems.insert(item.id)
        }
    }

    /// 全選択を切り替え
    func toggleSelectAll() {
        if selectedItems.count == fileManager.files.count {
            selectedItems.removeAll()
        } else {
            selectedItems = Set(fileManager.files.map { $0.id })
        }
    }

    /// 選択をクリア
    func clearSelection() {
        selectedItems.removeAll()
    }

    /// 新しいフォルダを作成
    func createNewFolder() {
        guard !newItemName.isEmpty else { return }

        do {
            try fileManager.createFolder(name: newItemName)
            newItemName = ""
            showingNewFolderAlert = false
        } catch {
            print("フォルダの作成に失敗しました: \(error)")
        }
    }

    /// 新しいファイルを作成
    func createNewFile() {
        guard !newItemName.isEmpty else { return }

        do {
            try fileManager.createFile(name: newItemName)
            newItemName = ""
            showingNewFileAlert = false
        } catch {
            print("ファイルの作成に失敗しました: \(error)")
        }
    }

    /// アイテムの名前を変更
    func renameItem() {
        guard let item = itemToRename, !newItemName.isEmpty else { return }

        do {
            try fileManager.rename(item: item, newName: newItemName)
            newItemName = ""
            itemToRename = nil
            showingRenameAlert = false
        } catch {
            print("名前の変更に失敗しました: \(error)")
        }
    }

    /// アイテムを削除
    func deleteItems() {
        do {
            try fileManager.delete(items: itemsToDelete)
            itemsToDelete = []
            showingDeleteAlert = false
            clearSelection()
        } catch {
            print("削除に失敗しました: \(error)")
        }
    }

    /// 選択されたアイテムを削除
    func deleteSelectedItems() {
        let items = fileManager.files.filter { selectedItems.contains($0.id) }
        itemsToDelete = items
        showingDeleteAlert = true
    }
}
