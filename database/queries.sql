
-- =======================================================================
-- CAREER EXPLORATION SANDBOX
-- Database Verification and Maintenance Queries
-- Updated: December 2026
-- =======================================================================
-- These queries are intended for authorized database administrators
-- using the Supabase SQL Editor.
--
-- All queries in this file are read-only.
-- They do not modify or delete database records.
-- Application-level database operations are implemented in TypeScript
-- using the Supabase client and authenticated API endpoints.
-- =======================================================================

-- =======================================================================
-- 1. VERIFY DATABASE TABLES
-- =======================================================================
-- Expected: 14 public tables.

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_type = 'BASE TABLE'
ORDER BY table_name;

-- =======================================================================
-- 2. INSPECT TABLE STRUCTURE
-- =======================================================================

SELECT
    table_name,
    ordinal_position,
    column_name,
    data_type,
    udt_name,
    character_maximum_length,
    is_nullable,
    column_default
FROM information_schema.columns
WHERE table_schema = 'public'
ORDER BY table_name, ordinal_position;

-- =======================================================================
-- 3. VERIFY PRIMARY KEYS, FOREIGN KEYS AND CONSTRAINTS
-- =======================================================================

SELECT
    t.relname AS table_name,
    c.conname AS constraint_name,
    CASE c.contype
        WHEN 'p' THEN 'PRIMARY KEY'
        WHEN 'f' THEN 'FOREIGN KEY'
        WHEN 'u' THEN 'UNIQUE'
        WHEN 'c' THEN 'CHECK'
        WHEN 'x' THEN 'EXCLUSION'
        ELSE c.contype::TEXT
    END AS constraint_type,
    pg_get_constraintdef(c.oid) AS constraint_definition
FROM pg_constraint c
JOIN pg_class t ON c.conrelid = t.oid
JOIN pg_namespace n ON t.relnamespace = n.oid
WHERE n.nspname = 'public'
ORDER BY t.relname, c.contype, c.conname;

-- =======================================================================
-- 4. VERIFY DATABASE INDEXES
-- =======================================================================
-- Expected: 26 indexes in the documented schema.

SELECT
    tablename AS table_name,
    indexname AS index_name,
    indexdef AS index_definition
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;

-- =======================================================================
-- 5. VERIFY ROW-LEVEL SECURITY
-- =======================================================================
-- Expected: RLS enabled on all 14 public tables.

SELECT
    tablename AS table_name,
    rowsecurity AS rls_enabled
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY tablename;

-- =======================================================================
-- 6. INSPECT RLS POLICIES
-- =======================================================================
-- Expected: 38 policies assigned to the authenticated role.
-- The O*NET cache has no client-facing RLS policies.

SELECT
    tablename,
    policyname,
    permissive,
    roles,
    cmd,
    qual,
    with_check
FROM pg_policies
WHERE schemaname = 'public'
ORDER BY tablename, policyname;

-- Count policies by table.

SELECT
    t.tablename AS table_name,
    COUNT(p.policyname) AS policy_count
FROM pg_tables t
LEFT JOIN pg_policies p
    ON t.schemaname = p.schemaname
    AND t.tablename = p.tablename
WHERE t.schemaname = 'public'
GROUP BY t.tablename
ORDER BY t.tablename;

-- =======================================================================
-- 7. INSPECT TABLE-LEVEL PERMISSIONS
-- =======================================================================
-- New installations use narrower permissions than the original
-- production database.
-- Verify that the O*NET cache is restricted to privileged server access.

SELECT
    table_name,
    grantee,
    STRING_AGG(
        privilege_type,
        ', ' ORDER BY privilege_type
    ) AS privileges
FROM information_schema.role_table_grants
WHERE table_schema = 'public'
AND grantee IN ('anon', 'authenticated', 'service_role')
GROUP BY table_name, grantee
ORDER BY table_name, grantee;

-- =======================================================================
-- 8. INSPECT DATABASE TRIGGERS
-- =======================================================================
-- No public-schema triggers were returned during the production audit.

SELECT
    event_object_table AS table_name,
    trigger_name,
    event_manipulation,
    action_timing,
    action_statement
FROM information_schema.triggers
WHERE trigger_schema = 'public'
ORDER BY event_object_table, trigger_name;

-- =======================================================================
-- 9. VERIFY REFERENCE DATA
-- =======================================================================
-- Expected:
-- Interests: 12
-- Skills: 8
-- Goals: 9

SELECT 'interests' AS table_name, COUNT(*) AS record_count
FROM public.interests

UNION ALL

SELECT 'skills', COUNT(*)
FROM public.skills

UNION ALL

SELECT 'goals', COUNT(*)
FROM public.goals;

-- Inspect reference records.

SELECT * FROM public.interests ORDER BY id;

SELECT * FROM public.skills ORDER BY id;

SELECT * FROM public.goals ORDER BY id;

