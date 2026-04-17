//
//  NoteDetailView.swift
//  NotesApp
//
//  Created by Захар Литвинчук on 17.04.2026.
//

import SwiftUI

struct NoteDetailView: View {
    let note: Note
    @State private var isShowingEditor = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(note.title)
                    .font(.largeTitle.bold())
                    .accessibilityIdentifier("note-detail-title")

                HStack {
                    Label(
                        "Создано: \(note.createdAt.formatted(date: .abbreviated, time: .shortened))",
                        systemImage: "calendar.badge.plus"
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                if note.createdAt != note.updatedAt {
                    HStack {
                        Label(
                            "Изменено: \(note.updatedAt.formatted(date: .abbreviated, time: .shortened))",
                            systemImage: "pencil"
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                }

                Divider()

                if note.body.isEmpty {
                    Text("Нет текста")
                        .foregroundStyle(.secondary)
                        .italic()
                } else {
                    Text(note.body)
                        .font(.body)
                        .accessibilityIdentifier("note-detail-body")
                }

                Spacer()
            }
            .padding()
        }
        .navigationTitle(note.title.isEmpty ? "Заметка" : note.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Изменить") {
                    isShowingEditor = true
                }
                .accessibilityIdentifier("edit-note-button")
            }
        }
        .sheet(isPresented: $isShowingEditor) {
            NoteEditorView(mode: .edit(note))
        }
    }
}
