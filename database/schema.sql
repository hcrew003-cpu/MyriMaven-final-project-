
-- =======================================================================
-- CAREER EXPLORATION SANDBOX
-- PostgreSQL / Supabase Database Schema
-- Updated: December 2026
-- =======================================================================
-- Reconstructed from the verified production database.
-- Intended for a new, empty Supabase project.
-- Do not execute against the existing production database.
-- Requires Supabase Auth and its built-in database roles.
-- Fresh installation testing remains outstanding.
-- =======================================================================

BEGIN;

-- =======================================================================
-- 1. USER PROFILES
-- =======================================================================

CREATE TABLE public.users (
    id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE,
    current_stage VARCHAR(50) DEFAULT 'College / University',
    exploration_progress INTEGER DEFAULT 85
        CHECK (exploration_progress BETWEEN 0 AND 100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    auth_user_id UUID UNIQUE REFERENCES auth.users(id),
    major TEXT,
    minor TEXT,
    completed_degree TEXT,
    current_career TEXT,
    use_career_background BOOLEAN NOT NULL DEFAULT FALSE
);

-- =======================================================================
-- 2. REFERENCE DATA
-- =======================================================================

CREATE TABLE public.interests (
    id VARCHAR(50) PRIMARY KEY,
    label VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255) NOT NULL,
    icon_name VARCHAR(50) NOT NULL
);

CREATE TABLE public.skills (
    id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255) NOT NULL
);

CREATE TABLE public.goals (
    id VARCHAR(50) PRIMARY KEY,
    label VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255) NOT NULL,
    icon_name VARCHAR(50) NOT NULL
);

-- =======================================================================
-- 3. USER INTERESTS
-- =======================================================================

CREATE TABLE public.user_interests (
    user_id VARCHAR(50) NOT NULL
        REFERENCES public.users(id) ON DELETE CASCADE,
    interest_id VARCHAR(50) NOT NULL
        REFERENCES public.interests(id) ON DELETE CASCADE,
    selected_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, interest_id)
);

-- =======================================================================
-- 4. USER SKILLS
-- =======================================================================

CREATE TABLE public.user_skills (
    user_id VARCHAR(50) NOT NULL
        REFERENCES public.users(id) ON DELETE CASCADE,
    skill_id VARCHAR(50) NOT NULL
        REFERENCES public.skills(id) ON DELETE CASCADE,
    proficiency_level INTEGER NOT NULL
        CHECK (proficiency_level BETWEEN 1 AND 5),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, skill_id)
);

-- =======================================================================
-- 5. USER WORK PREFERENCES
-- =======================================================================

CREATE TABLE public.user_preferences (
    user_id VARCHAR(50) PRIMARY KEY
        REFERENCES public.users(id) ON DELETE CASCADE,

    -- 0 = Independent, 100 = Team-oriented
    solo_vs_team INTEGER DEFAULT 50
        CHECK (solo_vs_team BETWEEN 0 AND 100),

    -- 0 = Structured, 100 = Flexible
    structured_vs_flexible INTEGER DEFAULT 50
        CHECK (structured_vs_flexible BETWEEN 0 AND 100),

    -- 0 = In-office, 100 = Remote
    office_vs_remote INTEGER DEFAULT 50
        CHECK (office_vs_remote BETWEEN 0 AND 100),

    -- 0 = People, 100 = Tasks/systems
    people_vs_task INTEGER DEFAULT 50
        CHECK (people_vs_task BETWEEN 0 AND 100),

    -- 0 = Creative, 100 = Analytical
    creative_vs_analytical INTEGER DEFAULT 50
        CHECK (creative_vs_analytical BETWEEN 0 AND 100),

    -- 0 = Fast-paced, 100 = Predictable
    fast_vs_predictable INTEGER DEFAULT 50
        CHECK (fast_vs_predictable BETWEEN 0 AND 100),

    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =======================================================================
-- 6. USER GOALS
-- =======================================================================

CREATE TABLE public.user_goals (
    user_id VARCHAR(50) NOT NULL
        REFERENCES public.users(id) ON DELETE CASCADE,
    goal_id VARCHAR(50) NOT NULL
        REFERENCES public.goals(id) ON DELETE CASCADE,
    rank_order INTEGER NOT NULL
        CHECK (rank_order BETWEEN 1 AND 4),
    PRIMARY KEY (user_id, goal_id)
);

-- =======================================================================
-- 7. O*NET OCCUPATION CACHE
-- =======================================================================
-- Stores occupational evidence retrieved through the O*NET API.
-- Access is restricted to the server-side service role.

CREATE TABLE public.onet_occupation_cache (
    occupation_code TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    occupation_data JSONB NOT NULL,
    is_complete BOOLEAN NOT NULL DEFAULT FALSE,
    failed_sections TEXT[] NOT NULL DEFAULT '{}'::TEXT[],
    fetched_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =======================================================================
-- 8. SAVED CAREERS
-- =======================================================================

CREATE TABLE public.saved_careers (
    user_id VARCHAR(50) NOT NULL
        REFERENCES public.users(id) ON DELETE CASCADE,
    career_id VARCHAR(50) NOT NULL,
    user_notes TEXT,
    saved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, career_id)
);

-- =======================================================================
-- 9. CAREER COMPARISONS
-- =======================================================================

CREATE TABLE public.career_comparisons (
    user_id VARCHAR(50) NOT NULL
        REFERENCES public.users(id) ON DELETE CASCADE,
    career_id VARCHAR(50) NOT NULL,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, career_id)
);

