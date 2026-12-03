-- Enable automatic guest entry, borrower name validation and live cross-device sync.
-- Anonymous Auth users use the authenticated Postgres role and carry is_anonymous=true.

drop policy if exists "loans read own or admin" on public.loans;
create policy "loans read own or admin"
on public.loans
for select
to authenticated
using (
  (
    (select (auth.jwt()->>'is_anonymous') = 'true')
    and (
      back_at is null
      or back_at >= now() - interval '2 minutes'
    )
  )
  or person_id = (select auth.uid())
  or (select private.is_admin())
);

drop policy if exists "loans insert self" on public.loans;
create policy "loans insert self"
on public.loans
for insert
to authenticated
with check (
  nullif(btrim(coalesce(borrower_name, '')), '') is not null
  and exists (
    select 1 from public.tools t
    where t.id = loans.tool_id
      and t.status = 'Disponível'
      and t.is_loaned = false
  )
  and (
    person_id = (select auth.uid())
    or (
      person_id is null
      and (
        (select (auth.jwt()->>'is_anonymous') = 'true')
        or (select private.is_admin())
      )
    )
  )
);

drop policy if exists "loans return self or admin" on public.loans;
create policy "loans return self or admin"
on public.loans
for update
to authenticated
using (
  (
    (select (auth.jwt()->>'is_anonymous') = 'true')
    and back_at is null
  )
  or person_id = (select auth.uid())
  or (select private.is_admin())
)
with check (
  (
    (select (auth.jwt()->>'is_anonymous') = 'true')
    and back_at is not null
  )
  or person_id = (select auth.uid())
  or (select private.is_admin())
);

revoke update on table public.loans from authenticated;
grant update (back_at, receiver, backnote) on table public.loans to authenticated;

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'tools'
  ) then
    alter publication supabase_realtime add table public.tools;
  end if;

  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'loans'
  ) then
    alter publication supabase_realtime add table public.loans;
  end if;
end
$$;
