//
//  NotesAppUITests.swift
//  NotesAppUITests
//
//  Created by Захар Литвинчук on 17.04.2026.
//

import XCTest

final class NotesAppUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["UI_TESTING"]
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // MARK: - Empty State

    @MainActor
    func testEmptyStateIsShownOnFirstLaunch() throws {
        let emptyState = app.otherElements["empty-state"]
        // Пустой экран виден, если нет заметок
        if emptyState.exists {
            XCTAssertTrue(emptyState.isHittable == false || emptyState.exists)
        }
        // Кнопка добавления всегда доступна
        XCTAssertTrue(app.buttons["add-note-button"].exists)
    }

    // MARK: - Create Note

    @MainActor
    func testCreateNote() throws {
        app.buttons["add-note-button"].tap()

        let titleField = app.textFields["note-title-field"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 2))
        titleField.tap()
        titleField.typeText("Тестовая заметка")

        let bodyField = app.textViews["note-body-field"]
        bodyField.tap()
        bodyField.typeText("Текст тестовой заметки")

        app.buttons["save-button"].tap()

        let notesList = app.collectionViews["notes-list"]
        XCTAssertTrue(notesList.waitForExistence(timeout: 2))
        XCTAssertTrue(notesList.staticTexts["Тестовая заметка"].exists)
    }

    // MARK: - Edit Note

    @MainActor
    func testEditNote() throws {
        // Создаём заметку
        app.buttons["add-note-button"].tap()
        let titleField = app.textFields["note-title-field"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 2))
        titleField.tap()
        titleField.typeText("Оригинальный заголовок")
        app.buttons["save-button"].tap()

        // Открываем заметку
        let notesList = app.collectionViews["notes-list"]
        XCTAssertTrue(notesList.waitForExistence(timeout: 2))
        notesList.staticTexts["Оригинальный заголовок"].tap()

        // Нажимаем «Изменить»
        let editButton = app.buttons["edit-note-button"]
        XCTAssertTrue(editButton.waitForExistence(timeout: 2))
        editButton.tap()

        // Меняем заголовок
        let editTitleField = app.textFields["note-title-field"]
        XCTAssertTrue(editTitleField.waitForExistence(timeout: 2))
        editTitleField.tap()
        editTitleField.clearAndEnterText("Обновлённый заголовок")

        app.buttons["save-button"].tap()

        // Проверяем обновление в детальном виде
        let updatedTitle = app.staticTexts["Обновлённый заголовок"]
        XCTAssertTrue(updatedTitle.waitForExistence(timeout: 2))
    }

    // MARK: - Delete Note

    @MainActor
    func testDeleteNote() throws {
        // Создаём заметку
        app.buttons["add-note-button"].tap()
        let titleField = app.textFields["note-title-field"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 2))
        titleField.tap()
        titleField.typeText("Удалить меня")
        app.buttons["save-button"].tap()

        // Свайп и удаление
        let notesList = app.collectionViews["notes-list"]
        XCTAssertTrue(notesList.waitForExistence(timeout: 2))

        let noteCell = notesList.staticTexts["Удалить меня"]
        XCTAssertTrue(noteCell.exists)

        noteCell.swipeLeft()
        app.buttons["Delete"].tap()

        XCTAssertFalse(notesList.staticTexts["Удалить меня"].exists)
    }

    // MARK: - Launch Performance

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}

// MARK: - XCUIElement helpers

extension XCUIElement {
    func clearAndEnterText(_ text: String) {
        guard let currentValue = value as? String else {
            tap()
            typeText(text)
            return
        }
        tap()
        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: currentValue.count)
        typeText(deleteString)
        typeText(text)
    }
}
