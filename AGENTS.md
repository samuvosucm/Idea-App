# Project guidance

## App

This repository contains an iPhone task app for capturing tasks, assigning them to dates, setting reminders, and repeating tasks daily. The intended feel is cute, calm, clean, and minimalist, using familiar iOS patterns.

## Stack and platform

- Native iOS app built with Swift and SwiftUI.
- Minimum deployment target: iOS 17.
- SwiftData stores tasks and person folders locally on the device.
- UserNotifications schedules local reminders; reminders should work without a server or internet connection and require notification permission.
- No backend or account system is currently part of the app.

## Project layout

- `NotesBloom.xcodeproj/` is the Xcode project. Open it in Xcode to build and run the app.
- `NotesBloom/App/` contains the app entry point and tab navigation.
- `NotesBloom/Features/People/`, `Features/Tasks/`, `Features/Habits/`, and `Features/More/` contain code for their respective tabs.
- `NotesBloom/Shared/` contains shared UI such as task rows, list layout, and theme colors.
- `README.md` contains concise setup and usage notes.
- Keep app source files in their feature or shared folders; keep project-level documentation at the repository root.

## Existing code

- `App/NotesBloomApp.swift` configures SwiftData; `App/NotesHomeView.swift` provides the Habits, Tasks, People, and blank More tabs.
- `Features/Tasks/Note.swift` defines persisted tasks; `NoteEditorView.swift` creates and edits one-time tasks and daily habits.
- `Features/Habits/HabitsView.swift` lists daily recurring tasks; `Features/Tasks/TasksView.swift` lists one-time tasks for today; `Features/More/MoreView.swift` is the blank fourth tab.
- `Features/People/` contains person folders. Each person has an ID, name, birthday, and Friend/Family tag; the folder screen is intended to expand with more person-related information later.
- `Shared/TaskListView.swift` contains shared list layout and add-task presentation; `Shared/TaskRow.swift` contains the reusable task row; `Shared/AppTheme.swift` defines shared colors.

## Change guidance

- Prefer native SwiftUI controls and platform conventions. Keep the visual design warm and restrained.
- Keep tasks stored locally. Do not add a server, analytics, or account requirements without an explicit product decision.
- When changing persisted model fields, consider existing on-device data and SwiftData migration behavior.
- Keep notification identifiers stable for a task, and remove or replace pending notifications when a reminder is changed or cleared.
- Daily tasks track completion separately for each calendar day; a daily reminder uses a repeating local notification at the chosen time.
- Request notification permission only when the user enables a reminder.
- Preserve the project’s Xcode file references when moving or adding Swift files.
- Do not commit personal Xcode workspace state under `NotesBloom.xcodeproj/**/xcuserdata/`.

## Running

Open `NotesBloom.xcodeproj` in Xcode, select an iPhone simulator or a connected iPhone, and run the `NotesBloom` scheme. A physical-device build needs signing configured with the developer’s Apple Account.
