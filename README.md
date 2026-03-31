# ⏳ 2 sec Scheduler (Flado AI Assignment)

"Because productivity shouldn't be rushed. It should take exactly 2 seconds."
## 🚀 Track Selection
**Track:** The Mobile Specialist (Frontend)
**Core Focus:** High-bar UI/UX, typography, color schemes, and rigorous state management using local persistence.

## ✨ Key Features & Implemented Logic

* **Local Persistence:** Data strictly persists across app restarts using `shared_preferences`.
* **Simulated Network Latency:** All Task Creations, Updates, and Deletions feature a mandatory 2-second delay. The UI displays a non-blocking loading state, and double-tap submissions are strictly prevented.
* **Complex Data Model:** Tasks include Title, Description, Due Date, Status (To-Do, In Progress, Done), Recurrence (None, Daily, Weekly), and Blocked By dependencies.
* **Dependency UI (Blocked Tasks):** If Task B is blocked by Task A, Task B is visually greyed out and interaction is disabled until Task A is marked as "Done".
* **Recurring Task Engine:** When a recurring task is marked as "Done", the app automatically duplicates the task and pushes the Due Date forward to the next cycle.
* **Smart Drafts:** Unsaved text in the "Add Task" modal is cached locally. If the user accidentally closes the modal or minimizes the app, their draft is restored upon reopening.
* **Search & Filter:** Real-time text search by Title, combined with a dropdown filter by Status.

## 🛠️ Technical Stack
* **Framework:** Flutter & Dart
* **State Management:** `provider` (ChangeNotifier)
* **Local Database/Storage:** `shared_preferences`
* **Theme:** Material 3 (Deep Blue & Slate Palette)

## 💻 Step-by-Step Setup Instructions

Follow these steps to run the application locally on your machine.

**Prerequisites:**
Ensure you have the [Flutter SDK](https://flutter.dev/docs/get-started/install) installed and added to your system path.

1. **Clone the repository:**
   ```bash
   git clone <your-repository-url>
   cd flutter_application_1