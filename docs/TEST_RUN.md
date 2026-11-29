# MedBridge — test-run guide

How to start the demo, which accounts to use, and what to check. **Synthetic data only**: never type real patient information.

Slides with screenshots of every feature: [MedBridge-feature-tour.pdf](MedBridge-feature-tour.pdf).

## 1. Start everything

```bash
cd ~/medbridge-app
tool/dev.sh
```

| What | Where |
|---|---|
| Patient / caregiver app | <http://localhost:8100> |
| Care-team dashboard | <http://localhost:8200> |
| API server | <http://localhost:8080> (log: `.server.log`) |

The first start takes 1–2 minutes while the apps compile. Press **Ctrl+C** to stop. No Docker is needed: in development the server runs its own database.

## 2. Accounts (code `123456` for every account, development only)

| Email | Who | What's loaded |
|---|---|---|
| `rdoe@medbridge.test` | Patient R. Doe, 78 | 5-item discharge plan, penicillin allergy, 7 bottles scanned (3 red results, 4 auto-questions) |
| `jsmith@medbridge.test` | Patient J. Smith, 71 | A second plan, including warfarin (high-risk); no care team yet |
| `caregiver@medbridge.test` | Caregiver | Linked to R. Doe, read-only |
| `pharmacist@medbridge.test` | Pharmacist | Dashboard: verify / edit plans, review flags, answer questions |
| `clinician@medbridge.test` / `pcp@medbridge.test` | Clinician / PCP | Dashboard: read and answer only |
| `admin@medbridge.test` | Admin | Creates clinician accounts |

Any other `@medbridge.test` email creates a fresh, empty account.

**Invite codes** (each works once): `RDCG2345` caregiver → R. Doe · `CARE2345` caregiver → J. Smith · `PHRM2345` / `DCTR2345` / `PCPD2345` pharmacist / clinician / PCP → J. Smith.

**Reset or add data:**
```bash
cd medbridge/medbridge_server
dart run bin/seed.dart --with-scans          # reload demo data (safe to repeat)
dart run bin/seed.dart --reset-invites       # reuse invite codes (stop the server first)
dart run bin/admin.dart create-clinician nurse@medbridge.test pharmacist
```

## 3. Patient walkthrough (R. Doe), about 10 minutes

1. Sign in at :8100 and finish onboarding: language → role → name and text size → reminders → allergies.
2. **Today:**
   - The "Needs attention" card and the next dose appear.
   - Reminders cover only losartan, metoprolol and atorvastatin.
   - **Taken** → **Undo** works for 5 seconds.
3. **Scan → Scan bottle →** tap each sample bottle and check its result:

   | Sample bottle | Expected |
   |---|---|
   | lisinopril 10 mg | 🔴 Stop: "I've set this bottle aside" tick required |
   | losartan 50 mg | 🔵 New |
   | metoprolol succ ER 50 mg | 🔴 Changed: old strength, don't use |
   | atorvastatin 40 mg | 🟢 Continue |
   | metformin 500 mg | look-alike choice → 🟠 Hold |
   | benazepril 20 mg | 🔴 Duplicate of losartan |
   | omeprazole DR 20 mg | 🟠 Unknown: not on the plan |
   | hydroxyzine 25 mg | look-alike choice: hydrOXYzine vs hydrALAZINE |

4. **My meds:** "X of 5 bottles checked" and the "Pick up from pharmacy" list.
5. **Questions:** auto-added items carry an "Added for you" badge. Add your own, then **Share with my doctor** → PDF.
6. **Care team** (top bar): create or remove an invite. **Settings** (avatar): Español, themes, read-aloud speed. Also try 200% browser zoom: text should wrap, not get cut off.

**Discharge papers:** Scan → Scan discharge papers → *Use the sample papers* → review → **Looks right**.

To test unsupported directions, paste this as a **new** account:
```
START taking these medications
amlodipine 5 mg tablet
Take 1 tab PO daily
prednisone 10 mg tablet
Take 4 tabs daily for 3 days then decrease by 1 tab
CHANGE how you take these medications
alendronate 70 mg tablet
Take 1 tab PO once a week
CONTINUE taking these medications
levothyroxine .5 mg tablet
Take 1/2 tab PO daily
STOP taking these medications
hydrochlorothiazide 25 mg tablet
```
Expected: the taper (prednisone), the weekly dose (alendronate) and the half tablet (levothyroxine) show **"Ask your pharmacist"**. `.5 mg` forces a confirmation.

## 4. Caregiver

Sign in as `caregiver@medbridge.test`. You should see the banner "Viewing R. Doe's medicines" and read-only screens. Add a question; it then appears for R. Doe. A new account with code `CARE2345` links a second patient; tap the banner to switch between them.

## 5. Care-team dashboard (pharmacist), about 5 minutes

1. Sign in at :8200 as `pharmacist@medbridge.test`.
2. **Patients:** R. Doe is first, with **3 red · 2 amber** and 4 open questions. Search filters by name.
3. Open R. Doe → **Verify plan:**
   - Each discharge-paper line sits next to what MedBridge read.
   - Pencil → edit the action, strength or directions. The medicine name is locked on purpose.
   - **Verify**, or press **V**. **J** / **K** move to the next / previous patient.
4. **Summary tab:** plan, scanned bottles with results, and questions.
5. **Flagged scans:** **Mark reviewed** with a note.
6. **Questions:** **Answer** one, then check the R. Doe app's Questions tab.
7. Back in the R. Doe app, My meds shows **"Checked by a pharmacist"**.
8. Compare `clinician@medbridge.test`: no Verify and no edit, but Answer works.
9. Sign in as `rdoe@medbridge.test` on the dashboard: you're told it's for care teams.

The dashboard also signs out after 15 minutes without a click or key press.

## 6. Offline (patient app)

Load a result, stop the server (Ctrl+C in its terminal), then scan another sample bottle. The same result is worked out on the device, with "You're offline…".

## 7. Automated tests

```bash
tool/test_all.sh     # 1,558 tests + every analyzer; prints "All suites green"
```

## Not testable in this demo

- Phone camera, barcode and text recognition (the browser uses samples and typing instead)
- Reminder notifications and push alerts (alerts are created and logged on the server only)
- Google and phone sign-in
- Real email codes
- The encrypted on-device database
- Cookie-based dashboard sign-in
