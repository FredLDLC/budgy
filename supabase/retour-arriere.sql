-- Revenir à la situation d'avant (base ouverte), avec la version v1.18.0 de Budgy.
drop policy if exists membres_lire on public.budgy_ops;
drop policy if exists membres_ajouter on public.budgy_ops;
drop policy if exists membres_modifier on public.budgy_ops;
drop policy if exists membres_lire on public.budgy_photos;
drop policy if exists membres_ajouter on public.budgy_photos;
drop policy if exists membres_modifier on public.budgy_photos;
grant all on table public.budgy_ops, public.budgy_photos, public.budgy_users to anon, authenticated;
create policy "allow all" on public.budgy_ops for all using (true) with check (true);
create policy "allow all" on public.budgy_photos for all using (true) with check (true);
create policy "allow all" on public.budgy_users for all using (true) with check (true);
