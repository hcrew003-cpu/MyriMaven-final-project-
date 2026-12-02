'use client';

import { authenticatedFetch } from '../lib/authenticatedFetch';
import { useEffect, useMemo, useState } from 'react';
import { useCareer } from '../context/CareerContext';
import type { OnetCareer } from '../context/CareerContext';
import { calculateOnetMatch } from '../lib/onetMatching';
import type { UserProfile } from '../types/career';
import { getCareerBackgroundRelevance } from '../lib/onetRecommendations';
import type { CatalogCareer } from '../lib/onetRecommendations';

export type RankedOnetCareer = {
  career: OnetCareer;
  match: ReturnType<typeof calculateOnetMatch>;
  background: ReturnType<typeof getCareerBackgroundRelevance>;
  rankingScore: number;
};

type CachedCatalog = {
  careers: OnetCareer[];
  total: number;
  incomplete: number;
};

// Shared cache survives navigation between app views.
let catalogCache: CachedCatalog | null = null;
let catalogRequest: Promise<CachedCatalog> | null = null;

async function fetchCachedCatalog(): Promise<CachedCatalog> {
  if (catalogCache !== null) return catalogCache;

  if (!catalogRequest) {
    catalogRequest = authenticatedFetch('/api/onet/cached-catalog')
      .then(async (response) => {
        if (!response.ok) {
          throw new Error('Unable to retrieve the cached O*NET catalog.');
        }

        const data = await response.json();

        if (!Array.isArray(data.careers) || !data.careers.length) {
          throw new Error('Invalid or empty O*NET catalog response.');
        }

        const careers = data.careers.filter(
          (career: OnetCareer) => career.id && career.title
        ) as OnetCareer[];

        if (!careers.length || careers.length !== data.total) {
          throw new Error('Incomplete O*NET catalog response.');
        }

        catalogCache = {
          careers,
          total: careers.length,
          incomplete: Number(data.incomplete ?? 0),
        };

        return catalogCache;
      })
      .finally(() => {
        catalogRequest = null;
      });
  }

  return catalogRequest;
}

export function useOnetRecommendations(profileOverride?: UserProfile) {
  const { userProfile: savedProfile } = useCareer();
  const userProfile = profileOverride ?? savedProfile;

  const [careers, setCareers] = useState<OnetCareer[]>(
    () => catalogCache?.careers ?? []
  );

  const [loadingCatalog, setLoadingCatalog] = useState(
    () => catalogCache === null
  );

  const [incompleteCount, setIncompleteCount] = useState(
    () => catalogCache?.incomplete ?? 0
  );

  const [error, setError] = useState('');
  const [reloadKey, setReloadKey] = useState(0);

  useEffect(() => {
    let cancelled = false;

    setLoadingCatalog(true);
    setError('');

    fetchCachedCatalog()
      .then((result) => {
        if (!cancelled) {
          setCareers(result.careers);
          setIncompleteCount(result.incomplete);
        }
      })
      .catch((err) => {
        if (!cancelled) {
          setError(
            err instanceof Error
              ? err.message
              : 'Unable to load careers.'
          );
        }
      })
      .finally(() => {
        if (!cancelled) {
          setLoadingCatalog(false);
        }
      });

    return () => {
      cancelled = true;
    };
  }, [reloadKey]);

  const catalog = useMemo<CatalogCareer[]>(
    () =>
      careers.map((career) => ({
        id: career.id,
        title: career.title,
        datalevel: true,
        jobZone: null,
      })),
    [careers]
  );

  // Evaluate every cached occupation against the user profile.
  // No candidate limit is applied before compatibility scoring.
  const rankedCareers = useMemo<RankedOnetCareer[]>(
    () =>
      careers
        .map((career) => {
          const match = calculateOnetMatch(career, userProfile);

          const background = getCareerBackgroundRelevance(
            career,
            userProfile
          );

          return {
            career,
            match,
            background,
            rankingScore: match.score + background.strength * 8,
          };
        })
        .sort(
          (a, b) =>
            b.rankingScore - a.rankingScore ||
            b.match.score - a.match.score
        ),
    [careers, userProfile]
  );

  return {
    catalog,
    careers,
    rankedCareers,
    loadingCatalog,
    loadingDetails: false,
    error,
    evaluatedCount: rankedCareers.length,
    incompleteCount,
    reload: () => {
      catalogCache = null;
      setReloadKey((value) => value + 1);
    },
  };
}
