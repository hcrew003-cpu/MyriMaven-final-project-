
-- =======================================================================
-- CAREER EXPLORATION SANDBOX
-- Reference Data Seed Script
-- Updated: December 2026
-- =======================================================================
-- Run after database/schema.sql when setting up a new Supabase project.
-- Reference data verified against the production database.
-- Contains no personal user information or authentication credentials.
-- Fresh installation testing remains outstanding.
-- =======================================================================

BEGIN;

-- =======================================================================
-- 1. INTERESTS (12 records)
-- =======================================================================

INSERT INTO public.interests (id, label, description, icon_name) VALUES
('tech', 'Technology', 'Apps, AI & building', 'Cpu'),
('business', 'Business', 'Startups & strategy', 'Briefcase'),
('people', 'Helping People', 'Support & care', 'HeartHandshake'),
('creative', 'Creativity', 'Design & storytelling', 'Palette'),
('environment', 'Environment', 'Climate & nature', 'Leaf'),
('problem-solving', 'Problem Solving', 'Puzzles & systems', 'Puzzle'),
('leadership', 'Leadership', 'Guide & inspire', 'Crown'),
('data', 'Working with Data', 'Numbers & patterns', 'BarChart3'),
('communication', 'Communication', 'Writing & speaking', 'Megaphone'),
('children', 'Working with Children', 'Teach & mentor', 'Smile'),
('healthcare', 'Healthcare', 'Health & wellbeing', 'Stethoscope'),
('entrepreneurship', 'Entrepreneurship', 'Build your own thing', 'Rocket')
ON CONFLICT (id) DO NOTHING;

-- =======================================================================
-- 2. SKILLS (8 records)
-- =======================================================================

INSERT INTO public.skills (id, name, description) VALUES
('skill_comm', 'Communication', 'Explaining ideas clearly'),
('skill_lead', 'Leadership', 'Guiding groups forward'),
('skill_org', 'Organization', 'Plans, systems, follow-through'),
('skill_prob', 'Problem Solving', 'Untangling tricky challenges'),
('skill_res', 'Research', 'Finding & judging information'),
('skill_creat', 'Creativity', 'Fresh ideas & making things'),
('skill_team', 'Teamwork', 'Collaborating well'),
('skill_analyt', 'Analytical Thinking', 'Data & logical reasoning')
ON CONFLICT (id) DO NOTHING;

-- =======================================================================
-- 3. GOALS (9 records)
-- =======================================================================

INSERT INTO public.goals (id, label, description, icon_name) VALUES
('goal_growth', 'Growth', 'Keep learning & advancing', 'TrendingUp'),
('goal_leadership', 'Leadership', 'Guide teams & decisions', 'Users'),
('goal_balance', 'Work-life balance', 'Work that fits your life', 'Scale'),
('goal_income', 'Income potential', 'Strong earning upside', 'Banknote'),
('goal_help', 'Helping others', 'Make a daily difference', 'Heart'),
('goal_stability', 'Job stability', 'Steady & secure', 'ShieldCheck'),
('goal_creativity', 'Creativity', 'Expressive work', 'Sparkles'),
('goal_impact', 'Making an impact', 'Change at scale', 'Globe'),
('goal_flex', 'Flexibility', 'Location & hours freedom', 'Compass')
ON CONFLICT (id) DO NOTHING;

COMMIT;

-- =======================================================================
-- 4. VERIFY REFERENCE DATA
-- =======================================================================
-- Expected counts for a new installation:
-- Interests: 12
-- Skills: 8
-- Goals: 9
-- Total: 29

SELECT 'interests' AS table_name, COUNT(*) AS record_count
FROM public.interests

UNION ALL

SELECT 'skills', COUNT(*)
FROM public.skills

UNION ALL

SELECT 'goals', COUNT(*)
FROM public.goals;

-- =======================================================================
-- 5. OCCUPATIONAL DATA
-- =======================================================================
-- Occupational data is not manually seeded.
-- The application retrieves occupational evidence through O*NET Web
-- Services and stores it in public.onet_occupation_cache.
--
-- Populate the cache using the protected import endpoint:
-- POST /api/onet/import
--
-- Refer to README.md for configuration and import instructions.
--
-- Production catalogue at the time of handoff: 1,016 occupations.
-- Catalogue size may change as O*NET updates its occupational data.

-- =======================================================================
-- 6. TEST ACCOUNTS AND SYNTHETIC DATA
-- =======================================================================
-- Test accounts must be created through Supabase Auth using the
-- application's registration workflow.
--
-- Complete onboarding using fictional profile information.
-- Create saved careers, comparisons, career notes, history and
-- What-If scenarios through the application interface.
--
-- Do not insert fictional authentication records directly into the
-- database or include real user records in this seed script.
-- Test account credentials must be shared privately, not in GitHub.

-- =======================================================================
-- END OF SEED SCRIPT
-- =======================================================================
