-- OM ENTERPRISES product image storage setup
-- Run this after supabase/schema.sql in the Supabase SQL Editor.
-- The browser uploads with the signed-in user's public anon key; RLS enforces admin-only writes.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('product-images', 'product-images', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=true, file_size_limit=5242880, allowed_mime_types=array['image/jpeg','image/png','image/webp'];

drop policy if exists "Public can view OM product images" on storage.objects;
create policy "Public can view OM product images"
on storage.objects for select
using (bucket_id = 'product-images');

drop policy if exists "OM admins upload product images" on storage.objects;
create policy "OM admins upload product images"
on storage.objects for insert to authenticated
with check (bucket_id = 'product-images' and public.is_om_admin());

drop policy if exists "OM admins update product images" on storage.objects;
create policy "OM admins update product images"
on storage.objects for update to authenticated
using (bucket_id = 'product-images' and public.is_om_admin())
with check (bucket_id = 'product-images' and public.is_om_admin());

drop policy if exists "OM admins delete product images" on storage.objects;
create policy "OM admins delete product images"
on storage.objects for delete to authenticated
using (bucket_id = 'product-images' and public.is_om_admin());

-- Never add a service_role key to frontend files. Assign the admin role only through
-- Supabase Dashboard / trusted server-side tooling, not through customer signup.
