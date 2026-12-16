-- Run only against an empty, disposable local PostgreSQL database.
create role anon;
create role authenticated;
create schema auth;
create function auth.uid() returns uuid language sql stable as $$
  select current_setting('request.jwt.claim.sub')::uuid
$$;
grant usage on schema auth to authenticated;
create table auth.users(id uuid primary key, email_confirmed_at timestamptz,raw_user_meta_data jsonb);