-- =======================================================================
-- 10. MONITOR O*NET CATALOGUE COVERAGE
-- =======================================================================
-- Production catalogue at handoff: 1,016 occupations.
-- Counts may change following future O*NET updates.

SELECT
    COUNT(*) AS total_occupations,
    COUNT(*) FILTER (WHERE is_complete = TRUE)
        AS complete_occupations,
    COUNT(*) FILTER (WHERE is_complete = FALSE)
        AS incomplete_occupations,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE is_complete = TRUE)
        / NULLIF(COUNT(*), 0),
        2
    ) AS completeness_percentage
FROM public.onet_occupation_cache;

-- =======================================================================
-- 11. IDENTIFY INCOMPLETE OCCUPATIONAL RECORDS
-- =======================================================================

SELECT
    occupation_code,
    title,
    failed_sections,
    fetched_at
FROM public.onet_occupation_cache
WHERE is_complete = FALSE
ORDER BY fetched_at ASC;

-- Identify the occupational sections most frequently missing.

SELECT
    section_name,
    COUNT(*) AS affected_occupations
FROM public.onet_occupation_cache
CROSS JOIN LATERAL
    UNNEST(failed_sections) AS sections(section_name)
GROUP BY section_name
ORDER BY affected_occupations DESC;

-- =======================================================================
-- 12. MONITOR CACHE FRESHNESS
-- =======================================================================
-- Application refresh rules:
-- Complete records: 30 days.
-- Incomplete records: 1 hour.

SELECT
    COUNT(*) FILTER (
        WHERE is_complete = TRUE
        AND fetched_at < NOW() - INTERVAL '30 days'
    ) AS stale_complete_records,

    COUNT(*) FILTER (
        WHERE is_complete = FALSE
        AND fetched_at < NOW() - INTERVAL '1 hour'
    ) AS stale_incomplete_records,

    MIN(fetched_at) AS oldest_fetch,
    MAX(fetched_at) AS most_recent_fetch
FROM public.onet_occupation_cache;

-- =======================================================================
-- 13. VERIFY OCCUPATION CODE FORMAT
-- =======================================================================
-- Expected: no invalid occupation codes.

SELECT
    occupation_code,
    title
FROM public.onet_occupation_cache
WHERE occupation_code !~ '^[0-9]{2}-[0-9]{4}[.][0-9]{2}$';

-- =======================================================================
-- 14. AGGREGATE APPLICATION DATA COUNTS
-- =======================================================================
-- Returns counts only, without exposing names, email addresses,
-- personal notes or individual career preferences.

SELECT 'users' AS table_name, COUNT(*) AS record_count
FROM public.users

UNION ALL

SELECT 'user_interests', COUNT(*)
FROM public.user_interests

UNION ALL

SELECT 'user_skills', COUNT(*)
FROM public.user_skills

UNION ALL

SELECT 'user_preferences', COUNT(*)
FROM public.user_preferences

UNION ALL

SELECT 'user_goals', COUNT(*)
FROM public.user_goals

UNION ALL

SELECT 'saved_careers', COUNT(*)
FROM public.saved_careers

UNION ALL

SELECT 'career_comparisons', COUNT(*)
FROM public.career_comparisons

UNION ALL

SELECT 'career_history', COUNT(*)
FROM public.career_history

UNION ALL

SELECT 'career_notes', COUNT(*)
FROM public.career_notes

UNION ALL

SELECT 'what_if_scenarios', COUNT(*)
FROM public.what_if_scenarios;

-- =======================================================================
-- 15. VERIFY PROFILE AUTHENTICATION LINKS
-- =======================================================================
-- Identifies profiles without linked authentication accounts.
-- Returns an aggregate count rather than personal records.

SELECT
    COUNT(*) AS total_profiles,
    COUNT(auth_user_id) AS linked_profiles,
    COUNT(*) FILTER (WHERE auth_user_id IS NULL)
        AS unlinked_profiles
FROM public.users;

-- =======================================================================
-- 16. APPLICATION-LEVEL SECURITY TESTING
-- =======================================================================
-- Administrative SQL queries do not prove that RLS prevents
-- unauthorized access because privileged roles may bypass RLS.
--
-- Test security separately using two authenticated test accounts:
--
-- 1. Create different profiles for each account.
-- 2. Save careers and create comparisons in each account.
-- 3. Add career notes and view occupational profiles.
-- 4. Create and save What-If scenarios.
-- 5. Sign out and switch between accounts.
-- 6. Verify that each account only displays its own information.
-- 7. Verify persistence after refreshing and signing in again.
-- 8. Verify protected API endpoints reject unauthorized requests.
--
-- Use synthetic profile information for all test accounts.
-- Never publish authentication credentials or personal records.

-- =======================================================================
-- END OF DATABASE VERIFICATION AND MAINTENANCE QUERIES
-- =======================================================================
