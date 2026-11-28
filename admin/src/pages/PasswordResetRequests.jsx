import React, { useCallback, useMemo, useState } from 'react';
import { KeyRound, ChevronDown, CheckCircle2, Clock, XCircle } from 'lucide-react';
import TopBar from '../components/TopBar';
import AsyncSection from '../components/AsyncSection';
import { useApi } from '../hooks/useApi';
import { passwordResetApi } from '../api/passwordReset';

/**
 * How each stored status is shown. There is no approval step: the code is
 * emailed automatically, so a request either ends with a changed password
 * (Successful), is still waiting for the user to enter the code, or ended
 * without a change (Not Successful — the reason is shown on the card).
 * The backend converts records from the old approval flow on read.
 */
const RESULTS = {
  Completed: { label: 'Successful', bg: '#ECFDF5', color: '#059669', Icon: CheckCircle2 },
  'Code Sent': { label: 'Waiting for Code', bg: '#EFF6FF', color: '#2563EB', Icon: Clock },
  Expired: { label: 'Not Successful', bg: '#FEF2F2', color: '#DC2626', Icon: XCircle },
};
const resultOf = (status) => RESULTS[status] || RESULTS.Expired;

const FILTERS = [
  { label: 'All Results', status: null },
  { label: 'Successful', status: 'Completed' },
  { label: 'Waiting for Code', status: 'Code Sent' },
  { label: 'Not Successful', status: 'Expired' },
];

const fmtDate = (d) =>
  new Date(d).toLocaleString('en-US', { year: 'numeric', month: 'long', day: 'numeric', hour: 'numeric', minute: '2-digit' });

function CustomSelect({ value, onChange, options }) {
  return (
    <div style={{ position: 'relative', minWidth: '170px' }}>
      <select
        value={value}
        onChange={(e) => onChange(e.target.value)}
        style={{
          width: '100%', padding: '10px 36px 10px 14px', borderRadius: '10px',
          border: '1px solid var(--border)', background: '#fff', fontSize: '14px',
          fontWeight: 500, color: 'var(--text-primary)', fontFamily: 'inherit',
          cursor: 'pointer', appearance: 'none', outline: 'none',
        }}
      >
        {options.map((opt) => <option key={opt} value={opt}>{opt}</option>)}
      </select>
      <ChevronDown size={16} style={{ position: 'absolute', right: '12px', top: '50%', transform: 'translateY(-50%)', pointerEvents: 'none', color: 'var(--text-secondary)' }} />
    </div>
  );
}

