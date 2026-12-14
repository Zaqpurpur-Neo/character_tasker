# Character Draw Tracker - My Plan

A Flutter Android app to keep a list of characters I want to draw, where they come from, and whether I already drew them. Everything is stored locally with hive_ce. No internet, no account.

---

## 1. The main idea (read this when I feel lost)

- I add characters I want to draw. Every character has an image so I can recognize them.
- Every character belongs to a category (Genshin, Hololive, My OC, etc).
- Every category has a type (Games, Anime, V-Tuber, Original Character).
- I can only work on ONE character at a time.
- When I press Start, a timer begins. No deadline, because deadlines never worked for me.
- When I finish, I press Done. If I give up for now, I press Cancel.
- A history page shows what I created/edited/deleted and what I started/finished/cancelled.

---

## 2. Rules I decided (do not break these)

1. Only one character can be in "progress" at any time.
2. To start another one, the current one must be Done or Cancelled first.
3. The Start button on other characters is disabled while one is in progress.
4. No target date. Only a timer.
5. The timer is NOT running in the background. I save the time I pressed Start, and the screen calculates `now - startedAt` whenever it shows.
6. Every character needs an image. For original characters I add the image myself.
7. No duplicate characters (see section 5).
8. Pressing Start always shows a confirm dialog.

---

## 3. Data models

I stopped saving the whole Category inside the Character. I save only the id and look it up. Reason: if I rename a category later, every character would still hold the old copy.

### CategoryType

```dart
class CategoryType {
  final String id;
  final String name;        // "Games", "Anime", ...
  final bool isDefault;     // true for the 4 starting ones
}
```

Default values (created on first app launch):
Games, V-Tuber, Original Character, Anime

I can add or rename my own types later.

### Category

```dart
class Category {
  final String id;
  final String name;
  final String categoryTypeId;
  final String? imagePath;        // small round icon
  final String? bannerImagePath;  // big banner on top
  final DateTime createdAt;
}
```

### Character

```dart
enum CharacterState { todo, progress, done }

class Character {
  final String id;
  final String name;
  final String categoryId;
  final String imagePath;            // required
  final String description;          // note, can be empty
  final CharacterState state;
  final DateTime createdAt;
  final DateTime updatedAt;

  // timer stuff
  final DateTime? startedAt;         // only filled when state == progress
  final int totalWorkedSeconds;      // time from earlier sessions
  final DateTime? completedAt;       // filled when done
}
```

How the timer works:
- Start: set `startedAt = now`, state = progress.
- While showing: elapsed = `totalWorkedSeconds + (now - startedAt)`.
- Cancel: add `(now - startedAt)` into `totalWorkedSeconds`, set `startedAt = null`, state = todo. (So the time I already spent is not lost. If I want cancel to reset the time to zero, just skip the adding.)
- Done: same adding, set `completedAt = now`, state = done.
- Undone: state = todo, `completedAt = null`. Keep totalWorkedSeconds.

### HistoryEvent

One model for everything on the history page.

```dart
enum HistoryType {
  created, edited, deleted,       // "manage" section
  started, done, undone, cancelled // "work" section
}

enum TargetKind { character, category, categoryType }

class HistoryEvent {
  final String id;
  final HistoryType type;
  final TargetKind targetKind;
  final String targetId;
  final String targetName;   // snapshot of the name at that time
  final DateTime timestamp;
}
```

Why `targetName` is saved: after I delete a character, the history still has to show its name. The history entry cannot look it up anymore.

The two history sections on the page are the same list, just filtered by type:
- Section "Changes": created, edited, deleted
- Section "Work": started, done, undone, cancelled

### Settings (small box)

Stores `activeCharacterId` (the one in progress, or null). Also good for later settings. This makes "what am I working on" a fast lookup. Still double check by state when the app opens, in case something went wrong.

---

## 4. State rules (all in one place)

Allowed changes:

- todo -> progress (Start, only if nothing else is in progress)
- progress -> todo (Cancel)
- progress -> done (Done)
- done -> todo (Undone)

Not allowed: todo -> done directly, done -> progress directly.

I write this logic ONCE inside the repository/service class, not in the screens. The screens only call `startCharacter(id)`, `cancelCharacter(id)`, `finishCharacter(id)`, `undoCharacter(id)`. The repository checks the rules, saves the character, saves the history event.

---

## 5. Duplicate check

Two different problems, two different solutions:

- Unique id: generate with the `uuid` package. Never type it by hand.
- Duplicate character: before saving, check if another character exists in the SAME category with the same name after trim and lowercase. If yes, show an error "This character already exists in this category".

Same idea for categories (same name + same type) and category types (same name).

Same character name in different categories is fine (example: two characters named "Rem" from different series).

---

## 6. Delete rules

Decided (simple version):

- Delete a character: ok. Delete its image file too. Add a "deleted" history event.
- Delete a category that still has characters: BLOCKED. Show "Move or delete the characters first".
- Delete a category type that still has categories: BLOCKED, same message.
- Delete the character that is currently in progress: ask extra confirm, then clear `activeCharacterId`.

I can change this later to "delete everything inside" if the blocking feels annoying.

---

## 7. Images

- Pick with `image_picker`.
- Do NOT store the image in Hive. Copy the file into the app folder (`path_provider` -> documents directory -> `images/`) with a uuid file name.
- Store only the path in Hive.
- When I replace an image or delete the item, delete the old file.
- Maybe compress/resize on pick (`imageQuality` and `maxWidth` options in image_picker) so storage does not explode.