-- =======================================================================
-- 10. CAREER HISTORY
-- =======================================================================

CREATE TABLE public.career_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL
        REFERENCES auth.users(id) ON DELETE CASCADE,
    career_id TEXT NOT NULL,
    career_title TEXT NOT NULL,
    viewed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, career_id)
);

-- =======================================================================
-- 11. CAREER NOTES
-- =======================================================================

CREATE TABLE public.career_notes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL
        REFERENCES auth.users(id) ON DELETE CASCADE,
    career_id TEXT NOT NULL,
    note TEXT NOT NULL DEFAULT '',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, career_id)
);

-- =======================================================================
-- 12. WHAT-IF SCENARIOS
-- =======================================================================

CREATE TABLE public.what_if_scenarios (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    auth_user_id UUID NOT NULL
        REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL
        CHECK (char_length(TRIM(name)) BETWEEN 1 AND 100),
    preferences JSONB NOT NULL,
    priorities JSONB NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    interests JSONB,
    skills JSONB
);

-- =======================================================================
-- 13. DATABASE INDEXES
-- =======================================================================
-- Primary key and unique constraints automatically create indexes.
-- The following five indexes reproduce the additional production indexes.

CREATE INDEX idx_comparisons_user
    ON public.career_comparisons (user_id);

CREATE INDEX career_history_user_viewed_idx
    ON public.career_history (user_id, viewed_at DESC);

CREATE INDEX career_notes_user_idx
    ON public.career_notes (user_id);

CREATE INDEX onet_cache_fetched_at_idx
    ON public.onet_occupation_cache (fetched_at);

CREATE INDEX idx_saved_careers_user
    ON public.saved_careers (user_id);

-- =======================================================================
-- 14. ENABLE ROW-LEVEL SECURITY
-- =======================================================================

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.interests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.skills ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.goals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_interests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_skills ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_preferences ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_goals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.onet_occupation_cache ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.saved_careers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.career_comparisons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.career_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.career_notes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.what_if_scenarios ENABLE ROW LEVEL SECURITY;

-- =======================================================================
-- 15. USER PROFILE POLICIES
-- =======================================================================

CREATE POLICY "Users can create their own profile"
ON public.users
FOR INSERT TO authenticated
WITH CHECK (auth.uid() = auth_user_id);

CREATE POLICY "Users can update their own profile"
ON public.users
FOR UPDATE TO authenticated
USING (auth.uid() = auth_user_id)
WITH CHECK (auth.uid() = auth_user_id);

CREATE POLICY "Users can view their own profile"
ON public.users
FOR SELECT TO authenticated
USING (auth.uid() = auth_user_id);

-- =======================================================================
-- 16. REFERENCE DATA POLICIES
-- =======================================================================

