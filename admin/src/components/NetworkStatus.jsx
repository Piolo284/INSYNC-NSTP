import React, { useEffect, useState } from 'react';
import { Loader2, WifiOff } from 'lucide-react';
import { subscribeNetworkActivity } from '../api/client';

/** Show the top loading bar only for requests that aren't instant, so fast
 * loads don't flicker. */
const SHOW_BAR_AFTER_MS = 300;
/** A request still running after this long is treated as a slow connection. */
const SLOW_AFTER_MS = 4000;

/**
 * App-wide connection feedback, mounted once at the root:
 *  - a thin animated bar at the top of the screen while anything is loading;
 *  - a "Slow internet connection — still loading" notice when a request runs
 *    longer than SLOW_AFTER_MS;
 *  - a "You are offline" notice while the browser has no connection.
 */
export default function NetworkStatus() {
  const [pending, setPending] = useState(0);
  const [showBar, setShowBar] = useState(false);
  const [slow, setSlow] = useState(false);
  const [offline, setOffline] = useState(typeof navigator !== 'undefined' && navigator.onLine === false);

  useEffect(() => subscribeNetworkActivity(setPending), []);

  useEffect(() => {
    if (pending === 0) {
      setShowBar(false);
      setSlow(false);
      return undefined;
    }
    const barTimer = setTimeout(() => setShowBar(true), SHOW_BAR_AFTER_MS);
    const slowTimer = setTimeout(() => setSlow(true), SLOW_AFTER_MS);
    return () => {
      clearTimeout(barTimer);
      clearTimeout(slowTimer);
    };
    // Restart the timers only when loading starts or fully stops, not on
    // every extra request that joins while already loading.
  }, [pending === 0]); // eslint-disable-line react-hooks/exhaustive-deps

  useEffect(() => {
    const on = () => setOffline(false);
    const off = () => setOffline(true);
    window.addEventListener('online', on);
    window.addEventListener('offline', off);
    return () => {
      window.removeEventListener('online', on);
      window.removeEventListener('offline', off);
    };
  }, []);

  return (
    <>
      <style>{`
        @keyframes nsLoadingSlide { 0% { left: -35%; width: 35%; } 50% { width: 45%; } 100% { left: 100%; width: 35%; } }
        @keyframes nsSpin { to { transform: rotate(360deg); } }
        @keyframes nsFadeUp { from { opacity: 0; transform: translate(-50%, 10px); } to { opacity: 1; transform: translate(-50%, 0); } }
      `}</style>

      {showBar && (
        <div role="progressbar" aria-label="Loading" style={{ position: 'fixed', top: 0, left: 0, right: 0, height: '3px', zIndex: 3000, overflow: 'hidden', background: 'rgba(128,0,0,0.12)' }}>
          <div style={{ position: 'absolute', top: 0, height: '100%', background: 'var(--maroon, #800000)', borderRadius: '2px', animation: 'nsLoadingSlide 1.1s ease-in-out infinite' }} />
        </div>
      )}

      {(offline || slow) && (
        <div
          role="status"
          aria-live="polite"
          style={{
            position: 'fixed', bottom: '22px', left: '50%', transform: 'translateX(-50%)', zIndex: 3000,
            display: 'flex', alignItems: 'center', gap: '10px', padding: '11px 18px', borderRadius: '10px',
            background: offline ? '#7F1D1D' : '#1F2937', color: '#fff', fontSize: '13px', fontWeight: 500,
            boxShadow: '0 8px 24px rgba(0,0,0,0.25)', animation: 'nsFadeUp 0.2s ease-out', maxWidth: 'calc(100vw - 32px)',
          }}
        >
          {offline ? (
            <>
              <WifiOff size={16} />
              <span>You are offline. Check your internet connection — changes will not be saved until you reconnect.</span>
            </>
          ) : (
            <>
              <Loader2 size={16} style={{ animation: 'nsSpin 0.8s linear infinite', flexShrink: 0 }} />
              <span>Slow internet connection — still loading, please wait…</span>
            </>
          )}
        </div>
      )}
    </>
  );
}
