
'use client';

import React, { useState } from 'react';
import { getSupabaseClient } from '../lib/supabase';
import { ShieldCheck } from 'lucide-react';

export const PRIVACY_VERSION = '1.0';

export default function PrivacyConsent({
  onAccepted,
}: {
  onAccepted: () => void;
}) {
  const [accepted, setAccepted] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  async function handleAccept() {
    if (!accepted || loading) return;

    setLoading(true);
    setError('');

    try {
      const { error } = await getSupabaseClient().auth.updateUser({
        data: {
          privacy_consent_version: PRIVACY_VERSION,
          privacy_consent_at: new Date().toISOString(),
        },
      });

      if (error) throw error;

      onAccepted();
    } catch (err) {
      setError(
        err instanceof Error
          ? err.message
          : 'Could not save your consent. Please try again.'
      );
    } finally {
      setLoading(false);
    }
  }

  async function handleDecline() {
    setLoading(true);
    setError('');

    try {
      const { error } = await getSupabaseClient().auth.signOut();
      if (error) throw error;
      window.location.href = '/';
    } catch {
      setError('Could not sign out. Please try again.');
    } finally {
      setLoading(false);
    }
  }

  return (
    <section
      className="card"
      style={{
        maxWidth: 680,
        margin: '40px auto',
        padding: 28,
        lineHeight: 1.7,
      }}
    >
      <ShieldCheck
        size={36}
        style={{ color: 'var(--primary)', marginBottom: 12 }}
      />

      <h1 style={{ marginBottom: 12 }}>
        Your Privacy and Data
      </h1>

      <p style={{ marginBottom: 18 }}>
        Before continuing, please review how the Career
        Exploration Sandbox uses your information.
      </p>

      <h3>Information we collect</h3>
      <p style={{ marginBottom: 16 }}>
        Your account information, career interests, skills,
        goals, education, work preferences, saved careers,
        comparisons, career notes, history and saved What-If
        scenarios may be stored in Supabase to support your
        personalized career exploration experience.
      </p>

      <h3>Career data and artificial intelligence</h3>
      <p style={{ marginBottom: 16 }}>
        This application uses O*NET occupational data.
        When you use optional AI features, such as Maya or
        AI-generated career plans, relevant career profile
        information, scenario information and chat messages
        may be processed by Google Gemini to generate
        personalized guidance.
      </p>

      <h3>Protecting your information</h3>
      <p style={{ marginBottom: 16 }}>
        Account authentication and database access controls
        are used to restrict access to personal account data.
        Please avoid entering sensitive personal, financial,
        medical or confidential information into AI chats
        or career notes.
      </p>

      <h3>AI-generated guidance</h3>
      <p style={{ marginBottom: 20 }}>
        AI-generated responses and career match estimates
        are intended for exploration and may contain errors.
        They should not replace independent research or
        professional career advice.
      </p>

      <label
        style={{
          display: 'flex',
          alignItems: 'flex-start',
          gap: 12,
          padding: 16,
          background: '#F7FAF9',
          border: '1px solid #CBD5E1',
          borderRadius: 8,
          marginBottom: 20,
          cursor: 'pointer',
        }}
      >
        <input
          type="checkbox"
          checked={accepted}
          onChange={(event) => setAccepted(event.target.checked)}
          style={{
            marginTop: 6,
            accentColor: 'var(--primary)',
          }}
        />

        <span>
          I have read and agree to the collection and use
          of my information as described above.
        </span>
      </label>

      {error && (
        <p
          role="alert"
          style={{ color: '#B91C1C', marginBottom: 12 }}
        >
          {error}
        </p>
      )}

      <div
        style={{
          display: 'flex',
          flexWrap: 'wrap',
          gap: 12,
        }}
      >
        <button
          type="button"
          className="btn-primary"
          disabled={!accepted || loading}
          onClick={() => void handleAccept()}
        >
          {loading ? 'Please wait...' : 'Accept and Continue'}
        </button>

        <button
          type="button"
          className="btn-secondary"
          disabled={loading}
          onClick={() => void handleDecline()}
        >
          Decline and Sign Out
        </button>
      </div>

      <p
        style={{
          marginTop: 20,
          fontSize: '0.8rem',
          color: 'var(--text-muted)',
        }}
      >
        Privacy notice version {PRIVACY_VERSION}
      </p>
    </section>
  );
}
