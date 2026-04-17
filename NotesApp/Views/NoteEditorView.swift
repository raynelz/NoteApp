//
//  NoteEditorView.swift
//  NotesApp
//
//  Created by Захар Литвинчук on 17.04.2026.
//

import SwiftUI

struct NoteEditorView: View {
    enum Mode {
        case create
        case edit(Note)
    }

    @Environment(NotesViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    let mode: Mode

    @State private var title: String = ""
    @State private var noteBody: String = ""

    private var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Заголовок") {
                    TextField("Введите заголовок", text: $title)
                        .accessibilityIdentifier("note-title-field")
                }
                Section("Текст") {
                    TextEditor(text: $noteBody)
                        .frame(minHeight: 150)
                        .accessibilityIdentifier("note-body-field")
                }
            }
            .navigationTitle(isEditing ? "Редактировать" : "Новая заметка")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        save()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                    .accessibilityIdentifier("save-button")
                }
            }
            .onAppear {
                if case .edit(let note) = mode {
                    title = note.title
                    noteBody = note.body
                }
            }
        }
    }

    private func save() {
        switch mode {
        case .create:
            viewModel.addNote(title: title.trimmingCharacters(in: .whitespaces), body: noteBody)
        case .edit(let note):
            viewModel.updateNote(note, title: title.trimmingCharacters(in: .whitespaces), body: noteBody)
        }
        dismiss()
    }
}