CREATE POLICY "Authenticated users can read career data"
ON public.interests
FOR SELECT TO authenticated
USING (TRUE);

CREATE POLICY "Authenticated users can read career data"
ON public.skills
FOR SELECT TO authenticated
USING (TRUE);

CREATE POLICY "Authenticated users can read career data"
ON public.goals
FOR SELECT TO authenticated
USING (TRUE);

-- =======================================================================
-- 17. USER INTEREST POLICIES
-- =======================================================================

CREATE POLICY "Users can add their own interests"
ON public.user_interests
FOR INSERT TO authenticated
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = user_interests.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

CREATE POLICY "Users can remove their own interests."
ON public.user_interests
FOR DELETE TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = user_interests.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

CREATE POLICY "Users can view their own records"
ON public.user_interests
FOR SELECT TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = user_interests.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

-- =======================================================================
-- 18. USER SKILL POLICIES
-- =======================================================================

CREATE POLICY "Users can add their own skills."
ON public.user_skills
FOR INSERT TO authenticated
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = user_skills.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

CREATE POLICY "Users can remove their own skills."
ON public.user_skills
FOR DELETE TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = user_skills.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

CREATE POLICY "Users can update their own skills"
ON public.user_skills
FOR UPDATE TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = user_skills.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = user_skills.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

CREATE POLICY "Users can view their own records"
ON public.user_skills
FOR SELECT TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = user_skills.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

-- =======================================================================
-- 19. USER PREFERENCE POLICIES
-- =======================================================================

CREATE POLICY "Users can create their own preferences"
ON public.user_preferences
FOR INSERT TO authenticated
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = user_preferences.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

CREATE POLICY "Users can update their own preferences."
ON public.user_preferences
FOR UPDATE TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = user_preferences.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = user_preferences.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

CREATE POLICY "Users can view their own preferences"
ON public.user_preferences
FOR SELECT TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = user_preferences.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

-- =======================================================================
-- 20. USER GOAL POLICIES
-- =======================================================================

CREATE POLICY "Users can add their own goals"
ON public.user_goals
FOR INSERT TO authenticated
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = user_goals.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

CREATE POLICY "Users can remove their own goals"
ON public.user_goals
FOR DELETE TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = user_goals.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

CREATE POLICY "Users can update their own goals."
ON public.user_goals
FOR UPDATE TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = user_goals.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = user_goals.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

CREATE POLICY "Users can view their own records"
ON public.user_goals
FOR SELECT TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = user_goals.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

-- =======================================================================
-- 21. SAVED CAREER POLICIES
-- =======================================================================

CREATE POLICY "Users can save their own careers"
ON public.saved_careers
FOR INSERT TO authenticated
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = saved_careers.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

CREATE POLICY "Users can remove their own saved careers"
ON public.saved_careers
FOR DELETE TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = saved_careers.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

CREATE POLICY "Users can view their own records"
ON public.saved_careers
FOR SELECT TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = saved_careers.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

-- =======================================================================
-- 22. CAREER COMPARISON POLICIES
-- =======================================================================

CREATE POLICY "Users can add their own comparisons"
ON public.career_comparisons
FOR INSERT TO authenticated
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = career_comparisons.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

CREATE POLICY "Users can remove their own comparisons"
ON public.career_comparisons
FOR DELETE TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = career_comparisons.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

CREATE POLICY "Users can view their own records"
ON public.career_comparisons
FOR SELECT TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.users
        WHERE users.id::TEXT = career_comparisons.user_id::TEXT
        AND users.auth_user_id = (SELECT auth.uid())
    )
);

-- =======================================================================
-- 23. CAREER HISTORY POLICIES
-- =======================================================================

CREATE POLICY "Users can add their own career history"
ON public.career_history
FOR INSERT TO authenticated
WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY "Users can delete their own career history"
ON public.career_history
FOR DELETE TO authenticated
USING ((SELECT auth.uid()) = user_id);

CREATE POLICY "Users can update their own career history"
ON public.career_history
FOR UPDATE TO authenticated
USING ((SELECT auth.uid()) = user_id)
WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY "Users can view their own career history"
ON public.career_history
FOR SELECT TO authenticated
USING ((SELECT auth.uid()) = user_id);

