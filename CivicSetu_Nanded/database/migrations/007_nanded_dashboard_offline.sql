-- CivicSetu Nanded upgrade: profile fields, complaint idempotency and operational metadata.
-- Safe to run repeatedly; existing complaint/user data is preserved.
ALTER TABLE public.users ADD COLUMN IF NOT EXISTS email TEXT;
ALTER TABLE public.users ADD COLUMN IF NOT EXISTS address TEXT;
ALTER TABLE public.users ADD COLUMN IF NOT EXISTS gender TEXT;
ALTER TABLE public.users ADD COLUMN IF NOT EXISTS district TEXT DEFAULT 'Nanded';
ALTER TABLE public.users ADD COLUMN IF NOT EXISTS pincode TEXT;
ALTER TABLE public.users ADD COLUMN IF NOT EXISTS auth_user_id UUID;
CREATE UNIQUE INDEX IF NOT EXISTS uq_users_email_ci ON public.users (LOWER(email)) WHERE email IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS uq_users_auth_user_id ON public.users (auth_user_id) WHERE auth_user_id IS NOT NULL;

ALTER TABLE public.tickets ADD COLUMN IF NOT EXISTS request_key TEXT;
ALTER TABLE public.tickets ADD COLUMN IF NOT EXISTS location_label TEXT;
ALTER TABLE public.tickets ADD COLUMN IF NOT EXISTS photo_storage_paths JSONB NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE public.tickets ADD COLUMN IF NOT EXISTS category TEXT;
ALTER TABLE public.tickets ADD COLUMN IF NOT EXISTS ward_number SMALLINT;
CREATE UNIQUE INDEX IF NOT EXISTS uq_tickets_reporter_request_key
  ON public.tickets (reporter_user_id, request_key)
  WHERE request_key IS NOT NULL AND reporter_user_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_tickets_gps_gin ON public.tickets USING GIN (gps);
CREATE INDEX IF NOT EXISTS idx_tickets_department_status ON public.tickets (department, status);

CREATE TABLE IF NOT EXISTS public.officer_assignments (
  id BIGSERIAL PRIMARY KEY,
  ticket_id TEXT NOT NULL REFERENCES public.tickets(id) ON DELETE CASCADE,
  officer_user_id INTEGER REFERENCES public.users(id) ON DELETE SET NULL,
  officer_name TEXT NOT NULL,
  assigned_by INTEGER REFERENCES public.users(id) ON DELETE SET NULL,
  assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  due_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  notes TEXT,
  active BOOLEAN NOT NULL DEFAULT TRUE
);
CREATE INDEX IF NOT EXISTS idx_officer_assignments_active ON public.officer_assignments(officer_user_id, active, due_at);

CREATE TABLE IF NOT EXISTS public.complaint_photos (
  id BIGSERIAL PRIMARY KEY,
  ticket_id TEXT NOT NULL REFERENCES public.tickets(id) ON DELETE CASCADE,
  uploader_user_id INTEGER REFERENCES public.users(id) ON DELETE SET NULL,
  storage_bucket TEXT NOT NULL DEFAULT 'complaint-evidence',
  storage_path TEXT NOT NULL,
  photo_kind TEXT NOT NULL DEFAULT 'report',
  gps_lat DOUBLE PRECISION,
  gps_lng DOUBLE PRECISION,
  captured_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_complaint_photos_ticket ON public.complaint_photos(ticket_id, created_at);

CREATE TABLE IF NOT EXISTS public.offline_sync_log (
  id BIGSERIAL PRIMARY KEY,
  user_id INTEGER REFERENCES public.users(id) ON DELETE SET NULL,
  client_draft_id TEXT NOT NULL,
  ticket_id TEXT REFERENCES public.tickets(id) ON DELETE SET NULL,
  synced_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, client_draft_id)
);
