-- Revenir à l'enregistrement « en un seul bloc » (version v1.21.4 de Budgy), sans perdre les saisies faites depuis.
drop trigger if exists budgy_ops_fige on public.budgy_ops;
update public.budgy_ops
   set data = (select coalesce(jsonb_agg(data order by ordre), '[]'::jsonb) from public.budgy_operations where deleted_at is null)
 where id='ops';
-- Les tables budgy_operations, budgy_historique et budgy_sauvegarde restent en place (aucune donnée supprimée).