-- =======================================================================
-- 24. CAREER NOTE POLICIES
-- =======================================================================

CREATE POLICY "Users can add their own career notes"
ON public.career_notes
FOR INSERT TO authenticated
WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY "Users can delete their own career notes"
ON public.career_notes
FOR DELETE TO authenticated
USING ((SELECT auth.uid()) = user_id);

CREATE POLICY "Users can update their own career notes"
ON public.career_notes
FOR UPDATE TO authenticated
USING ((SELECT auth.uid()) = user_id)
WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY "Users can view their own career notes"
ON public.career_notes
FOR SELECT TO authenticated
USING ((SELECT auth.uid()) = user_id);

-- =======================================================================
-- 25. WHAT-IF SCENARIO POLICIES
-- =======================================================================

CREATE POLICY "Students can create their scenarios"
ON public.what_if_scenarios
FOR INSERT TO authenticated
WITH CHECK (auth.uid() = auth_user_id);

CREATE POLICY "Students can delete their scenarios"
ON public.what_if_scenarios
FOR DELETE TO authenticated
USING (auth.uid() = auth_user_id);

CREATE POLICY "Students can update their scenarios"
ON public.what_if_scenarios
FOR UPDATE TO authenticated
USING (auth.uid() = auth_user_id)
WITH CHECK (auth.uid() = auth_user_id);

CREATE POLICY "Students can view their scenarios"
ON public.what_if_scenarios
FOR SELECT TO authenticated
USING (auth.uid() = auth_user_id);

-- =======================================================================
-- 26. O*NET CACHE SECURITY
-- =======================================================================
-- No anon or authenticated RLS policies are created for the cache.
-- Server-side access uses the Supabase service role.

-- =======================================================================
-- 27. TABLE-LEVEL PERMISSIONS
-- =======================================================================
-- Least-privilege permissions for new installations.
-- These intentionally narrow the broader default table grants
-- observed in the existing production database.

GRANT USAGE ON SCHEMA public TO authenticated, service_role;

REVOKE ALL PRIVILEGES ON TABLE
    public.users,
    public.interests,
    public.skills,
    public.goals,
    public.user_interests,
    public.user_skills,
    public.user_preferences,
    public.user_goals,
    public.onet_occupation_cache,
    public.saved_careers,
    public.career_comparisons,
    public.career_history,
    public.career_notes,
    public.what_if_scenarios
FROM PUBLIC, anon, authenticated;

-- Read-only reference data.

GRANT SELECT ON TABLE
    public.interests,
    public.skills,
    public.goals
TO authenticated;

-- Profile and preference management.

GRANT SELECT, INSERT, UPDATE ON TABLE
    public.users,
    public.user_preferences
TO authenticated;

-- Records supporting selection and removal.

GRANT SELECT, INSERT, DELETE ON TABLE
    public.user_interests,
    public.saved_careers,
    public.career_comparisons
TO authenticated;

-- Records supporting full user-owned CRUD operations.

GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE
    public.user_skills,
    public.user_goals,
    public.career_history,
    public.career_notes,
    public.what_if_scenarios
TO authenticated;

-- Privileged server-side database operations.

GRANT ALL PRIVILEGES ON TABLE
    public.users,
    public.interests,
    public.skills,
    public.goals,
    public.user_interests,
    public.user_skills,
    public.user_preferences,
    public.user_goals,
    public.onet_occupation_cache,
    public.saved_careers,
    public.career_comparisons,
    public.career_history,
    public.career_notes,
    public.what_if_scenarios
TO service_role;

COMMIT;

-- =======================================================================
-- END OF DATABASE SCHEMA
-- =======================================================================
-- Next steps for a new Supabase project:
-- 1. Execute database/seed.sql to populate reference data.
-- 2. Configure Supabase authentication providers and redirect URLs.
-- 3. Configure application environment variables.
-- 4. Populate the O*NET occupation cache through the import endpoint.
-- 5. Create synthetic test accounts through application authentication.
-- 6. Verify database security and application functionality.
-- =======================================================================
