import React, { useCallback, useState } from 'react';
import { KeyRound, ChevronDown } from 'lucide-react';
import TopBar from '../components/TopBar';
import AsyncSection from '../components/AsyncSection';
import { useApi } from '../hooks/useApi';
import { passwordResetApi } from '../api/passwordReset';

const STATUS_COLORS = {
  'Code Sent': { bg: '#EFF6FF', color: '#2563EB' },
  Completed: { bg: '#ECFDF5', color: '#059669' },
  Expired: { bg: '#F3F4F6', color: '#6B7280' },
  // Older records from the previous admin-approval flow.
  Pending: { bg: '#FFF7ED', color: '#D97706' },
  Approved: { bg: '#ECFDF5', color: '#059669' },
  Rejected: { bg: '#FEF2F2', color: '#DC2626' },
};

function CustomSelect({ value, onChange, options }) {
  return (
    <div style={{ position: 'relative', minWidth: '150px' }}>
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

export default function PasswordResetRequests() {
  const [statusFilter, setStatusFilter] = useState('All Status');

  const fetcher = useCallback(async () => {
    const params = {};
    if (statusFilter !== 'All Status') params.status = statusFilter;
    const res = await passwordResetApi.list(params);
    return res.data || [];
  }, [statusFilter]);

  const { data, loading, error, refetch } = useApi(fetcher, [fetcher]);
  const requests = data || [];

  return (
    <div style={{ minHeight: '100vh', paddingBottom: '40px' }}>
      <TopBar title="Password Reset Requests" showBreadcrumb={true} />
      <main style={{ padding: '24px' }}>
        <section style={{ background: 'var(--card-bg)', border: '1px solid var(--border)', borderRadius: 'var(--radius)', boxShadow: 'var(--shadow)', padding: '22px 24px', minHeight: '560px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '20px', flexWrap: 'wrap', gap: '12px' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
              <KeyRound size={22} color="var(--text-primary)" strokeWidth={2.2} />
              <h2 style={{ fontSize: '18px', fontWeight: 700, margin: 0 }}>Password Reset Requests</h2>
            </div>
            <CustomSelect value={statusFilter} onChange={setStatusFilter} options={['All Status', 'Code Sent', 'Completed', 'Expired']} />
          </div>

          <p style={{ margin: '0 0 18px', fontSize: '12.5px', color: 'var(--text-secondary)', lineHeight: 1.6 }}>
            A record of every forgot-password request. The one-time reset code is emailed automatically to the address on file — no approval is needed, and the code is never shown here. "Completed" means the trainee used the code to set a new password.
          </p>

          <AsyncSection
            loading={loading}
            error={error}
            onRetry={refetch}
            isEmpty={!loading && !error && requests.length === 0}
            emptyMessage="No password reset requests found."
          >
            <div style={{ display: 'grid', gap: '12px' }}>
              {requests.map((r) => {
                const sc = STATUS_COLORS[r.status] || STATUS_COLORS.Expired;
                const user = r.userId || {};
                return (
                  <div key={r._id} style={{ border: '1px solid var(--border)', borderRadius: '10px', padding: '16px 20px', boxShadow: 'var(--shadow)', display: 'flex', gap: '16px', alignItems: 'center', flexWrap: 'wrap' }}>
                    <div style={{ flex: 1, minWidth: '240px' }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: '8px', flexWrap: 'wrap' }}>
                        <strong style={{ fontSize: '14px' }}>{user.name || 'Unknown user'}</strong>
                        <span style={{ fontSize: '10px', fontWeight: 700, padding: '2px 8px', borderRadius: '10px', background: sc.bg, color: sc.color }}>{r.status}</span>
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
                        Requested {new Date(r.createdAt).toLocaleString('en-US', { year: 'numeric', month: 'long', day: 'numeric', hour: 'numeric', minute: '2-digit' })}
                      </p>
                      {r.resetCodeUsedAt && (
                        <p style={{ margin: '4px 0 0', fontSize: '11.5px', color: 'var(--text-secondary)' }}>
                          Password reset {new Date(r.resetCodeUsedAt).toLocaleString('en-US', { year: 'numeric', month: 'long', day: 'numeric', hour: 'numeric', minute: '2-digit' })}
                        </p>
                      )}
                      {r.reviewedAt && (
                        <p style={{ margin: '4px 0 0', fontSize: '12px', color: 'var(--text-secondary)' }}>
                          {r.status} by {r.reviewedBy?.name || 'system'}{r.reviewNote ? ` — ${r.reviewNote}` : ''}
                        </p>
                      )}
                    </div>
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
