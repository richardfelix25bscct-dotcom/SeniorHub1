-- SeniorHub Supabase PostgreSQL Schema, Relationships & Row Level Security (RLS)
-- Apply via Supabase CLI (`supabase db push`) or Supabase SQL Editor.

-- ---------------------------------------------------------------------------
-- 1. Extensions & Utility Triggers
-- ---------------------------------------------------------------------------
create extension if not exists pgcrypto;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = timezone('utc', now());
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- 2. User Profiles (1:1 with auth.users)
-- ---------------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  role text not null default 'senior' check (role in ('senior', 'caregiver')),
  full_name text not null default '',
  preferred_name text not null default '',
  date_of_birth date,
  blood_type text not null default '',
  allergies text not null default '',
  conditions text not null default '',
  primary_physician text not null default '',
  language_code text not null default 'en' check (language_code in ('en', 'ta')),
  theme_mode text not null default 'system' check (theme_mode in ('system', 'light', 'dark')),
  text_scale numeric(3, 2) not null default 1.00 check (text_scale >= 1.00 and text_scale <= 1.50),
  high_contrast boolean not null default false,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

drop trigger if exists trg_profiles_updated_at on public.profiles;
create trigger trg_profiles_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

-- Automatically provision a profile row whenever a user signs up via Supabase Auth.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  requested_role text;
  safe_role text;
  meta_name text;
