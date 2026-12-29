-- Essai du script partage.sql : a lancer entre « begin; » et « rollback; ». Il se termine volontairement par une erreur qui affiche les résultats.
do $essai$
declare
  u1 uuid; u2 uuid; r jsonb := '{}'; o record; a jsonb; b jsonb; v1 jsonb; v2 jsonb; x jsonb; n int; msg text;
begin
  select auth_id into u1 from public.budgy_members where approved and auth_id is not null order by created_at, id limit 1;
  select auth_id into u2 from public.budgy_members where approved and auth_id is not null and auth_id<>u1 order by created_at, id limit 1;
  select count(*) into n from public.budgy_operations;
  r := r || jsonb_build_object('reprises', n, 'attendues', (select jsonb_array_length(data) from public.budgy_ops where id='ops'));
  r := r || jsonb_build_object('operations_differentes', (
    select count(*) from public.budgy_ops t cross join lateral jsonb_array_elements(t.data) o1
    join public.budgy_operations n1 on n1.id=o1->>'id'
    where t.id='ops' and (o1 - 'products') || jsonb_build_object('products', coalesce(o1->'products','[]'::jsonb))
      is distinct from (n1.data - 'products') || jsonb_build_object('products', coalesce((select jsonb_agg(p - '_id' order by i) from jsonb_array_elements(n1.data->'products') with ordinality e(p,i)),'[]'::jsonb))));
  select data into a from public.budgy_operations where jsonb_array_length(data->'products')>=2 limit 1;
  perform set_config('request.jwt.claims', json_build_object('sub',u1,'role','authenticated')::text, true);
  v1 := jsonb_set(jsonb_set(a,'{marque}','"ESSAI-U1"'), '{products}', (a->'products') - 1);
  perform public.budgy_save_op(a->>'id', a, v1);
  perform set_config('request.jwt.claims', json_build_object('sub',u2,'role','authenticated')::text, true);
  v2 := jsonb_set(jsonb_set(a,'{notes}','"ESSAI-U2"'), '{products}', (a->'products') || '[{"_id":"essai-n","sku":"NOUVEAU"}]'::jsonb);
  x := public.budgy_save_op(a->>'id', a, v2)->'data';
  r := r || jsonb_build_object(
    'marque_u1_gardee', x->>'marque'='ESSAI-U1', 'note_u2_gardee', x->>'notes'='ESSAI-U2',
    'ligne_supprimee_u1', not exists(select 1 from jsonb_array_elements(x->'products') p where p->>'_id'=a->'products'->1->>'_id'),
    'ligne_ajoutee_u2', exists(select 1 from jsonb_array_elements(x->'products') p where p->>'_id'='essai-n'),
    'nb_lignes_ok', jsonb_array_length(x->'products') = jsonb_array_length(a->'products'));
  perform public.budgy_save_op('OP-ESSAI', null, '{"id":"OP-ESSAI","marque":"X","products":[]}');
  perform public.budgy_delete_op('OP-ESSAI');
  r := r || jsonb_build_object('supprimee_non_recreee',
    public.budgy_save_op('OP-ESSAI', '{"id":"OP-ESSAI","marque":"X","products":[]}', '{"id":"OP-ESSAI","marque":"Y","products":[]}')->'supprimee');
  r := r || jsonb_build_object('versions_gardees', (select count(*) from public.budgy_historique));
  begin
    perform set_config('request.jwt.claims', json_build_object('sub',gen_random_uuid(),'role','authenticated')::text, true);
    perform public.budgy_save_op('OP-ESSAI2', null, '{"id":"OP-ESSAI2"}'); msg := 'ACCEPTÉ (anormal)';
  exception when others then msg := sqlerrm; end;
  r := r || jsonb_build_object('inconnu', msg);
  begin update public.budgy_ops set data=data where id='ops'; msg := 'ACCEPTÉ (anormal)';
  exception when others then msg := sqlerrm; end;
  r := r || jsonb_build_object('ancienne_page', msg,
    'anonyme_peut_ecrire', has_function_privilege('anon','public.budgy_save_op(text,jsonb,jsonb)','execute'),
    'anonyme_peut_lire', has_table_privilege('anon','public.budgy_operations','select'),
    'ecriture_directe', has_table_privilege('authenticated','public.budgy_operations','update'),
    'membre_peut_enregistrer', has_function_privilege('authenticated','public.budgy_save_op(text,jsonb,jsonb)','execute'));
  raise exception 'RESULTATS %', r;
end $essai$;
