
import type { User } from '@supabase/supabase-js';
import { getSupabaseClient } from './supabase';

async function getCareerUserId(user: User): Promise<string> {
  const supabase = getSupabaseClient();

  const { data, error } = await supabase
    .from('users')
    .select('id')
    .eq('auth_user_id', user.id)
    .single();

  if (error) throw error;

  return data.id;
}

export async function loadSavedCareers(user: User): Promise<string[]> {
  const supabase = getSupabaseClient();

  const {
    data: { session },
    error,
  } = await supabase.auth.getSession();

  if (error) throw error;

  if (!session || session.user.id !== user.id) {
    throw new Error('Please sign in to access your saved careers.');
  }

  const response = await fetch('/api/saved-careers', {
    method: 'GET',
    headers: {
      Authorization: `Bearer ${session.access_token}`,
    },
    cache: 'no-store',
  });

  const data = await response.json();

  if (!response.ok) {
    throw new Error(data.error ?? 'Unable to load your saved careers.');
  }

  return data.savedCareerIds ?? [];
}

export async function addSavedCareer(
  user: User,
  careerId: string
): Promise<void> {
  const supabase = getSupabaseClient();
  const userId = await getCareerUserId(user);

  const { error } = await supabase
    .from('saved_careers')
    .insert({
      user_id: userId,
      career_id: careerId,
    });

  if (error) throw error;
}

export async function removeSavedCareer(
  user: User,
  careerId: string
): Promise<void> {
  const supabase = getSupabaseClient();
  const userId = await getCareerUserId(user);

  const { error } = await supabase
    .from('saved_careers')
    .delete()
    .eq('user_id', userId)
    .eq('career_id', careerId);

  if (error) throw error;
}
