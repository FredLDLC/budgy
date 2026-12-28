-- Budgy : la base vérifie elle-même l'identité (Supabase Auth + règles RLS).

create table public.budgy_members (
  id          text primary key,            -- identifiant Budgy (U-…, __ADMIN__)
  auth_id     uuid unique references auth.users(id) on delete set null,
  email       text not null unique,
  first_name  text not null default '',
  last_name   text not null default '',
  name        text not null default '',
  role        text not null default 'user' check (role in ('user','admin')),
  approved    boolean not null default false,
  legacy_hash text,                        -- ancien mot de passe (empreinte), effacé à la première connexion
  tries       int not null default 0,
  last_try    timestamptz,
  created_at  timestamptz not null default now()
);
alter table public.budgy_members enable row level security;   -- aucune règle : pas d'accès direct
revoke all on table public.budgy_members from anon, authenticated;

insert into public.budgy_members (id,email,first_name,last_name,name,role,approved,legacy_hash)
select u->>'id',
       case when u->>'id'='__ADMIN__' then 'budgy-admin@ldlc.com' else lower(trim(u->>'email')) end,
       coalesce(u->>'firstName',''), coalesce(u->>'lastName',''), coalesce(u->>'name',''),
       case when u->>'role'='admin' then 'admin' else 'user' end,
       coalesce((u->>'approved')::boolean,false), u->>'hash'
from public.budgy_users t cross join lateral jsonb_array_elements(t.data) u
where t.id='users';

create function public.budgy_is_member() returns boolean language sql stable security definer set search_path='' as
$$ select exists(select 1 from public.budgy_members where auth_id=auth.uid() and approved) $$;

create function public.budgy_is_admin() returns boolean language sql stable security definer set search_path='' as
$$ select exists(select 1 from public.budgy_members where auth_id=auth.uid() and approved and role='admin') $$;

create function public.budgy_json(m public.budgy_members) returns jsonb language sql stable set search_path='' as
$$ select jsonb_build_object('id',m.id,'firstName',m.first_name,'lastName',m.last_name,'name',m.name,
     'email',case when m.id='__ADMIN__' then 'admin' else m.email end,'role',m.role,'approved',m.approved) $$;

create function public.budgy_me() returns jsonb language sql stable security definer set search_path='' as
$$ select public.budgy_json(m) from public.budgy_members m where m.auth_id=auth.uid() $$;

create function public.budgy_directory() returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
  if not public.budgy_is_member() then raise exception 'Accès refusé.'; end if;
  return coalesce((select jsonb_agg(public.budgy_json(m) order by m.created_at, m.id)
                   from public.budgy_members m where m.approved or public.budgy_is_admin()), '[]'::jsonb);
end $$;

create function public.budgy_email_taken(p_email text) returns boolean language sql stable security definer set search_path='' as
$$ select exists(select 1 from public.budgy_members where email=lower(trim(p_email))) $$;

-- Ancien mot de passe d'un compte pas encore rattaché (10 essais par quart d'heure)
create function public.budgy_legacy_check(p_email text, p_password text) returns boolean language plpgsql security definer set search_path='' as $$
declare m public.budgy_members;
begin
  select * into m from public.budgy_members where email=lower(trim(p_email)) and auth_id is null and legacy_hash is not null for update;
  if not found then return false; end if;
  if m.tries>=10 and m.last_try > now()-interval '15 minutes' then return false; end if;
  if encode(extensions.digest(convert_to(p_password,'UTF8'),'sha256'),'hex') = m.legacy_hash then
    update public.budgy_members set tries=0 where id=m.id;
    return true;
  end if;
  update public.budgy_members set tries = case when last_try > now()-interval '15 minutes' then tries+1 else 1 end, last_try=now() where id=m.id;
  return false;
end $$;

create function public.budgy_claim(p_password text) returns boolean language plpgsql security definer set search_path='' as $$
declare v_email text;
begin
  select lower(email) into v_email from auth.users where id=auth.uid();
  if v_email is null then return false; end if;
  if not public.budgy_legacy_check(v_email, p_password) then return false; end if;
  update public.budgy_members set auth_id=auth.uid(), legacy_hash=null where email=v_email and auth_id is null;
  return true;
end $$;

create function public.budgy_register(p_first text, p_last text) returns boolean language plpgsql security definer set search_path='' as $$
declare v_email text;
begin
  select lower(email) into v_email from auth.users where id=auth.uid();
  if v_email is null or exists(select 1 from public.budgy_members where email=v_email or auth_id=auth.uid()) then return false; end if;
  insert into public.budgy_members(id,auth_id,email,first_name,last_name,name)
  values ('U-'||floor(extract(epoch from clock_timestamp())*1000)::bigint, auth.uid(), v_email,
          left(trim(p_first),80), left(trim(p_last),80), left(trim(p_first)||' '||trim(p_last),160));
  return true;
end $$;

create function public.budgy_set_email(p_id text, p_email text) returns void language plpgsql security definer set search_path='' as $$
declare v text := lower(trim(p_email)); v_uid uuid;
begin
  if v !~ '^[^@ ]+@[^@ ]+[.][^@ ]+$' then raise exception 'Email invalide.'; end if;
  select auth_id into v_uid from public.budgy_members where id=p_id;
  if exists(select 1 from public.budgy_members where email=v and id<>p_id)
     or exists(select 1 from auth.users where lower(email)=v and id is distinct from v_uid) then
    raise exception 'Cet email est déjà utilisé.';
  end if;
  update auth.users set email=v, updated_at=now() where id=v_uid;
  update auth.identities set identity_data=jsonb_set(identity_data,'{email}',to_jsonb(v)) where user_id=v_uid and provider='email';
  update public.budgy_members set email=v where id=p_id;
