-- Final RLS/Auth behavior for auto-entry sessions.
-- Anonymous Auth users use the authenticated database role.
-- Their real-world identity is recorded in loans.borrower_name.

-- Do not create empty profiles for anonymous sessions.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
begin
  if coalesce(new.is_anonymous, false) then
    return new;
  end if;

  insert into public.profiles (id, full_name)
  values (
    new.id,
    coalesce(
      nullif(btrim(new.raw_user_meta_data ->> 'full_name'), ''),
      nullif(split_part(coalesce(new.email, ''), '@', 1), ''),
      'Usuário'
    )
  )
  on conflict (id) do nothing;

  return new;
end;
$function$;

-- Only permanent users can read profiles.
drop policy if exists "profiles permanent users only" on public.profiles;
drop policy if exists "profile read self or admin" on public.profiles;
create policy "profile read self or admin"
on public.profiles
for select
to authenticated
using (
  coalesce((select (auth.jwt()->>'is_anonymous')::boolean), false) = false
  and (
    id = (select auth.uid())
    or (select private.is_admin())
  )
);

-- Anonymous Auth users can create only a simple tool (name only).
-- Permanent administrators can still create full tool records.
drop policy if exists "tools admin insert" on public.tools;
drop policy if exists "tools quick insert by authenticated" on public.tools;
drop policy if exists "tools admin or quick insert" on public.tools;
create policy "tools admin or quick insert"
on public.tools
for insert
to authenticated
with check (
  (select private.is_admin())
  or (
    name is not null
    and length(btrim(name)) between 2 and 160
    and code is null
    and model is null
    and status = 'Disponível'
    and is_loaned = false
  )
);