---

## 8. Pages and navigation

Bottom navigation has 4 tabs (5 is too crowded). Category Type is moved out of the nav, because I will rarely open it. It lives inside the Categories page as a "Manage types" button.

### Tabs (with bottom nav)

1. Home
   - Top: "Currently working" card. Shows character image, name, and the live timer. If nothing is in progress, show a card like "Not working on anything right now".
   - Tapping the card opens that character's detail page.
   - Below: list of 5 or 10 latest characters, and a "See more" button that goes to the Characters tab.
2. Characters
   - Full list, search bar, filter (category, category type, state, date).
   - Floating button: add character.
   - Each row has a triple dot menu: Start, Edit, Delete.
3. Categories
   - List or grid of categories. Search. Filter by category type.
   - Floating button: add category.
   - Button for "Manage types" opens the Category Type page.
4. History
   - Two sections: "Changes" and "Work". Each shows the latest few.
   - "View more" on each section opens a full page for that section only (like YouTube).

### Pages without bottom nav (open on top)

- Character detail: big image, category, description, state, timer/total time, Edit icon, Delete icon, Start button (disabled when another one is in progress; becomes Cancel/Done when this one is in progress).
- Character create/edit: name, category picker, image (required), description.
- Category detail: Twitter-profile look. Banner on top, round icon overlapping the banner, name, type. Under it the list of characters in this category. Edit and delete icons.
- Category create/edit: name, type picker, icon, banner.
- Category Type page: simple todo-like list. Floating button to add, tap to rename, swipe or menu to delete. Search if the list grows.
- History "view more" pages (one for Changes, one for Work).

Routing: use `go_router` with a ShellRoute. The shell holds the bottom nav and the 4 tabs. Detail/create pages are outside the shell, so the nav disappears there.

---

## 9. The Start dialog

When pressing Start on any character:

1. Dialog: "Start working on [Name]?" with Cancel and Start.
2. On Start: repository checks no other character is in progress, sets state, sets `startedAt`, saves history event "started".
3. Home card updates automatically.

For Cancel and Done, also show a confirm dialog (an accidental tap should not end the timer).

---

## 10. Code structure

```
lib/
  main.dart
  app/
    router.dart
    theme.dart
  data/
    models/
      category_type.dart
      category.dart
      character.dart
      history_event.dart
    repositories/
      category_type_repository.dart
      category_repository.dart
      character_repository.dart
      history_repository.dart
    services/
      image_service.dart       // pick, copy, delete image files
      hive_setup.dart          // open boxes, register adapters, seed defaults
  features/
    home/
    characters/
    categories/
    category_types/
    history/
  shared/
    widgets/                   // character card, empty state, confirm dialog, timer text
    utils/                     // format duration, normalize name
```

Rule: screens never touch Hive directly. They talk to repositories only. If Hive becomes painful later, I only rewrite the repositories.

---

## 11. Packages

- hive_ce, hive_ce_flutter (storage)
- hive_ce_generator, build_runner (dev, generates adapters)
- uuid (ids)
- image_picker (choose image)
- path_provider (app folder)
- go_router (navigation)
- provider or riverpod (state; pick one and stick with it)
- intl (date formatting)

---

## 12. Build order (do one phase at a time)

### Phase 1 - Foundation and basic CRUD
- [ ] Create the project, add packages
- [ ] Models + Hive adapters
- [ ] hive_setup: open boxes, seed default category types on first launch
- [ ] image_service
- [ ] Repositories for category type, category, character
- [ ] Router with 4 tabs and empty pages
- [ ] Category type page (add, rename, delete)
- [ ] Category create/edit/delete + list
- [ ] Character create/edit/delete + list + detail page
- [ ] Duplicate checks and delete rules

Goal: I can add characters with images and see them. No timer yet.

### Phase 2 - Start / Done / Cancel and the timer
- [ ] State logic in the character repository
- [ ] activeCharacterId in settings box
- [ ] Start button + confirm dialogs
- [ ] "Currently working" card on Home
- [ ] Live timer text (updates every second only while the screen is visible)
- [ ] Disable Start on other characters while one is active

### Phase 3 - Search and filter
- [ ] Search by name
- [ ] Filter by category, category type, state, date
- [ ] Sort (newest, name)
- [ ] Search on categories page

### Phase 4 - History
- [ ] HistoryEvent model + repository
- [ ] Add history calls inside the repositories (not in the screens)
- [ ] History tab with two sections
- [ ] "View more" pages

### Phase 5 - Polish
- [ ] Twitter-style category profile (banner + icon overlap)
- [ ] Empty states ("No characters yet, tap + to add")
- [ ] Export/import backup (JSON + images zip)
- [ ] Dark mode
- [ ] Maybe: stats (how many drawn, total time)

---

## 13. Things I still need to decide

- Cancel keeps the time already spent, or resets it? (Currently: keeps)
- Should a "done" character be able to get the artwork image attached next to the reference image?
- Should the Home list show only todo characters, or all?
- What does the Home list show first: newest, or random "what should I draw?" pick? (A random picker button could be fun.)
- Tags (like "cute", "armor") later?

---

## 14. Reminders for myself

- Do not store images in Hive.
- Do not store whole objects inside other objects, store ids.
- Do not put rules in the UI, put them in repositories.
- Do not build everything at once. Finish phase 1 first.
- If something feels too hard, make it smaller, not skip it.
