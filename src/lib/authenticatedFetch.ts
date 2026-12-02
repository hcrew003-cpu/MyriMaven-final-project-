
import { getSupabaseClient } from './supabase';

export async function authenticatedFetch(
  input: string,
  init: RequestInit = {}
): Promise<Response> {
  const supabase = getSupabaseClient();

  const {
    data: { session },
    error,
  } = await supabase.auth.getSession();

  if (error) throw error;

  if (!session) {
    throw new Error('Please sign in to continue.');
  }

  const headers = new Headers(init.headers);

  headers.set(
    'Authorization',
    `Bearer ${session.access_token}`
  );

  return fetch(input, {
    ...init,
    headers,
  });
}
