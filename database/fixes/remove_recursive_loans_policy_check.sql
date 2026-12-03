-- Supabase database fix for:
-- infinite recursion detected in policy for relation "loans"
--
-- Cause:
-- The INSERT policy on public.loans queried public.loans from inside
-- its own WITH CHECK expression. PostgreSQL recursively evaluated RLS.
--
-- Safe duplicate protection:
-- The database already has this partial unique index:
--   loans_one_open_per_tool ON public.loans(tool_id) WHERE back_at IS NULL
-- It enforces at most one open loan per tool without an RLS self-query.

drop policy if exists "loans insert self" on public.loans;

create policy "loans insert self"
on public.loans
for insert
to authenticated
with check (
  exists (
    select 1
    from public.tools t
    where t.id = loans.tool_id
      and t.status = 'Disponível'
      and t.is_loaned = false
  )
  and (
    loans.person_id = (select auth.uid())
    or (
      loans.person_id is null
      and nullif(btrim(coalesce(loans.borrower_name, '')), '') is not null
      and (select private.is_admin())
    )
  )
);
