
import { NextRequest, NextResponse } from 'next/server';
import { createClient } from '@supabase/supabase-js';

export const dynamic = 'force-dynamic';

export async function GET(request: NextRequest) {
  try {
    const token = request.headers
      .get('authorization')
      ?.replace(/^Bearer\s+/i, '');

    if (!token) {
      return NextResponse.json(
        { error: 'Please sign in to access your profile.' },
        { status: 401 }
      );
    }

    const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL;
    const supabaseKey =
      process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY ??
      process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

    if (!supabaseUrl || !supabaseKey) {
      return NextResponse.json(
        { error: 'Supabase is not configured.' },
        { status: 503 }
      );
    }

    const supabase = createClient(supabaseUrl, supabaseKey, {
      global: {
        headers: {
          Authorization: `Bearer ${token}`,
        },
      },
      auth: {
        persistSession: false,
        autoRefreshToken: false,
      },
    });

    const {
      data: { user },
      error: authError,
    } = await supabase.auth.getUser(token);

    if (authError || !user) {
      return NextResponse.json(
        { error: 'Your session has expired. Please sign in again.' },
        { status: 401 }
      );
    }

    const { data: account, error: accountError } = await supabase
      .from('users')
      .select(
        'id, name, current_stage, major, minor, completed_degree, current_career, use_career_background'
      )
      .eq('auth_user_id', user.id)
      .maybeSingle();

    if (accountError) throw accountError;

    if (!account) {
      return NextResponse.json(
        { profile: null },
        { headers: { 'Cache-Control': 'private, no-store' } }
      );
    }

    const [
      interestsResult,
      skillsResult,
      goalsResult,
      preferencesResult,
    ] = await Promise.all([
      supabase
        .from('user_interests')
        .select('interest_id')
        .eq('user_id', account.id),

      supabase
        .from('user_skills')
        .select('skill_id, proficiency_level')
        .eq('user_id', account.id),

      supabase
        .from('user_goals')
        .select('goal_id, rank_order')
        .eq('user_id', account.id)
        .order('rank_order', { ascending: true }),

      supabase
        .from('user_preferences')
        .select(
          'solo_vs_team, structured_vs_flexible, office_vs_remote, people_vs_task, creative_vs_analytical, fast_vs_predictable'
        )
        .eq('user_id', account.id)
        .maybeSingle(),
    ]);

    for (const result of [
      interestsResult,
      skillsResult,
      goalsResult,
      preferencesResult,
    ]) {
      if (result.error) throw result.error;
    }

    return NextResponse.json(
      {
        profile: {
          account,
          interests: interestsResult.data ?? [],
          skills: skillsResult.data ?? [],
          goals: goalsResult.data ?? [],
          preferences: preferencesResult.data ?? null,
        },
      },
      {
        headers: {
          'Cache-Control': 'private, no-store',
        },
      }
    );
  } catch (error) {
    console.error('Profile API error:', error);

    return NextResponse.json(
      { error: 'Unable to load your profile.' },
      { status: 500 }
    );
  }
}