begin
  requested_role := coalesce(new.raw_user_meta_data ->> 'role', 'senior');
  -- Strictly allow only 'senior' or 'caregiver' from client signup metadata.
  safe_role := case when requested_role = 'caregiver' then 'caregiver' else 'senior' end;
  meta_name := coalesce(new.raw_user_meta_data ->> 'full_name', '');

  insert into public.profiles (id, role, full_name, preferred_name)
  values (
    new.id,
    safe_role,
    meta_name,
    coalesce(nullif(split_part(meta_name, ' ', 1), ''), 'Friend')
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------------
-- 3. Caregiver Pairing Links (Senior <-> Caregiver M:N)
-- ---------------------------------------------------------------------------
create table if not exists public.caregiver_links (
  id uuid primary key default gen_random_uuid(),
  senior_id uuid not null references public.profiles (id) on delete cascade,
  caregiver_id uuid not null references public.profiles (id) on delete cascade,
  status text not null default 'pending' check (status in ('pending', 'active', 'revoked')),
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  constraint caregiver_links_distinct_users check (senior_id <> caregiver_id),
  constraint caregiver_links_unique_pair unique (senior_id, caregiver_id)
);

create index if not exists idx_caregiver_links_caregiver
  on public.caregiver_links (caregiver_id, status);
create index if not exists idx_caregiver_links_senior
  on public.caregiver_links (senior_id, status);

drop trigger if exists trg_caregiver_links_updated_at on public.caregiver_links;
create trigger trg_caregiver_links_updated_at
  before update on public.caregiver_links
  for each row execute function public.set_updated_at();

-- Helper used inside RLS policies without exposing caregiver_links table directly.
create or replace function public.is_active_caregiver(target_senior_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.caregiver_links cl
    where cl.senior_id = target_senior_id
      and cl.caregiver_id = auth.uid()
      and cl.status = 'active'
  );
$$;

-- ---------------------------------------------------------------------------
-- 4. Public Bilingual Government Schemes Catalog
-- ---------------------------------------------------------------------------
create table if not exists public.schemes (
  id text primary key check (id ~ '^[a-z0-9_-]+$'),
  category text not null check (category in ('pension', 'healthcare', 'travel', 'other')),
  min_age integer not null check (min_age >= 0 and min_age <= 120),
  requires_gov_id boolean not null default true,
  requires_low_income boolean not null default false,
  requires_bank_account boolean not null default false,
  requires_local_residency boolean not null default false,
  requires_prescription boolean not null default false,
  requires_utility_holder boolean not null default false,
  title_en text not null,
  title_ta text not null,
  provider_en text not null,
  provider_ta text not null,
  summary_en text not null,
  summary_ta text not null,
  benefits_en text not null,
  benefits_ta text not null,
  eligibility_summary_en text not null,
  eligibility_summary_ta text not null,
  conditions_en jsonb not null default '[]'::jsonb,
  conditions_ta jsonb not null default '[]'::jsonb,
  is_active boolean not null default true,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

create index if not exists idx_schemes_category on public.schemes (category) where is_active;
create index if not exists idx_schemes_min_age on public.schemes (min_age) where is_active;

drop trigger if exists trg_schemes_updated_at on public.schemes;
create trigger trg_schemes_updated_at
  before update on public.schemes
  for each row execute function public.set_updated_at();

create table if not exists public.scheme_documents (
  id uuid primary key default gen_random_uuid(),
  scheme_id text not null references public.schemes (id) on delete cascade,
  doc_key text not null,
  title_en text not null,
  title_ta text not null,
  description_en text not null,
  description_ta text not null,
  sort_order integer not null default 0,
  constraint scheme_documents_unique unique (scheme_id, doc_key)
);

create index if not exists idx_scheme_documents_scheme on public.scheme_documents (scheme_id, sort_order);

create table if not exists public.scheme_links (
  id uuid primary key default gen_random_uuid(),
  scheme_id text not null references public.schemes (id) on delete cascade,
  label_en text not null,
  label_ta text not null,
  url text not null check (url ~ '^https?://'),
  sort_order integer not null default 0,
  constraint scheme_links_unique unique (scheme_id, url)
);

create index if not exists idx_scheme_links_scheme on public.scheme_links (scheme_id, sort_order);

-- ---------------------------------------------------------------------------
-- 5. User Favourites & Document Checklist Progress
-- ---------------------------------------------------------------------------
create table if not exists public.user_favourites (
  user_id uuid not null references public.profiles (id) on delete cascade,
  scheme_id text not null references public.schemes (id) on delete cascade,
  saved_at timestamptz not null default timezone('utc', now()),
  primary key (user_id, scheme_id)
);

create index if not exists idx_user_favourites_scheme on public.user_favourites (scheme_id);

create table if not exists public.user_document_progress (
  user_id uuid not null references public.profiles (id) on delete cascade,
  doc_key text not null,
  is_completed boolean not null default false,
  updated_at timestamptz not null default timezone('utc', now()),
  primary key (user_id, doc_key)
);

drop trigger if exists trg_user_doc_progress_updated_at on public.user_document_progress;
create trigger trg_user_doc_progress_updated_at
  before update on public.user_document_progress
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- 6. Daily Care Entities (Medications, Dose Logs, Appointments, Check-Ins, Contacts)
-- ---------------------------------------------------------------------------
create table if not exists public.medications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  name text not null,
  dosage text not null,
  instructions text not null default '',
  frequency text not null default 'Daily',
  scheduled_times jsonb not null default '["08:00"]'::jsonb,
  remaining_quantity integer not null default 0 check (remaining_quantity >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

create index if not exists idx_medications_user on public.medications (user_id);

drop trigger if exists trg_medications_updated_at on public.medications;
create trigger trg_medications_updated_at
  before update on public.medications
  for each row execute function public.set_updated_at();

create table if not exists public.dose_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  medication_id uuid not null references public.medications (id) on delete cascade,
  date_key text not null check (date_key ~ '^\d{4}-\d{2}-\d{2}$'),
  scheduled_time text not null check (scheduled_time ~ '^\d{2}:\d{2}$'),
  status text not null check (status in ('taken', 'skipped')),
  note text not null default '',
  logged_at timestamptz not null default timezone('utc', now()),
  constraint dose_logs_unique_slot unique (medication_id, date_key, scheduled_time)
);

create index if not exists idx_dose_logs_user_date on public.dose_logs (user_id, date_key);

create table if not exists public.appointments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  title text not null,
  provider_name text not null,
  location text not null default '',
  scheduled_at timestamptz not null,
  notes text not null default '',
  status text not null default 'scheduled' check (status in ('scheduled', 'completed', 'cancelled')),
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

create index if not exists idx_appointments_user_time on public.appointments (user_id, scheduled_at);

drop trigger if exists trg_appointments_updated_at on public.appointments;
create trigger trg_appointments_updated_at
  before update on public.appointments
  for each row execute function public.set_updated_at();

create table if not exists public.daily_check_ins (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  date_key text not null check (date_key ~ '^\d{4}-\d{2}-\d{2}$'),
  mood_level text not null check (mood_level in ('great', 'okay', 'low', 'needHelp')),
  systolic_bp integer check (systolic_bp is null or (systolic_bp >= 50 and systolic_bp <= 300)),
  diastolic_bp integer check (diastolic_bp is null or (diastolic_bp >= 30 and diastolic_bp <= 200)),
  blood_sugar numeric(6, 2) check (blood_sugar is null or blood_sugar > 0),
  weight_kg numeric(5, 2) check (weight_kg is null or weight_kg > 0),
  notes text not null default '',
  created_at timestamptz not null default timezone('utc', now()),
  constraint daily_check_ins_unique_day unique (user_id, date_key)
);

create table if not exists public.emergency_contacts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  name text not null,
  relationship text not null,
  phone_number text not null,
  is_primary boolean not null default false,
  sort_order integer not null default 0,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

create index if not exists idx_emergency_contacts_user on public.emergency_contacts (user_id, sort_order);

drop trigger if exists trg_emergency_contacts_updated_at on public.emergency_contacts;
create trigger trg_emergency_contacts_updated_at
  before update on public.emergency_contacts
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- 7. Row Level Security (RLS) Policies — Enabled on EVERY Table
-- ---------------------------------------------------------------------------
alter table public.profiles enable row level security;
alter table public.caregiver_links enable row level security;
alter table public.schemes enable row level security;
alter table public.scheme_documents enable row level security;
alter table public.scheme_links enable row level security;
alter table public.user_favourites enable row level security;
alter table public.user_document_progress enable row level security;
alter table public.medications enable row level security;
alter table public.dose_logs enable row level security;
alter table public.appointments enable row level security;
alter table public.daily_check_ins enable row level security;
alter table public.emergency_contacts enable row level security;

-- Public catalog: read-only for anon & authenticated; writes restricted to service_role.
drop policy if exists schemes_public_read on public.schemes;
create policy schemes_public_read on public.schemes
  for select to anon, authenticated
  using (is_active = true);

drop policy if exists scheme_documents_public_read on public.scheme_documents;
create policy scheme_documents_public_read on public.scheme_documents
  for select to anon, authenticated
  using (
    exists (
      select 1 from public.schemes s
      where s.id = scheme_documents.scheme_id and s.is_active = true
    )
  );

drop policy if exists scheme_links_public_read on public.scheme_links;
create policy scheme_links_public_read on public.scheme_links
  for select to anon, authenticated
  using (
    exists (
      select 1 from public.schemes s
      where s.id = scheme_links.scheme_id and s.is_active = true
    )
  );

-- Profiles: owner read/update, active linked caregiver read.
drop policy if exists profiles_select_own_or_caregiver on public.profiles;
create policy profiles_select_own_or_caregiver on public.profiles
  for select to authenticated
  using (auth.uid() = id or public.is_active_caregiver(id));

drop policy if exists profiles_update_own on public.profiles;
create policy profiles_update_own on public.profiles
  for update to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Prevent users from self-changing their role after creation via client update.
create or replace function public.prevent_role_escalation()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.role is distinct from old.role and current_setting('request.jwt.claim.role', true) <> 'service_role' then
    raise exception 'Changing profile role is not permitted.';
  end if;
  return new;
end;
$$;

drop trigger if exists trg_profiles_no_role_change on public.profiles;
create trigger trg_profiles_no_role_change
  before update on public.profiles
  for each row execute function public.prevent_role_escalation();

-- Caregiver links: participants can read; senior manages approval/revocation; caregiver can request.
drop policy if exists caregiver_links_select on public.caregiver_links;
create policy caregiver_links_select on public.caregiver_links
  for select to authenticated
  using (auth.uid() = senior_id or auth.uid() = caregiver_id);

drop policy if exists caregiver_links_insert_request on public.caregiver_links;
create policy caregiver_links_insert_request on public.caregiver_links
  for insert to authenticated
  with check (
    (auth.uid() = caregiver_id and status = 'pending')
    or (auth.uid() = senior_id and status in ('pending', 'active'))
  );

drop policy if exists caregiver_links_update_senior on public.caregiver_links;
create policy caregiver_links_update_senior on public.caregiver_links
  for update to authenticated
  using (auth.uid() = senior_id)
  with check (auth.uid() = senior_id);

drop policy if exists caregiver_links_delete_participant on public.caregiver_links;
create policy caregiver_links_delete_participant on public.caregiver_links
  for delete to authenticated
  using (auth.uid() = senior_id or auth.uid() = caregiver_id);

-- User favourites: strict owner CRUD + active caregiver read.
drop policy if exists user_favourites_select on public.user_favourites;
create policy user_favourites_select on public.user_favourites
  for select to authenticated
  using (auth.uid() = user_id or public.is_active_caregiver(user_id));

drop policy if exists user_favourites_insert on public.user_favourites;
create policy user_favourites_insert on public.user_favourites
  for insert to authenticated
  with check (auth.uid() = user_id);

-- Required for idempotent PostgREST upserts (`Prefer: resolution=merge-duplicates`).
drop policy if exists user_favourites_update on public.user_favourites;
create policy user_favourites_update on public.user_favourites
  for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists user_favourites_delete on public.user_favourites;
create policy user_favourites_delete on public.user_favourites
  for delete to authenticated
  using (auth.uid() = user_id);

-- User document checklist progress: strict owner CRUD + active caregiver read.
drop policy if exists user_doc_progress_select on public.user_document_progress;
create policy user_doc_progress_select on public.user_document_progress
  for select to authenticated
  using (auth.uid() = user_id or public.is_active_caregiver(user_id));

drop policy if exists user_doc_progress_insert on public.user_document_progress;
create policy user_doc_progress_insert on public.user_document_progress
  for insert to authenticated
  with check (auth.uid() = user_id);

drop policy if exists user_doc_progress_update on public.user_document_progress;
create policy user_doc_progress_update on public.user_document_progress
  for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists user_doc_progress_delete on public.user_document_progress;
create policy user_doc_progress_delete on public.user_document_progress
  for delete to authenticated
  using (auth.uid() = user_id);

-- Daily care entities: owner full access + active caregiver read (and write for care planning).
drop policy if exists medications_select on public.medications;
create policy medications_select on public.medications
  for select to authenticated
  using (auth.uid() = user_id or public.is_active_caregiver(user_id));

drop policy if exists medications_write on public.medications;
create policy medications_write on public.medications
  for all to authenticated
  using (auth.uid() = user_id or public.is_active_caregiver(user_id))
  with check (auth.uid() = user_id or public.is_active_caregiver(user_id));

drop policy if exists dose_logs_select on public.dose_logs;
create policy dose_logs_select on public.dose_logs
  for select to authenticated
  using (auth.uid() = user_id or public.is_active_caregiver(user_id));

drop policy if exists dose_logs_write on public.dose_logs;
create policy dose_logs_write on public.dose_logs
  for all to authenticated
  using (auth.uid() = user_id or public.is_active_caregiver(user_id))
  with check (auth.uid() = user_id or public.is_active_caregiver(user_id));

drop policy if exists appointments_select on public.appointments;
create policy appointments_select on public.appointments
  for select to authenticated
  using (auth.uid() = user_id or public.is_active_caregiver(user_id));

drop policy if exists appointments_write on public.appointments;
create policy appointments_write on public.appointments
  for all to authenticated
  using (auth.uid() = user_id or public.is_active_caregiver(user_id))
  with check (auth.uid() = user_id or public.is_active_caregiver(user_id));

drop policy if exists daily_check_ins_select on public.daily_check_ins;
create policy daily_check_ins_select on public.daily_check_ins
  for select to authenticated
  using (auth.uid() = user_id or public.is_active_caregiver(user_id));

drop policy if exists daily_check_ins_write on public.daily_check_ins;
create policy daily_check_ins_write on public.daily_check_ins
  for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists emergency_contacts_select on public.emergency_contacts;
create policy emergency_contacts_select on public.emergency_contacts
  for select to authenticated
  using (auth.uid() = user_id or public.is_active_caregiver(user_id));

drop policy if exists emergency_contacts_write on public.emergency_contacts;
create policy emergency_contacts_write on public.emergency_contacts
  for all to authenticated
  using (auth.uid() = user_id or public.is_active_caregiver(user_id))
  with check (auth.uid() = user_id or public.is_active_caregiver(user_id));
