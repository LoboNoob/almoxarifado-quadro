-- Do not create empty profiles for anonymous auto-entry sessions.
-- The employee's actual name is saved on each loans.borrower_name record.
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

-- Do not expose profile rows to automatic anonymous sessions.
drop policy if exists "profiles permanent users only" on public.profiles;
create policy "profiles permanent users only"
on public.profiles
as restrictive
for select
to authenticated
using (
  coalesce((select (auth.jwt()->>'is_anonymous')::boolean), false) = false
);
