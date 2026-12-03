-- PJ CONNECT preflight checks (READ ONLY)
-- Run this first in Supabase SQL Editor. It does not change data or schema.

-- 1) Check whether the two new tables already exist.
select
  'platform_settings' as table_name,
  to_regclass('public.platform_settings') is not null as already_exists
union all
select
  'user_preferences' as table_name,
  to_regclass('public.user_preferences') is not null as already_exists;

-- 2) Confirm the existing profiles table has the role column used by the admin policy.
select column_name, data_type, udt_name
from information_schema.columns
where table_schema = 'public'
  and table_name = 'profiles'
  and column_name in ('id', 'role')
order by ordinal_position;

-- 3) Show the role names currently present, without exposing email addresses or names.
select role::text as profile_role, count(*) as account_count
from public.profiles
group by role::text
order by role::text;

-- 4) Check whether RLS is enabled on the existing profiles table.
select
  c.relname as table_name,
  c.relrowsecurity as row_level_security_enabled
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public'
  and c.relname = 'profiles';