function SummaryTile({ label, count, color, bg, Icon }) {
  return (
    <div style={{ flex: '1 1 160px', display: 'flex', alignItems: 'center', gap: '12px', padding: '14px 16px', borderRadius: '10px', border: '1px solid var(--border)', background: '#fff' }}>
      <div style={{ width: 36, height: 36, borderRadius: '50%', background: bg, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <Icon size={18} color={color} />
      </div>
      <div>
        <div style={{ fontSize: '20px', fontWeight: 700, color: 'var(--text-primary)', lineHeight: 1.1 }}>{count}</div>
        <div style={{ fontSize: '12px', color: 'var(--text-secondary)' }}>{label}</div>
      </div>
    </div>
  );
}

export default function PasswordResetRequests() {
  const [filterLabel, setFilterLabel] = useState(FILTERS[0].label);

  // Always fetch everything so the summary counts stay accurate; filter
  // on the client.
  const fetcher = useCallback(async () => {
    const res = await passwordResetApi.list({});
    return res.data || [];
  }, []);

  const { data, loading, error, refetch } = useApi(fetcher, [fetcher]);
  const all = useMemo(() => data || [], [data]);

  const counts = useMemo(() => {
    const c = { Completed: 0, 'Code Sent': 0, Expired: 0 };
    all.forEach((r) => {
      const key = RESULTS[r.status] ? r.status : 'Expired';
      c[key] += 1;
    });
    return c;
  }, [all]);

  const activeStatus = FILTERS.find((f) => f.label === filterLabel)?.status;
  const requests = activeStatus
    ? all.filter((r) => (RESULTS[r.status] ? r.status : 'Expired') === activeStatus)
    : all;

  return (
    <div style={{ minHeight: '100vh', paddingBottom: '40px' }}>
      <TopBar title="Password Reset Requests" showBreadcrumb={true} />
      <main style={{ padding: '24px' }}>
        <section style={{ background: 'var(--card-bg)', border: '1px solid var(--border)', borderRadius: 'var(--radius)', boxShadow: 'var(--shadow)', padding: '22px 24px', minHeight: '560px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '20px', flexWrap: 'wrap', gap: '12px' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
              <KeyRound size={22} color="var(--text-primary)" strokeWidth={2.2} />
              <h2 style={{ fontSize: '18px', fontWeight: 700, margin: 0 }}>Password Reset Log</h2>
            </div>
            <CustomSelect value={filterLabel} onChange={setFilterLabel} options={FILTERS.map((f) => f.label)} />
          </div>

          <p style={{ margin: '0 0 18px', fontSize: '12.5px', color: 'var(--text-secondary)', lineHeight: 1.6 }}>
            Users who used Forgot Password. No approval is needed — the one-time reset code is emailed automatically
            to the address on file and is never shown here. <strong>Successful</strong> means the user entered the code
            and set a new password.
          </p>

          {!loading && !error && (
            <div style={{ display: 'flex', gap: '12px', flexWrap: 'wrap', marginBottom: '18px' }}>
              <SummaryTile {...RESULTS.Completed} label="Successful" count={counts.Completed} />
              <SummaryTile {...RESULTS['Code Sent']} label="Waiting for Code" count={counts['Code Sent']} />
              <SummaryTile {...RESULTS.Expired} label="Not Successful" count={counts.Expired} />
            </div>
          )}

          <AsyncSection
            loading={loading}
            error={error}
            onRetry={refetch}
            isEmpty={!loading && !error && requests.length === 0}
            emptyMessage="No password reset records found."
          >
            <div style={{ display: 'grid', gap: '12px' }}>
              {requests.map((r) => {
                const res = resultOf(r.status);
                const user = r.userId || {};
                return (
                  <div key={r._id} style={{ border: '1px solid var(--border)', borderLeft: `4px solid ${res.color}`, borderRadius: '10px', padding: '16px 20px', boxShadow: 'var(--shadow)' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: '8px', flexWrap: 'wrap' }}>
                      <strong style={{ fontSize: '14px' }}>{user.name || 'Unknown user'}</strong>
                      <span style={{ display: 'inline-flex', alignItems: 'center', gap: '4px', fontSize: '10px', fontWeight: 700, padding: '2px 8px', borderRadius: '10px', background: res.bg, color: res.color }}>
                        <res.Icon size={11} /> {res.label}
                      </span>
                      {user.role && (
                        <span style={{ fontSize: '10px', fontWeight: 700, padding: '2px 8px', borderRadius: '10px', background: '#F3F4F6', color: 'var(--text-secondary)' }}>{user.role}</span>
                      )}
                    </div>
                    <p style={{ margin: '6px 0 0', fontSize: '12px', color: 'var(--text-secondary)' }}>
                      {user.studentId || '—'} · {r.email}
                    </p>
                    {r.reason && (
                      <p style={{ margin: '4px 0 0', fontSize: '12px', color: 'var(--text-primary)' }}>Reason: {r.reason}</p>
                    )}
                    <p style={{ margin: '4px 0 0', fontSize: '11.5px', color: 'var(--text-secondary)' }}>
                      Requested {fmtDate(r.createdAt)}
                    </p>
                    {r.status === 'Completed' && r.resetCodeUsedAt && (
                      <p style={{ margin: '4px 0 0', fontSize: '11.5px', color: res.color, fontWeight: 600 }}>
                        Password changed {fmtDate(r.resetCodeUsedAt)}
                      </p>
                    )}
                    {r.status === 'Code Sent' && r.resetCodeExpiresAt && (
                      <p style={{ margin: '4px 0 0', fontSize: '11.5px', color: res.color, fontWeight: 600 }}>
                        Code emailed — valid until {fmtDate(r.resetCodeExpiresAt)}
                      </p>
                    )}
                    {r.status !== 'Completed' && r.status !== 'Code Sent' && (
                      <p style={{ margin: '4px 0 0', fontSize: '11.5px', color: res.color, fontWeight: 600 }}>
                        {r.failureReason || 'Password was not changed'}
                      </p>
                    )}
                    {r.failedAttempts > 0 && (
                      <p style={{ margin: '4px 0 0', fontSize: '11.5px', color: 'var(--text-secondary)' }}>
                        Wrong codes entered: {r.failedAttempts}
                      </p>
                    )}
                  </div>
                );
              })}
            </div>
          </AsyncSection>
        </section>
      </main>
    </div>
  );
}
