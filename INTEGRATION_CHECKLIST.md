# VoteChain — Integration Checklist

Use this checklist the moment all four feature branches (`feature/auth`, `feature/voter`,
`feature/admin`, `feature/auditor`) are merged into `main`. Work through it in order —
each step depends on the previous one being green.

**Who needs to be present:** at least Denyse (Admin) + one other teammate who can vote.
**Estimated time:** 20–30 minutes if nothing breaks.

---

## Pre-merge prep (do before anyone merges)

- [ ] All four branches pass `flutter analyze` with **No issues found** on their own.
- [ ] `main.dart` has role-based routing wired (coordinate with Divine):
  - Entry point is `LoginPage` (not `AdminDashboardPage`).
  - After login, read `Users/{uid}.role` and route to the correct module.
  - Remove the `// TODO: remove once Auth is merged` bypass in `AdminAccessCubit` and in `main.dart`.
- [ ] `firestore.rules` is pasted into the Firebase Console → Firestore → Rules tab and **published**.
  - Verify in the Rules Playground that a user without `role: 'admin'` cannot write to `Elections`.
- [ ] Confirm Colombe's vote submission writes a `Votes` document with **all** of these fields:
  - `electionId` (string — Firestore doc ID of the election)
  - `candidateId` (string — Firestore doc ID from the `Candidates` subcollection)
  - `voterId` (string — `FirebaseAuth.instance.currentUser!.uid`)
  - `receiptHash` (string — SHA-256 hash from the crypto helper)
  - `encryptedBallot` (string — can be same as receiptHash for the reduced scope)
  - `timestamp` (ISO-8601 string)

---

## Step 1 — Register a real admin user

1. Open the app on the Android emulator (or a physical device).
2. Go through Divine's Register screen. Use a real email, e.g. `admin@votechain.test`.
3. Note the **uid** assigned by Firebase Auth (visible in Firebase Console → Authentication).
4. In Firebase Console → Firestore → `Users` collection:
   - Open the document with that uid.
   - Add (or set) the field `role` = `admin` (type: string).
   - **Do not add the role from the app** — this tests that the security rule blocks self-assignment.
5. Back in the app, log in with those credentials.
6. Confirm the app routes to **Admin Dashboard**, not a "not authorised" screen.

---

## Step 2 — Create a test election

1. On the Admin Dashboard, tap **Create Election**.
2. Fill in:
   - Title: `Integration Test Election`
   - Description: `Test run — can be deleted after.`
   - Start date: today
   - End date: tomorrow
   - Candidates: add at least two names, e.g. `Alice` and `Bob`.
3. Tap **Publish Election**.
4. Confirm the success SnackBar appears and the app navigates back to the Dashboard.
5. Confirm `Integration Test Election` appears in the Dashboard list with status **LIVE**.
6. In Firestore Console: verify the `Elections` document exists and the `Candidates` subcollection has two documents.

---

## Step 3 — Cast a vote (do this as a voter, not the admin)

> Have a teammate (or use a second device/emulator) register as a regular voter.
> Their `Users/{uid}` document should have `role: 'voter'` (or no role field at all).

1. Log in as the voter on the second device.
2. Navigate to Colombe's Voter module → Home → see `Integration Test Election` listed.
3. Tap the election → go to the Ballot screen.
4. Select **Alice** (or Bob) and submit.
5. Confirm the receipt/confirmation screen appears.
6. In Firestore Console: verify a new document appears in the `Votes` collection with:
   - `electionId` matching the test election
   - `candidateId` matching Alice's doc ID in the `Candidates` subcollection
   - `voterId` matching the voter's uid

---

## Step 4 — Confirm results appear in the Admin module

1. Back on the admin device, open the Dashboard.
2. Tap **Integration Test Election**.
3. Confirm:
   - [ ] The Results screen opens.
   - [ ] Alice shows **1 vote**, Bob shows **0 votes**.
   - [ ] The progress bar for Alice shows **100%**.
   - [ ] The status banner reads **Election is LIVE**.
   - [ ] The **Close Election** button is visible.
4. Tap the refresh icon (top-right) — counts should stay correct.
5. Cast a second vote for Bob from another voter account (repeat Step 3 with a third account,
   or ask another teammate). Refresh — confirm Bob now shows 1 vote and Alice 1 vote (50%/50%).

---

## Step 5 — Close the election

1. On the Admin Results screen, tap **Close Election**.
2. Confirm the confirmation dialog appears.
3. Tap **Close**.
4. Confirm:
   - [ ] Status banner changes to **Election is CLOSED**.
   - [ ] The **Close Election** button disappears.
   - [ ] Dashboard card for this election now shows the **CLOSED** chip (grey).
5. In Firestore Console: verify the election document's `status` field is now `'closed'`.
6. On the voter device: attempt to submit another vote for the same election.
   - Expected: Colombe's module should block this (because `status == 'closed'`).
   - If it doesn't yet, note it as a known limitation.

---

## Step 6 — Auditor read-only check (Gisa's module)

1. Log in as a user with `role: 'auditor'`.
2. Open Gisa's Auditor module — confirm elections and vote counts are visible (read-only).
3. Confirm the auditor cannot create or modify any election.

---

## Step 7 — Security rules smoke-test

Run these checks in the **Firebase Console → Firestore → Rules Playground**:

| Scenario | Expected result |
|---|---|
| Unauthenticated user reads `Elections` | ❌ Denied |
| Authenticated voter reads `Elections` | ✅ Allowed |
| Authenticated voter writes to `Elections` | ❌ Denied |
| Authenticated admin writes to `Elections` | ✅ Allowed |
| Authenticated voter creates a `Votes` doc | ✅ Allowed |
| Authenticated voter reads another voter's `Votes` doc (get) | ❌ Denied |
| Admin lists `Votes` (query by electionId) | ✅ Allowed |
| Any user updates their own `Users` doc without changing `role` | ✅ Allowed |
| Any user sets `role: 'admin'` on their own `Users` doc | ❌ Denied |

---

## Known limitations to document in the report

- No real RSA encryption — `encryptedBallot` is a SHA-256 hash (deliberate scope cut).
- No face verification / biometrics (scope cut).
- No QR voter pass (scope cut).
- No "My Receipts", "Verify Receipt", or "Export PDF Report" screens (scope cut).
- Firebase Storage not enabled — `photoUrl` is an empty string for all candidates.
- Election closing does not yet prevent new votes at the Firestore rules level —
  Colombe's Voter module must check `status` client-side, or a Cloud Function
  would be needed for a hard server-side block (out of scope for this deadline).

---

*Last updated: July 29, 2026 — Denyse (Admin module)*
