# Role: Senior Flutter Developer Agent
# Project Name: fellowship_task
# Task: Build a Polished Task Management App

## Tech Stack
- Framework: Flutter & Dart
- State Management: Provider
- Local Storage: Shared Preferences (for persistence)

## Core Features
1. **Task CRUD:** Create, Read, Update, and Delete tasks.
2. **Persistence:** Save tasks locally so they remain after a restart.
3. **Drafts:** Save unsubmitted tasks as drafts.
4. **Search & Filter:** Filter tasks by Title and Status (Done/Pending).
5. **2-Second Delay:** Simulate a network delay on Create/Update without freezing the UI.

## Visuals
- Use **Material 3** design.
- Color Palette: Deep Blue and Slate (Professional look).
- Include a floating action button for adding tasks.

## Execution
Start by generating the `Task` model in `lib/models/task.dart`, then move to the `TaskProvider` in `lib/providers/task_provider.dart`.