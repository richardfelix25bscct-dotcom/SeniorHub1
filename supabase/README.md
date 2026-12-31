# SeniorHub Supabase Setup (PostgreSQL + Auth + RLS)

## Files

- `migrations/20261231000001_seniorhub_schema.sql` — full relational schema, triggers, foreign keys, indexes, and Row Level Security (RLS) policies on **every** table.
- `seed.sql` — idempotent bilingual (`en` / `ta`) seed for the 8 sample schemes, required documents, and application links.

## Tables & Relationships

| Table | Ownership / Relationship | RLS Policy Summary |
|---|---|---|
| `profiles` | `id` → `auth.users(id)` | Owner read/update (role escalation blocked by trigger); active caregiver read |
| `caregiver_links` | `senior_id`, `caregiver_id` → `profiles(id)` | Participants read; senior approves/revokes |
| `schemes` | Public catalog (`id` PK) | Read-only for `anon`/`authenticated` (`is_active = true`); writes restricted to `service_role` |
| `scheme_documents` | `scheme_id` → `schemes(id)` | Read-only for active schemes |
| `scheme_links` | `scheme_id` → `schemes(id)` | Read-only for active schemes |
| `user_favourites` | `(user_id, scheme_id)` → `profiles`, `schemes` | Owner CRUD; active caregiver read |
| `user_document_progress` | `(user_id, doc_key)` → `profiles` | Owner CRUD; active caregiver read |
| `medications`, `dose_logs`, `appointments`, `emergency_contacts` | `user_id` → `profiles(id)` | Owner + active caregiver CRUD |
| `daily_check_ins` | `user_id` → `profiles(id)` | Owner CRUD; active caregiver read |

## Key Security Rules (Never Violate)

1. **Mobile app (`Source-Code/`)**: pass **only** `SUPABASE_URL` and the public `SUPABASE_ANON_KEY` (or publishable key) via `--dart-define`. **Never** embed `service_role`, `SUPABASE_JWT_SECRET`, or database passwords in Dart code or bundled assets.
2. **Backend (`backend/`)**: store `SUPABASE_SERVICE_ROLE_KEY` and `SUPABASE_JWT_SECRET` exclusively in server-side `.env` (gitignored).
3. All user-scoped tables enforce Row Level Security (`auth.uid() = user_id`), so even with the public anon key, users can only access their own records (and linked seniors' records when an active caregiver link exists).

## Apply to Your Supabase Project

1. Open your Supabase Dashboard → **SQL Editor** (or use `supabase db push`).
2. Run `migrations/20261231000001_seniorhub_schema.sql`.
3. Run `seed.sql`.
4. Under **Authentication → Providers**, enable Email/Password sign-in.
5. Copy your Project URL and **anon / publishable** key (never `service_role`) into your local run flags:

```powershell
# Flutter mobile app (public anon key ONLY)
cd Source-Code
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY
```
