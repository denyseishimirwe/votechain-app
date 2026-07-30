# VoteChain — Project Context for Cursor

Paste this whole file into Cursor as a `.md` file in your project root (e.g. `PROJECT_CONTEXT.md`), or paste it directly into a Cursor chat/composer session at the start of your work. It gives Cursor everything it needs to continue exactly where we left off.

---

## 1. What this project is

VoteChain is a mobile voting app for student union elections, built in Flutter with Firebase as the backend. It was designed after real user research (10 student interviews) — the core problems it solves: voters don't trust that their vote was counted, don't know candidates before voting, and worry about duplicate voting. The full research and Figma design doc exists separately; this file only covers the **build phase**.

Tech stack: **Flutter + Firebase (Auth, Firestore)**, state management via **flutter_bloc (Bloc/Cubit)**, Clean Architecture-style folder structure.

## 2. Deadline and scope (important — read this first)

**Deadline: July 30, 2026 — 2 days from when this was written.** Because of this, the team made deliberate scope cuts from the original design. Cursor should build to this reduced scope, not the full original design:

**Cut from scope (do not build these unless explicitly asked later):**
- Real RSA encryption of ballots — using a simple SHA-256 hash instead, via the `crypto` package, as the "receipt" mechanism
- Face verification / biometric login (`local_auth`) — not building this
- QR code voter pass — not building this
- "My Receipts" screen, "Verify Receipt" screen, "Export PDF Report" screen — cut for time
- Multi-step Create Election wizard — simplified into a single flat form instead

