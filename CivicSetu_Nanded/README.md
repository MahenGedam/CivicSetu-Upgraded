# CivicSetu — Nanded civic complaint platform

This package upgrades the supplied CivicSetu project while retaining its existing Node/Express + Supabase PostgreSQL architecture, citizen complaint flow, audit ledger, notification polling, and Render deployment configuration.

## Included upgrades

- Nanded city identity, 20 supplied wards/locality groups, Nanded-centered map coordinates and sample labels.
- Three-stage signup page (`frontend/register.html`) styled from the supplied reference screenshots. It collects name, email, gender, address, district, ward/locality and pincode. The final step uses Supabase email OTP verification; it does **not** store a reusable password.
- Citizen login asks for name and email only. Officer and Municipal Commissioner sign-in remain staff-ID/passcode based. The legacy internal `senior` role is retained in the database for backward compatibility and is labelled Municipal Commissioner in the interface.
- The 15 complaint categories requested are available in the complaint form.
- Offline complaint drafts are saved in the browser on the current device and can be reopened later for submission.
- Complaint submission uses a request idempotency key plus a short-window same-citizen/same-ward/same-summary check to reduce accidental duplicate IDs after double-clicks or retries.
- Photo evidence continues to be retained in the existing `tickets.proofs` JSONB field. A private Supabase Storage bucket setup script and photo metadata table are included for a future object-storage migration.
- When a citizen has explicitly granted location permission using the existing location control, the camera photo is stamped with the coordinates. Camera access itself does not grant GPS permission.
- Separate officer and Municipal Commissioner dashboards provide complaint worklists, search/status filters, KPI counts, charts, deadline indicators and CSV export. Officer view filters by assigned officer name.
- The Accountability shortcut was removed from the main page; its standalone page and backend remain in the package.

## Important deployment notes

**The existing live Render website is not changed by creating this ZIP.** To publish these updates, you must later commit the extracted files to your GitHub repository and deploy them through Render.

Before deploying, back up the Supabase database. The new migration is additive and designed to preserve existing records.

## Windows / VS Code setup

1. Extract this ZIP and open the extracted folder in VS Code.
2. Open a terminal and run:

   ```powershell
   cd backend
   npm install
   copy .env.example .env
   ```

3. Put your existing Supabase Session Pooler connection string in `backend/.env` as `DATABASE_URL`. Keep all secret values in `.env` or Render environment variables only.
4. In `frontend/js/supabase-config.js`, set the Supabase project URL and public publishable/anon key. Never put a service-role key in browser code.
5. Run the additive schema and migrations:

   ```powershell
   npm run migrate
   ```

6. Start the app:

   ```powershell
   npm start
   ```

7. Open `http://localhost:3000`. Test `/api/health` and create a test citizen account at `/register.html`.

## Supabase migrations and storage

`npm run migrate` runs `database/schema.sql` and all ordered files in `database/migrations/`, including `007_nanded_dashboard_offline.sql`.

The existing app stores image evidence in the database as JSONB photo payloads for compatibility. To prepare the optional private Storage bucket, run `database/supabase_storage_setup.sql` in the Supabase SQL Editor. The app does not yet upload evidence objects into that bucket; the metadata schema is included, but the existing JSONB evidence path remains active.

## Render deployment

The existing `render.yaml` continues to use:

- Build: `cd backend && npm install`
- Start: `cd backend && npm start`

Keep `DATABASE_URL`, `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `STAFF_PASSCODES`, `EMPLOYEE_CODE`, `SENIOR_CODE`, `COMMISSIONER_CODE`, and optional `GEMINI_API_KEY` in Render's environment settings. Do not commit `.env`, passcodes, or API keys.

## Role and dashboard access

- Citizen: existing citizen home, complaint creation, tracking, map and notifications.
- Officer: use the Officer login type and then open the Officer Dashboard link.
- Municipal Commissioner: use the Municipal Commissioner login type and then open the Commissioner Dashboard link.

The supplied starter's staff accounts/passcodes are deployment configuration, not real municipal identities. Replace them with credentials issued by the actual organization before public production use.

## Privacy and location

Location is optional. The browser prompts for geolocation only when the citizen chooses the location control. If permission is denied, the complaint can still be submitted with the selected ward. The camera watermark only includes coordinates when GPS was previously granted and captured. Offline drafts are stored in browser local storage on that device; clearing site data removes them.

## Testing

Run:

```powershell
cd backend
npm test
```

The automated test suite may require a configured database for integration cases. Run it against a test database before production deployment.
