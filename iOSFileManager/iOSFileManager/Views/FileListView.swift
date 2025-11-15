//
//  FileListView.swift
//  iOSFileManager
//
//  Created by Claude
//  Copyright © 2025 iOSFileManager. All rights reserved.
//

import SwiftUI
import QuickLook

struct FileListView: View {
    @EnvironmentObject var fileManager: FileManagerService
    @StateObject private var viewModel = FileListViewModel()
    @State private var selectedFileURL: URL?
    @State private var showingQuickLook = false

    var body: some View {
        NavigationStack {
            ZStack {
                if fileManager.isLoading {
                    ProgressView("読み込み中...")
                } else if isSearching && fileManager.searchResults.isEmpty {
                    searchEmptyStateView
                } else if !isSearching && fileManager.files.isEmpty {
                    emptyStateView
                } else {
                    fileListContent
                }
            }
            .navigationTitle(currentDirectoryName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if !isRootDirectory {
                        Button(action: { fileManager.navigateToParent() }) {
                            Image(systemName: "chevron.left")
                            Text("戻る")
                        }
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack {
                        // 表示モード切り替えボタン
                        Button(action: toggleDisplayMode) {
                            Image(systemName: viewModel.displayMode == .list ? "square.grid.2x2" : "list.bullet")
                        }

                        // ソートボタン
                        Menu {
                            ForEach(SortOrder.allCases, id: \.self) { order in
                                Button(action: { viewModel.sortOrder = order }) {
                                    HStack {
                                        Text(order.rawValue)
                                        if viewModel.sortOrder == order {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            Image(systemName: "arrow.up.arrow.down")
                        }

                        // 選択モードボタン
                        Button(action: toggleSelectionMode) {
                            Image(systemName: viewModel.isSelectionMode ? "checkmark.circle.fill" : "checkmark.circle")
                        }
                    }
                }

                ToolbarItem(placement: .bottomBar) {
                    if viewModel.isSelectionMode {
                        selectionToolbar
                    } else {
                        normalToolbar
                    }
                }
            }
            .searchable(text: $viewModel.searchQuery, prompt: "ファイルを検索")
            .onChange(of: viewModel.searchQuery) { oldValue, newValue in
                if !newValue.isEmpty {
                    fileManager.search(query: newValue)
                } else {
                    fileManager.searchResults = []
                }
            }
            .sheet(isPresented: $showingQuickLook) {
                if let url = selectedFileURL {
                    QuickLookView(url: url)
                }
            }
            .alert("新しいフォルダ", isPresented: $viewModel.showingNewFolderAlert) {
                TextField("フォルダ名", text: $viewModel.newItemName)
                Button("キャンセル", role: .cancel) {
                    viewModel.newItemName = ""
                }
                Button("作成") {
                    viewModel.createNewFolder()
                }
            }
            .alert("新しいファイル", isPresented: $viewModel.showingNewFileAlert) {
                TextField("ファイル名", text: $viewModel.newItemName)
                Button("キャンセル", role: .cancel) {
                    viewModel.newItemName = ""
                }
                Button("作成") {
                    viewModel.createNewFile()
                }
            }
            .alert("名前を変更", isPresented: $viewModel.showingRenameAlert) {
                TextField("新しい名前", text: $viewModel.newItemName)
                Button("キャンセル", role: .cancel) {
                    viewModel.newItemName = ""
                    viewModel.itemToRename = nil
                }
                Button("変更") {
                    viewModel.renameItem()
                }
            }
            .alert("削除の確認", isPresented: $viewModel.showingDeleteAlert) {
                Button("キャンセル", role: .cancel) {
                    viewModel.itemsToDelete = []
                }
                Button("削除", role: .destructive) {
                    viewModel.deleteItems()
                }
            } message: {
                Text("\(viewModel.itemsToDelete.count)個のアイテムを削除しますか?")
            }
        }
    }

    // MARK: - Subviews

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "folder.badge.plus")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("ファイルがありません")
                .font(.title2)
                .foregroundColor(.gray)
            Text("新しいファイルまたはフォルダを作成してください")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }

    private var searchEmptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("検索結果なし")
                .font(.title2)
                .foregroundColor(.gray)
            Text("「\(viewModel.searchQuery)」に一致するファイルが見つかりませんでした")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
    }

    private var fileListContent: some View {
        Group {
            if viewModel.displayMode == .list {
                listView
            } else {
                gridView
            }
        }
    }

    private var listView: some View {
        List(viewModel.sortedFiles) { file in
            FileRowView(
                file: file,
                isSelected: viewModel.isSelected(file),
                isSelectionMode: viewModel.isSelectionMode
            ) {
                handleFileTap(file)
            } onLongPress: {
                handleFileLongPress(file)
            }
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                Button(role: .destructive) {
                    viewModel.itemsToDelete = [file]
                    viewModel.showingDeleteAlert = true
                } label: {
                    Label("削除", systemImage: "trash")
                }

                Button {
                    viewModel.itemToRename = file
                    viewModel.newItemName = file.name
                    viewModel.showingRenameAlert = true
                } label: {
                    Label("名前変更", systemImage: "pencil")
                }
                .tint(.blue)
            }
            .swipeActions(edge: .leading) {
                Button {
                    fileManager.toggleFavorite(item: file)
                } label: {
                    Label("お気に入り", systemImage: "star.fill")
                }
                .tint(.yellow)
            }
        }
    }