**Keep, this is the required end-to-end flow:**
Register (email/password + Google Sign-In) → Log in → See a live election → Vote → Get a receipt (hash) → Admin sees results (simple vote count per candidate, no decryption needed since we're not doing real encryption).

**Report requirement:** the team must document these cuts honestly in a "Known Limitations and Future Work" section of the final report — this is expected and rewarded by the grading rubric, not penalized. Cursor should not try to "sneak in" the cut features later without being asked — the team decided this deliberately under time pressure.

## 3. Team and module ownership

Four people, one module each, following the app's own Information Architecture:

| Person | Module | Branch |
|---|---|---|
| Divine | Auth (Register, Login, Google Sign-In) | `feature/auth` |
| Colombe | Voter (Home/election list, Ballot, Vote submission, Confirmation) | `feature/voter` |
| **Denyse (me)** | **Admin (Dashboard, Create Election, Results)** | **`feature/admin`** |
| Gisa | Auditor (simple read-only vote/election list) + final report | `feature/auditor` |

I am Denyse, working on the **Admin module**, on branch `feature/admin`. This document mostly covers my part in detail; other modules are being built in parallel by teammates on their own branches.

## 4. What's already done (as of this handoff)

### Repo & project setup
- GitHub repo created, all 4 team members added as collaborators
- Flutter project created via `flutter create --org com.votechain --project-name votechain votechain`
- Firebase project created: `votechain-app-3ab0d`, configured for **Android only** (iOS/web/macOS/Windows deliberately skipped — the course rubric gives a zero for web/desktop builds, so Android-only is intentional)
- Firebase Authentication enabled: **Email/Password** and **Google** sign-in methods
- Firestore Database enabled, currently in **test mode** (open read/write) — needs real security rules before final submission
- **Firebase Storage deliberately NOT enabled** (requires the Blaze paid plan even though usage would be free; team wants to avoid adding a card). Candidate/user photos are using empty string placeholders for now (`photoUrl: ''`). If time allows later, the team may add Cloudinary's free tier instead — not done yet, don't build this unless asked.
- `flutterfire configure` has been run, `lib/firebase_options.dart` exists
- `Firebase.initializeApp()` wired into `main.dart` before `runApp()`

### Folder structure (Clean Architecture style)
```
lib/
  core/
    theme/
    constants/
    utils/
    widgets/
    services/         <- shared crypto/hash helper goes here (Colombe is building this)
  data/
    models/            <- Firestore model classes (see section 5)
    repositories/
  presentation/
    auth/       (bloc/ view/ widgets/)   <- Divine's module
    voter/      (bloc/ view/ widgets/)   <- Colombe's module
    admin/      (bloc/ view/ widgets/)   <- my module, most progress here
    auditor/    (bloc/ view/ widgets/)   <- Gisa's module
  main.dart
```

### Dependencies already in `pubspec.yaml`
```yaml
dependencies:
  flutter_bloc: ^8.1.6
  equatable: ^2.0.5
  firebase_core: ^3.6.0
  firebase_auth: ^5.3.1
  cloud_firestore: ^5.4.4
  firebase_storage: ^12.3.4   # added but unused — Storage not enabled yet
  qr_flutter: ^4.1.0           # added but likely unused given scope cuts
  mobile_scanner: ^5.2.3       # added but likely unused given scope cuts
  shared_preferences: ^2.3.2
  local_auth: ^2.3.0           # added but unused given scope cuts (no biometrics)

dev_dependencies:
  bloc_test: ^9.1.7
  mockito: ^5.4.4
  flutter_lints: ^6.0.0
```
Note: several packages were added anticipating the original full scope (QR codes, biometrics) which then got cut for time. Cursor doesn't need to remove them — they're harmless unused dependencies — but shouldn't assume they're actively used in the reduced-scope build.

### Firestore data models — DONE
Located in `lib/data/models/`, plain Dart classes with `toMap()`/`fromMap()`:
- `election_model.dart` — `ElectionModel` (electionId, title, description, startDate, endDate, status: draft/live/closed, ballotType, publicKeyRSA [legacy field, likely unused now], createdByAdminId)
- `candidate_model.dart` — `CandidateModel` (candidateId, electionId, name, photoUrl, manifesto)
- `election_keys_model.dart` — `ElectionKeysModel` (legacy, for the cut RSA feature — likely unused now)
- `vote_model.dart` — `VoteModel` (voteId, electionId, encryptedBallot [now just a hash string], receiptHash, timestamp)
- `audit_log_model.dart` — `AuditLogModel` (logId, electionId, action, actorId, timestamp)

**Actual Firestore collection structure in use:**
- `Users` — documents keyed by Firebase Auth uid, fields include `role` (string: `'voter'` | `'admin'` | `'auditor'`)
- `Elections` — top-level collection, each document has a `Candidates` **subcollection** underneath it
- `Votes` — top-level collection (not yet built — next step)

### Admin module — IN PROGRESS

**Done:**
1. `lib/presentation/admin/view/admin_dashboard_page.dart` — Dashboard screen with a "Create Election" button, wrapped in a `BlocProvider<AdminAccessCubit>`
2. `lib/presentation/admin/bloc/admin_access_cubit.dart` + `admin_access_state.dart` — checks `FirebaseAuth.instance.currentUser`, looks up their `Users/{uid}` doc, checks `role == 'admin'`, emits `AdminAccessGranted` or `AdminAccessDenied`. **Currently correctly showing "not authorized"** since no real login flow exists yet (that's Divine's module) — this is expected, not a bug.
3. `lib/presentation/admin/view/create_election_page.dart` + `lib/presentation/admin/bloc/create_election_cubit.dart` + `create_election_state.dart` — a single flat form (title, description, start/end date pickers, dynamic list of candidate name fields, "Publish Election" button). On submit: writes an `Elections` doc with `status: 'live'` directly (no draft/multi-step), then writes each candidate to the `Candidates` subcollection.
4. Dashboard's "Create Election" button navigates to `CreateElectionPage` via `Navigator.push`.
5. `main.dart` currently points `home:` directly at `AdminDashboardPage()` for testing purposes — **this is temporary**, will eventually need proper routing once Divine's login screen exists (login should be the actual entry point, routing to the right module based on role).
6. Verified working on Android emulator (`sdk gphone16k arm64`, `emulator-5554`) — first build was slow (Gradle first-run) but subsequent runs are normal speed.
7. A manual test `Users` document exists in Firestore for testing admin access (doc ID `test-admin-1`, `role: 'admin'`) — this is not a real authenticated user, just used to inspect the Firestore data model manually.

**Not yet done (next steps for the Admin module):**
1. **Results screen** — after an election is closed, fetch all `Votes` docs where `electionId` matches, count votes per `candidateId` (simple `Map<String, int>` tally, no decryption needed since we're not using real encryption), display as a bar chart or simple list with counts/percentages.
2. **Live Monitor** (optional if time allows) — `StreamBuilder` on `Votes` collection filtered by `electionId`, showing live total vote count.
3. **Delete/Archive** action for unpublished elections (nice-to-have for full CRUD coverage, not essential if time is short).
4. **Firestore security rules** — currently Firestore is wide open (test mode). Before submission, need rules so only `role == 'admin'` can write to `Elections`/`Candidates`, and regular users can't self-assign the `admin` role. This needs coordinating with Divine (Auth) since it touches the `Users` collection too.
5. **Tests** — need at least 1 unit test (suggest testing `CreateElectionCubit`'s validation logic — empty title, no candidates) and 1 widget test (suggest testing that the Create Election form shows a validation-related SnackBar when submitted empty). None written yet for this module.
6. **Remove the hardcoded `home: AdminDashboardPage()`** in `main.dart` once real routing exists (this should route based on login state + role, coordinate with Divine).
7. **Real integration test**: once Divine's Register/Login is live, actually register a real admin-role user and confirm the whole flow works end-to-end (not just the manual Firestore test doc).

## 5. Coding conventions to follow (established so far)

- **State management**: `flutter_bloc` — use `Cubit` for simpler screen state (as done in `AdminAccessCubit`, `CreateElectionCubit`), reserve full `Bloc` (with explicit Events) only if a flow genuinely needs multiple distinct triggering actions.
- **No `setState()`-driven business logic** — `setState()` is only acceptable for pure local UI state (e.g. managing `TextEditingController` lists in `CreateElectionPage`), never for anything touching Firestore/Auth.
- **Firestore/Firebase calls live in Cubit/Bloc classes, never directly in widget/view files.**
- Each screen file lives in `presentation/{module}/view/`, its state management in `presentation/{module}/bloc/`.
- Model classes go in `data/models/`, each with `toMap()` and a `fromMap(id, map)` factory constructor.
- Run `flutter analyze` before committing — should show "No issues found!" (the `mobile_scanner` Swift Package Manager warning is expected/ignorable, it's unrelated to our code).
- Commit messages should be descriptive (e.g. "Add admin access check using AdminAccessCubit"), and commits should happen incrementally, not in one big dump — this is a graded rubric item (Git Collaboration).

## 6. What I need from Cursor going forward

Continue building the Admin module from where this document leaves off — starting with the **Results screen** (see "Not yet done," item 1). Please:
- Follow the existing folder structure and conventions above exactly
- Keep scope reduced per section 2 — do not add back RSA encryption, face verification, QR codes, or biometrics unless I explicitly ask
- Ask me before making architectural changes that would affect other team members' branches (e.g. changing Firestore field names, changing `main.dart` routing)
- Flag clearly if something needs coordination with a teammate's module (e.g. security rules touching `Users` collection, which Divine also writes to)
- Keep in mind this needs to be genuinely finished and demoable by July 30, 2026 — prioritize working, simple, testable code over polish or completeness
