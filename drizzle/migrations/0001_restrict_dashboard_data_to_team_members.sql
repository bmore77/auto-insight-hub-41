create type public.app_role as enum ('admin', 'member');

create table public.user_roles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.app_role not null,
  created_at timestamptz not null default now(),
  unique (user_id, role)
);

grant select on public.user_roles to authenticated;
grant all on public.user_roles to service_role;

alter table public.user_roles enable row level security;

create policy "Users can read their own roles"
  on public.user_roles for select to authenticated
  using (user_id = (select auth.uid()));

create or replace function public.has_role(_user_id uuid, _role public.app_role)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.user_roles
    where user_id = _user_id and role = _role
  )
$$;

revoke all on function public.has_role(uuid, public.app_role) from public, anon;
grant execute on function public.has_role(uuid, public.app_role) to authenticated, service_role;

-- Company email addresses become team members once the address is confirmed.
create or replace function public.grant_team_membership()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.email_confirmed_at is not null
     and lower(new.email) like '%@autocan.ca' then
    begin
      insert into public.user_roles (user_id, role)
      values (new.id, 'member')
      on conflict (user_id, role) do nothing;
    exception when others then
      raise warning 'grant_team_membership failed for %: %', new.id, sqlerrm;
    end;
  end if;
  return new;
end;
$$;

revoke all on function public.grant_team_membership() from public, anon, authenticated;

create trigger grant_team_membership_on_confirm
  after insert or update of email_confirmed_at, email on auth.users
  for each row execute function public.grant_team_membership();

-- Existing confirmed company accounts
insert into public.user_roles (user_id, role)
select id, 'member'::public.app_role from auth.users
where email_confirmed_at is not null and lower(email) like '%@autocan.ca'
on conflict (user_id, role) do nothing;

insert into public.user_roles (user_id, role)
select id, 'admin'::public.app_role from auth.users
where email_confirmed_at is not null and lower(email) like '%@autocan.ca'
order by created_at asc limit 1
on conflict (user_id, role) do nothing;

-- action_plans
drop policy if exists "Authenticated users can read action plans" on public.action_plans;
drop policy if exists "Authenticated users can create action plans" on public.action_plans;
drop policy if exists "Authenticated users can update action plans" on public.action_plans;
drop policy if exists "Authenticated users can delete action plans" on public.action_plans;

create policy "Team members can read action plans"
  on public.action_plans for select to authenticated
  using (public.has_role((select auth.uid()), 'member'));
create policy "Team members can create action plans"
  on public.action_plans for insert to authenticated
  with check (public.has_role((select auth.uid()), 'member'));
create policy "Team members can update action plans"
  on public.action_plans for update to authenticated
  using (public.has_role((select auth.uid()), 'member'))
  with check (public.has_role((select auth.uid()), 'member'));
create policy "Team members can delete action plans"
  on public.action_plans for delete to authenticated
  using (public.has_role((select auth.uid()), 'member'));

-- snapshots
drop policy if exists "Authenticated users can read snapshots" on public.snapshots;
drop policy if exists "Authenticated users can create snapshots" on public.snapshots;
drop policy if exists "Authenticated users can update snapshots" on public.snapshots;
drop policy if exists "Authenticated users can delete snapshots" on public.snapshots;

create policy "Team members can read snapshots"
  on public.snapshots for select to authenticated
  using (public.has_role((select auth.uid()), 'member'));
create policy "Team members can create snapshots"
  on public.snapshots for insert to authenticated
  with check (public.has_role((select auth.uid()), 'member'));
create policy "Team members can update snapshots"
  on public.snapshots for update to authenticated
  using (public.has_role((select auth.uid()), 'member'))
  with check (public.has_role((select auth.uid()), 'member'));
create policy "Team members can delete snapshots"
  on public.snapshots for delete to authenticated
  using (public.has_role((select auth.uid()), 'member'));

-- snapshot_metrics
drop policy if exists "Authenticated users can read snapshot metrics" on public.snapshot_metrics;
drop policy if exists "Authenticated users can create snapshot metrics" on public.snapshot_metrics;
drop policy if exists "Authenticated users can update snapshot metrics" on public.snapshot_metrics;
drop policy if exists "Authenticated users can delete snapshot metrics" on public.snapshot_metrics;

create policy "Team members can read snapshot metrics"
  on public.snapshot_metrics for select to authenticated
  using (public.has_role((select auth.uid()), 'member'));
create policy "Team members can create snapshot metrics"
  on public.snapshot_metrics for insert to authenticated
  with check (public.has_role((select auth.uid()), 'member'));
create policy "Team members can update snapshot metrics"
  on public.snapshot_metrics for update to authenticated
  using (public.has_role((select auth.uid()), 'member'))
  with check (public.has_role((select auth.uid()), 'member'));
create policy "Team members can delete snapshot metrics"
  on public.snapshot_metrics for delete to authenticated
  using (public.has_role((select auth.uid()), 'member'));

-- storage: tableau-screenshots
drop policy if exists "Authenticated users can read tableau screenshots" on storage.objects;
drop policy if exists "Authenticated users can upload tableau screenshots" on storage.objects;
drop policy if exists "Authenticated users can update tableau screenshots" on storage.objects;
drop policy if exists "Authenticated users can delete tableau screenshots" on storage.objects;
drop policy if exists "Anyone can read tableau screenshots" on storage.objects;
drop policy if exists "Anyone can upload tableau screenshots" on storage.objects;
drop policy if exists "Anyone can update tableau screenshots" on storage.objects;
drop policy if exists "Anyone can delete tableau screenshots" on storage.objects;

create policy "Team members can read tableau screenshots"
  on storage.objects for select to authenticated
  using (bucket_id = 'tableau-screenshots' and public.has_role((select auth.uid()), 'member'));
create policy "Team members can upload tableau screenshots"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'tableau-screenshots' and public.has_role((select auth.uid()), 'member'));
create policy "Team members can update tableau screenshots"
  on storage.objects for update to authenticated
  using (bucket_id = 'tableau-screenshots' and public.has_role((select auth.uid()), 'member'))
  with check (bucket_id = 'tableau-screenshots' and public.has_role((select auth.uid()), 'member'));
create policy "Team members can delete tableau screenshots"
  on storage.objects for delete to authenticated
  using (bucket_id = 'tableau-screenshots' and public.has_role((select auth.uid()), 'member'));