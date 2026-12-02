
import { NextRequest, NextResponse } from 'next/server';
import { getSupabaseAdminClient } from '../../../../lib/supabaseAdmin';
import { requireApiUser } from '../../../../lib/apiAuth';

export const dynamic = 'force-dynamic';

export async function GET(request: NextRequest) {
  try {
    const auth = await requireApiUser(request);

    if (auth.response) {
      return auth.response;
    }

    const supabase = getSupabaseAdminClient();
    const careers = [];
    const pageSize = 100;
    let offset = 0;
    let incomplete = 0;

    while (true) {
      const { data, error } = await supabase
        .from('onet_occupation_cache')
        .select('occupation_code, occupation_data, is_complete')
        .order('occupation_code', { ascending: true })
        .range(offset, offset + pageSize - 1);

      if (error) {
        throw new Error(error.message);
      }

      if (!data || data.length === 0) {
        break;
      }

      for (const row of data) {
        if (!row.is_complete) {
          incomplete++;
        }

        if (
          row.occupation_data?.id &&
          row.occupation_data?.title
        ) {
          careers.push(row.occupation_data);
        }
      }

      if (data.length < pageSize) {
        break;
      }

      offset += pageSize;
    }

    return NextResponse.json(
      {
        total: careers.length,
        incomplete,
        careers,
      },
      {
        headers: {
          'Cache-Control': 'private, no-store',
        },
      }
    );
  } catch (error) {
    console.error('Cached O*NET catalog error:', error);

    return NextResponse.json(
      { error: 'Unable to load the cached occupation catalog.' },
      { status: 500 }
    );
  }
}
