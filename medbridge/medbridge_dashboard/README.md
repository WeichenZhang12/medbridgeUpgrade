# MedBridge dashboard (care teams)

Flutter web dashboard for pharmacists, clinicians and PCPs (spec F10, step B8).
Synthetic data only.

## What it does

| View | Who | What |
|---|---|---|
| **Patients** | all clinical roles | Linked patients only, red-first, with red / amber counts shown as icon + text. Search by name. |
| **Patient → Verify plan** | pharmacist edits; others read | Each discharge-paper source line next to what MedBridge read. Low-confidence items are outlined amber. Pharmacists can edit an item's plan action, strength, directions and hold note, then **Verify** the plan. |
| **Patient → Summary** | all clinical roles | Plan, scanned bottles with their result, and questions (read-only, plus Answer / Mark reviewed). |
| **Flagged scans** | all clinical roles | Red and amber results across patients, red first. **Mark reviewed** with a note. |
| **Questions** | all clinical roles | Every question from linked patients, open first. **Answer** shows up in the patient app. |

- Keys on a patient: **J** / **K** next / previous patient, **V** verify.
- Row-density toggle and sign-out in the top bar.
- Signs out after **15 minutes** without a click or key press.
- Narrow windows get a bottom navigation bar instead of the side rail.
- The server enforces every rule: role checks, linked patients only, and an audit-log row for each patient view.

**Why the medicine name can't be edited:** the stored ingredients, RxCUI and drug classes describe the original drug. Renaming it would make reconciliation silently compare against the wrong medicine. To change the medicine itself, the patient rescans their papers. When a pharmacist changes the strength, the stored exact-product code (SCD) is cleared, so later scans are compared on strength and form.

## Run

```bash
tool/dev.sh          # from the repo root: server + patient app + dashboard at http://localhost:8200
```

Sign in as `pharmacist@medbridge.test` (or `clinician@` / `pcp@`) with code `123456` (development only).

## Test

```bash
flutter analyze --fatal-infos && flutter test    # 19 tests, fake repository, no server needed
```
