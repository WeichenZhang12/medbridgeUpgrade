# MedBridge — *Discharge meds, made clear*

A tool to streamline medication reconciliation after hospital discharge.
Patients scan their discharge papers and their pill bottles; MedBridge tells
them, one bottle at a time, whether to **continue, change, stop, start, hold**
— and flags duplicates and anything not on the plan for the care team.

Carle Illinois College of Medicine × Gies College of Business capstone.

> ⚠️ **Synthetic data only.** Nothing in this repository or any environment
> built from it may contain real patient data. MedBridge displays the
> clinician's plan and routes questions; it does not direct therapy. See the
> pilot gate in [`implementation.md`](implementation.md) (B12) before any real use.

**→ [Feature guide: what works today](FEATURES.md) · [Test-run guide](docs/TEST_RUN.md)**

## Try it

| Where | How |
|---|---|
| **GitHub Codespaces** (runs everything) | [![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/anshuljoshi07/medbridge) → wait for setup (~10 min the first time) → run `tool/dev.sh` → open forwarded port **8100** (patient app) or **8200** (dashboard) |
| **On your Mac** | Install Flutter (stable) and `dart pub global activate serverpod_cli`, then run `tool/dev.sh` → patient app <http://localhost:8100>, care-team dashboard <http://localhost:8200> |
| **GitHub Pages — browser demo** (nothing to install) | Patient app <https://anshuljoshi07.github.io/medbridge/>, dashboard <https://anshuljoshi07.github.io/medbridge/dashboard/>. Built from branch `pages-demo`: no server, an in-browser stand-in ([`packages/med_demo_server`](medbridge/packages/med_demo_server)) answers every call with the same seed data, in your browser's storage. Code `123456` for every account; **Reset demo data** on the sign-in screen starts over. Works on phones. **Scan → Scan a photo of the label** reads a real bottle photo on the device (Tesseract.js; the photo is never uploaded) |

No Docker is needed: the server uses Serverpod's embedded PostgreSQL in
development. `tool/dev.sh` creates local secrets, seeds the test data, starts
the server on `:8080`, the patient app on `:8100` and the dashboard on `:8200`.

## Test logins

In **development** every account signs in with the same one-time code:

### OTP code: `123456`

| Email | Role | What you'll see |
|---|---|---|
| `rdoe@medbridge.test` | Patient — **R. Doe, 78** | Full B10 scenario: plan with 5 changes, 7 bottles already scanned (3 red results, 4 auto-questions). |
| `jsmith@medbridge.test` | Patient — **J. Smith, 71** | A second plan (incl. warfarin, high-risk). No care team yet — link one with the invite codes below. |
| `caregiver@medbridge.test` | Caregiver | Linked to R. Doe: read-only view of plan, results, schedule and questions. |
| `pharmacist@medbridge.test` | Pharmacist | Linked to R. Doe. Dashboard: verify/edit plans, review flags, answer questions. |
| `clinician@medbridge.test` | Clinician | Linked to R. Doe. Dashboard: read + answer only. |
| `pcp@medbridge.test` | PCP | Linked to R. Doe. Dashboard: read-only summary + answer. |
| `admin@medbridge.test` | Admin | Creates clinician accounts (`dart run bin/admin.dart`). |

Any other email (e.g. `you@medbridge.test`) also works with `123456` and
creates a fresh account — onboarding then asks if you're a patient or a
caregiver.

> Staging/production never use the fixed code: they send random codes by email.

## Test invite codes

Invites are **patient-initiated** and **single-use**.

| Code | Role | Links to | Accept with |
|---|---|---|---|
| `CARE2345` | Caregiver | J. Smith | Any new account → onboarding "I help someone" → enter code |
| `RDCG2345` | Caregiver | R. Doe | Any new account → "I help someone" → enter code |
| `PHRM2345` | Pharmacist | J. Smith | `pharmacist@medbridge.test` → Care team → enter code |
| `DCTR2345` | Clinician | J. Smith | `clinician@medbridge.test` → Care team → enter code |
| `PCPD2345` | PCP | J. Smith | `pcp@medbridge.test` → Care team → enter code |

Clinical codes only work for an account with the matching role (clinician
accounts are created by an admin, never self-served).

Used them up? Make them pending again:

```bash
cd medbridge/medbridge_server
dart run bin/seed.dart --reset-invites     # stop the server first
```

Patients can also create new codes in the app: **Care team → Invite**.

## Walkthrough (R. Doe)

1. Sign in as `rdoe@medbridge.test`, code `123456`; finish onboarding.
2. **Today** shows the *Needs attention* card, next dose and reminders
   (losartan, metoprolol, atorvastatin — never the stopped or held meds).
3. **Scan → Scan bottle** → pick a sample bottle (the browser build has no
   camera; you can also type label text). Expected results:

   | Bottle | Result |
   |---|---|
   | lisinopril 10 mg | **Stop** (red) |
   | losartan 50 mg | **New** |
   | metoprolol succinate ER 50 mg | **Changed** — old strength, don't use (red) |
   | atorvastatin 40 mg | **Continue** |
   | metformin 500 mg | look-alike choice → **Hold** |
   | benazepril 20 mg (not on papers) | **Duplicate** of losartan (red) |
   | omeprazole 20 mg (not on papers) | **Unknown** — not on plan |

4. **Questions** has auto-added questions; **Share with my doctor** makes the PDF.
5. **Scan → Scan discharge papers → Use the sample papers** to re-run plan capture.

## What's in the repo

```
implementation.md           the spec (Part A) and build plan (Part B)
docs/progress.md            build log, decisions, what's left
tool/dev.sh                 one command to run everything
medbridge/
  packages/med_core/        pure Dart: NDC, sig parser, AVS/label parsers,
                            reconciliation rules (A8.2) + safety checks
    rules/*.json            versioned rule files (placeholder rows marked "test": true)
  packages/med_ui/          design system: themes, Atkinson Hyperlegible, EN/ES, widgets
  medbridge_server/         Serverpod API, models, alerts, seed + admin CLI
  medbridge_client/         generated client (do not edit)
  medbridge_flutter/        patient + caregiver app (Chrome today; iOS/Android later)
  medbridge_dashboard/      clinician dashboard (Flutter web)
```

## Tests

```bash
tool/test_all.sh      # every suite + analyzer: 1,558 tests
```

| Suite | Tests | Covers |
|---|---|---|
| `packages/med_core` | 1,470 | rules, parsers, safety checks, B10 scenario |
| `packages/med_ui` | 48 | contrast, layouts at 200% text, tap targets |
| `medbridge_server` | 16 | B10 end to end, authorization, audit log, alerts |
| `medbridge_flutter` | 5 | patient-app smoke tests |
| `medbridge_dashboard` | 19 | dashboard flows with a fake server |

## Dashboard walkthrough (pharmacist)

1. Open <http://localhost:8200>, sign in as `pharmacist@medbridge.test`, code `123456`.
2. **Patients:** R. Doe is first, with **3 red · 1 amber** and 4 open questions.
3. Open R. Doe → **Verify plan:** each discharge-paper line next to what MedBridge read. Edit an item (pencil), then **Verify** (or press **V**). **J** / **K** move between patients.
4. **Flagged scans:** **Mark reviewed** with a note.
5. **Questions:** **Answer** one, then sign in to the patient app as `rdoe@medbridge.test`. The answer is there.
6. Sign in as `clinician@medbridge.test` to compare: read and answer only, no Verify or edit.

## Status

Done (demo): core rules and parsers, server, design system, patient web app,
clinician dashboard. Not yet: phone camera/OCR, reminders/push, eval tooling,
CI, hosting. Accounts and sign-offs still needed (Firebase, Google OAuth,
SMTP, rule-list licensing, pharmacist and translator review) are listed in
[`docs/progress.md`](docs/progress.md).