    private var gridView: some View {
        ScrollView {
            LazyVGrid(columns: [
                GridItem(.adaptive(minimum: 100), spacing: 16)
            ], spacing: 16) {
                ForEach(viewModel.sortedFiles) { file in
                    FileGridItemView(
                        file: file,
                        isSelected: viewModel.isSelected(file),
                        isSelectionMode: viewModel.isSelectionMode
                    ) {
                        handleFileTap(file)
                    } onLongPress: {
                        handleFileLongPress(file)
                    }
                }
            }
            .padding()
        }
    }

    private var selectionToolbar: some View {
        HStack {
            Button("すべて選択") {
                viewModel.toggleSelectAll()
            }

            Spacer()

            Button("削除", role: .destructive) {
                viewModel.deleteSelectedItems()
            }
            .disabled(viewModel.selectedItems.isEmpty)
        }
    }

    private var normalToolbar: some View {
        HStack {
            Menu {
                Button(action: { viewModel.showingNewFolderAlert = true }) {
                    Label("新しいフォルダ", systemImage: "folder.badge.plus")
                }

                Button(action: { viewModel.showingNewFileAlert = true }) {
                    Label("新しいファイル", systemImage: "doc.badge.plus")
                }
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
            }

            Spacer()

            Text("\(fileManager.files.count)個のアイテム")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    // MARK: - Computed Properties

    private var currentDirectoryName: String {
        fileManager.currentDirectory.lastPathComponent
    }

    private var isRootDirectory: Bool {
        fileManager.currentDirectory.path == FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.path
    }

    private var isSearching: Bool {
        !viewModel.searchQuery.isEmpty
    }

    // MARK: - Actions

    private func toggleDisplayMode() {
        viewModel.displayMode = viewModel.displayMode == .list ? .grid : .list
    }

    private func toggleSelectionMode() {
        if viewModel.isSelectionMode {
            viewModel.clearSelection()
        } else {
            // 選択モードを開始（何もしない）
        }
    }

    private func handleFileTap(_ file: FileItem) {
        if viewModel.isSelectionMode {
            viewModel.toggleSelection(file)
        } else if file.isFolder {
            fileManager.navigateTo(directory: URL(fileURLWithPath: file.path))
        } else {
            fileManager.addToRecentFiles(item: file)
            selectedFileURL = URL(fileURLWithPath: file.path)
            showingQuickLook = true
        }
    }

    private func handleFileLongPress(_ file: FileItem) {
        if !viewModel.isSelectionMode {
            viewModel.toggleSelection(file)
        }
    }
}

#Preview {
    FileListView()
        .environmentObject(FileManagerService.shared)
}
