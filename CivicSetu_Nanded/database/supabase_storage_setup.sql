-- Run in the Supabase SQL Editor after enabling Supabase Storage.
-- Complaint image payloads remain backward-compatible in tickets.proofs JSONB.
-- This private bucket and metadata table support moving large evidence files to Storage.
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('complaint-evidence', 'complaint-evidence', false, 10485760,
        ARRAY['image/jpeg','image/png','image/webp'])
ON CONFLICT (id) DO UPDATE SET public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

DROP POLICY IF EXISTS "citizens upload evidence to own folder" ON storage.objects;
CREATE POLICY "citizens upload evidence to own folder"
ON storage.objects FOR INSERT TO authenticated
WITH CHECK (bucket_id = 'complaint-evidence' AND (storage.foldername(name))[1] = auth.uid()::text);

DROP POLICY IF EXISTS "users read own complaint evidence" ON storage.objects;
CREATE POLICY "users read own complaint evidence"
ON storage.objects FOR SELECT TO authenticated
USING (bucket_id = 'complaint-evidence' AND (storage.foldername(name))[1] = auth.uid()::text);