end $$;

create function public.budgy_update_profile(p_first text, p_last text, p_email text) returns void language plpgsql security definer set search_path='' as $$
declare m public.budgy_members;
begin
  select * into m from public.budgy_members where auth_id=auth.uid() and approved;
  if not found then raise exception 'Accès refusé.'; end if;
  update public.budgy_members set first_name=left(trim(p_first),80), last_name=left(trim(p_last),80),
         name=coalesce(nullif(trim(trim(p_first)||' '||trim(p_last)),''), name) where id=m.id;
  if m.id<>'__ADMIN__' and lower(trim(p_email))<>m.email then perform public.budgy_set_email(m.id, p_email); end if;
end $$;

create function public.budgy_admin_approve(p_id text) returns void language plpgsql security definer set search_path='' as $$
begin
  if not public.budgy_is_admin() then raise exception 'Réservé à l''administrateur.'; end if;
  update public.budgy_members set approved=true where id=p_id;
end $$;

create function public.budgy_admin_delete(p_id text) returns void language plpgsql security definer set search_path='' as $$
declare m public.budgy_members;
begin
  if not public.budgy_is_admin() then raise exception 'Réservé à l''administrateur.'; end if;
  if p_id='__ADMIN__' then raise exception 'Impossible de supprimer l''admin.'; end if;
  select * into m from public.budgy_members where id=p_id;
  if not found then return; end if;
  delete from public.budgy_members where id=p_id;
  delete from auth.users where id=m.auth_id or lower(email)=m.email;
end $$;

create function public.budgy_admin_set_password(p_id text, p_password text) returns void language plpgsql security definer set search_path='' as $$
declare m public.budgy_members; v_uid uuid;
begin
  if not public.budgy_is_admin() then raise exception 'Réservé à l''administrateur.'; end if;
  if length(p_password)<6 then raise exception 'Mot de passe trop court.'; end if;
  select * into m from public.budgy_members where id=p_id;
  if not found then raise exception 'Compte introuvable.'; end if;
  select id into v_uid from auth.users where id=m.auth_id or lower(email)=m.email limit 1;
  if v_uid is null then
    update public.budgy_members set legacy_hash=encode(extensions.digest(convert_to(p_password,'UTF8'),'sha256'),'hex'), tries=0 where id=p_id;
  else
    update auth.users set encrypted_password=extensions.crypt(p_password, extensions.gen_salt('bf')),
           email_confirmed_at=coalesce(email_confirmed_at,now()), updated_at=now() where id=v_uid;
    update public.budgy_members set auth_id=v_uid, legacy_hash=null, tries=0 where id=p_id;
    delete from auth.sessions where user_id=v_uid and v_uid<>auth.uid();
  end if;
end $$;

create function public.budgy_admin_set_email(p_id text, p_email text) returns void language plpgsql security definer set search_path='' as $$
begin
  if not public.budgy_is_admin() then raise exception 'Réservé à l''administrateur.'; end if;
  if p_id='__ADMIN__' then raise exception 'L''email de l''admin ne se modifie pas.'; end if;
  perform public.budgy_set_email(p_id, p_email);
end $$;

revoke execute on function
  public.budgy_is_member(), public.budgy_is_admin(), public.budgy_json(public.budgy_members), public.budgy_me(), public.budgy_directory(),
  public.budgy_email_taken(text), public.budgy_legacy_check(text,text), public.budgy_claim(text), public.budgy_register(text,text),
  public.budgy_set_email(text,text), public.budgy_update_profile(text,text,text), public.budgy_admin_approve(text), public.budgy_admin_delete(text),
  public.budgy_admin_set_password(text,text), public.budgy_admin_set_email(text,text)
from public, anon, authenticated;
grant execute on function public.budgy_email_taken(text), public.budgy_legacy_check(text,text) to anon, authenticated;
grant execute on function
  public.budgy_is_member(), public.budgy_is_admin(), public.budgy_me(), public.budgy_directory(), public.budgy_claim(text),
  public.budgy_register(text,text), public.budgy_update_profile(text,text,text), public.budgy_admin_approve(text), public.budgy_admin_delete(text),
  public.budgy_admin_set_password(text,text), public.budgy_admin_set_email(text,text)
to authenticated;

-- Fermeture des portes : plus rien sans compte approuvé
drop policy "allow all" on public.budgy_ops;
drop policy "allow all" on public.budgy_photos;
drop policy "allow all" on public.budgy_users;   -- ancienne table des comptes : conservée, mais fermée à tous
revoke all on table public.budgy_ops, public.budgy_photos, public.budgy_users from anon;

create policy membres_lire     on public.budgy_ops    for select to authenticated using (public.budgy_is_member());
create policy membres_ajouter  on public.budgy_ops    for insert to authenticated with check (public.budgy_is_member());
create policy membres_modifier on public.budgy_ops    for update to authenticated using (public.budgy_is_member()) with check (public.budgy_is_member());
create policy membres_lire     on public.budgy_photos for select to authenticated using (public.budgy_is_member());
create policy membres_ajouter  on public.budgy_photos for insert to authenticated with check (public.budgy_is_member());
create policy membres_modifier on public.budgy_photos for update to authenticated using (public.budgy_is_member()) with check (public.budgy_is_member());
