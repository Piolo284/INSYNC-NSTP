import React, { useEffect, useState } from 'react';
import { Loader2, AlertCircle, Inbox } from 'lucide-react';

/** Spinner that tells the user why it's taking long instead of looking stuck. */
function LoadingState({ minHeight }) {
  const [stage, setStage] = useState(0); // 0 = normal, 1 = slow, 2 = very slow
  useEffect(() => {
    const t1 = setTimeout(() => setStage(1), 4000);
    const t2 = setTimeout(() => setStage(2), 12000);
    return () => {
      clearTimeout(t1);
      clearTimeout(t2);
    };
  }, []);

  const message = ['Loading...', 'Still loading — your internet connection seems slow.', 'This is taking longer than usual. Please keep this page open…'][stage];

  return (
    <div role="status" aria-live="polite" style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', minHeight, gap: '10px', color: 'var(--text-secondary)', textAlign: 'center', padding: '0 16px' }}>
      <Loader2 size={26} className="spin" style={{ animation: 'spin 0.8s linear infinite' }} />
      <span style={{ fontSize: '13px', fontWeight: 500 }}>{message}</span>
      <style>{'@keyframes spin { to { transform: rotate(360deg); } }'}</style>
    </div>
  );
}

/**
 * Shared loading / error / empty wrapper for data-fetching pages. Pass the
 * result of useApi() plus an `isEmpty` check; renders children only once
 * data has actually arrived.
 */
export default function AsyncSection({
  loading,
  error,
  onRetry,
  isEmpty = false,
  emptyMessage = 'No records found.',
  children,
  minHeight = '200px',
}) {
  if (loading) {
    return <LoadingState minHeight={minHeight} />;
  }

  if (error) {
    return (
      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', minHeight, gap: '10px', color: '#DC2626', textAlign: 'center', padding: '20px' }}>
        <AlertCircle size={26} />
        <span style={{ fontSize: '13px', fontWeight: 600 }}>{error}</span>
        {onRetry && (
          <button
            onClick={onRetry}
            style={{ marginTop: '4px', padding: '8px 18px', borderRadius: '8px', border: '1px solid #DC2626', background: '#fff', color: '#DC2626', fontSize: '12px', fontWeight: 600, cursor: 'pointer', fontFamily: 'inherit' }}
          >
            Retry
          </button>
        )}
      </div>
    );
  }

  if (isEmpty) {
    return (
      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', minHeight, gap: '10px', color: 'var(--text-secondary)' }}>
        <Inbox size={26} />
        <span style={{ fontSize: '13px', fontWeight: 500 }}>{emptyMessage}</span>
      </div>
    );
  }

  return children;
}
