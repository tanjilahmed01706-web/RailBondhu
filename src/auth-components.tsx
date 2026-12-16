/* ---------- Shared Auth Components ---------- */
import React from 'react';
import { IconAlertCircle, IconEyeOff, IconEye, IconUser, IconMail, IconLock } from './icons';
import type { Lang } from './data';
import type { T } from './screens';

/* ---------- Official Google G brand mark ---------- */
export function GoogleMark({ size = 20 }: { size?: number }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" aria-hidden focusable="false">
      <path fill="#4285F4" d="M23.52 12.27c0-.79-.07-1.54-.2-2.27H12v4.3h6.46c-.28 1.5-1.12 2.77-2.39 3.62v3.01h3.87c2.26-2.09 3.58-5.17 3.58-8.66z" />
      <path fill="#34A853" d="M12 24c3.24 0 5.96-1.08 7.94-2.91l-3.87-3.01c-1.08.72-2.45 1.15-4.07 1.15-3.13 0-5.78-2.11-6.72-4.96H1.29v3.13C3.26 21.31 7.31 24 12 24z" />
      <path fill="#FBBC05" d="M5.28 14.27A7.2 7.2 0 0 1 4.9 12c0-.79.14-1.56.38-2.27V6.6H1.29A11.96 11.96 0 0 0 0 12c0 1.94.46 3.77 1.29 5.4l3.99-3.13z" />
      <path fill="#EA4335" d="M12 4.77c1.77 0 3.35.61 4.6 1.8l3.42-3.42C17.95 1.19 15.24 0 12 0 7.31 0 3.26 2.69 1.29 6.6l3.99 3.13C6.22 6.88 8.87 4.77 12 4.77z" />
    </svg>
  );
}

/* ---------- Text field ---------- */
export function AuthField({
  label, value, onChange, type = 'text', placeholder, icon, error, disabled, prefix, autoComplete,
}: {
  label: string; value: string; onChange: (v: string) => void; type?: string;
  placeholder?: string; icon?: React.ReactNode; error?: string; disabled?: boolean; prefix?: React.ReactNode; autoComplete?: string;
}) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
      <label style={{ fontSize: 11, fontWeight: 700, letterSpacing: '.06em', textTransform: 'uppercase', color: 'var(--text3)' }}>{label}</label>
      <div style={{ position: 'relative', display: 'flex', alignItems: 'center' }}>
        {icon && <div style={{ position: 'absolute', left: 12, color: 'var(--text3)' }}>{icon}</div>}
        {prefix && <div style={{ position: 'absolute', left: icon ? 38 : 12, display: 'flex', alignItems: 'center', gap: 6, color: 'var(--text)', fontSize: 14, fontWeight: 700, pointerEvents: 'none' }}>{prefix}</div>}
        <input
          type={type}
          value={value}
          onChange={e => onChange(e.target.value)}
          placeholder={placeholder}
          disabled={disabled}
          autoComplete={autoComplete}
          style={{
            flex: 1, minWidth: 0,
            padding: prefix ? (icon ? '10px 12px 10px 96px' : '10px 12px 10px 68px') : icon ? '10px 12px 10px 40px' : '10px 12px',
            border: error ? '1px solid var(--red)' : '1px solid var(--border)',
            borderRadius: 10, background: 'var(--surface)', color: 'var(--text)', fontSize: 14,
            outline: 'none',
          }}
        />
      </div>
      {error && <div style={{ fontSize: 11.5, color: 'var(--red)', marginTop: 2 }}><IconAlertCircle size={12} color="var(--red)" style={{ marginRight: 4 }} />{error}</div>}
    </div>
  );
}

/* ---------- Password field with show/hide ---------- */
export function AuthPasswordField({
  label, value, onChange, placeholder, error, disabled, strength, autoComplete,
}: {
  label: string; value: string; onChange: (v: string) => void; placeholder?: string;
  error?: string; disabled?: boolean; strength?: { score: number; label: string }; autoComplete?: string;
}) {
  const [visible, setVisible] = React.useState(false);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
      <label style={{ fontSize: 11, fontWeight: 700, letterSpacing: '.06em', textTransform: 'uppercase', color: 'var(--text3)' }}>{label}</label>
      <div style={{ position: 'relative', display: 'flex', alignItems: 'center' }}>
        <IconLock size={16} color="var(--teal)" style={{ position: 'absolute', left: 12 }} />
        <input
          type={visible ? 'text' : 'password'}
          value={value}
          onChange={e => onChange(e.target.value)}
          placeholder={placeholder}
          disabled={disabled}
          autoComplete={autoComplete}
          style={{
            flex: 1, minWidth: 0, padding: '10px 40px 10px 40px',
            border: error ? '1px solid var(--red)' : '1px solid var(--border)',
            borderRadius: 10, background: 'var(--surface)', color: 'var(--text)', fontSize: 14,
            outline: 'none',
          }}
        />
        <button
          onClick={() => setVisible(!visible)}
          style={{
            position: 'absolute', right: 10, background: 'none', border: 'none',
            color: 'var(--text3)', cursor: 'pointer', padding: 4, display: 'flex', alignItems: 'center', justifyContent: 'center',
          }}
          aria-label={visible ? 'Hide password' : 'Show password'}
        >
          {visible ? <IconEyeOff size={16} color="var(--teal)" /> : <IconEye size={16} color="var(--teal)" />}
        </button>
      </div>
      {error && <div style={{ fontSize: 11.5, color: 'var(--red)', marginTop: 2 }}><IconAlertCircle size={12} color="var(--red)" style={{ marginRight: 4 }} />{error}</div>}
      {strength && (
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginTop: 6 }}>
          <div style={{ flex: 1, height: 6, background: 'var(--surface2)', borderRadius: 3, overflow: 'hidden' }}>
            <div
              style={{
                height: '100%',
                width: `${Math.min(100, strength.score * 25)}%`,
                background: strength.score <= 1 ? 'var(--red)' : strength.score === 2 ? 'var(--amber)' : strength.score === 3 ? '#fbbf24' : 'var(--green)',
                borderRadius: 3,
                transition: 'width .3s, background .3s',
              }}
            />
          </div>
          <span style={{ fontSize: 11, fontWeight: 700, color: 'var(--text2)' }}>{strength.label}</span>
        </div>
      )}
    </div>
  );
}

/* ---------- Password strength meter ---------- */
export function passwordStrength(password: string): { score: number; label: string } {
  let score = 0;
  if (password.length >= 6) score++;
  if (password.length >= 8 && /[A-Z]/.test(password)) score++;
  if (/[0-9]/.test(password)) score++;
  if (/[^A-Za-z0-9]/.test(password)) score++;
  const labels = ['Weak', 'Fair', 'Good', 'Strong'];
  return { score: Math.min(score, 4), label: labels[Math.min(score, 3)] };
}

/* ---------- Consent row ---------- */
export function ConsentRow({
  checked, onChange, t, lang,
}: { checked: boolean; onChange: (v: boolean) => void; t: T; lang: Lang }) {
  return (
    <label style={{ display: 'flex', alignItems: 'flex-start', gap: 10, cursor: 'pointer', fontSize: 13, color: 'var(--text2)' }}>
      <input
        type="checkbox"
        checked={checked}
        onChange={e => onChange(e.target.checked)}
        style={{ width: 18, height: 18, marginTop: 2, accentColor: 'var(--teal)', flexShrink: 0 }}
      />
      <span style={{ flex: 1, minWidth: 0, lineHeight: 1.5 }}>
        {t('termsConsent')}
        <span style={{ color: 'var(--teal)', cursor: 'pointer', textDecoration: 'underline' }}>{` ${t('terms')} `}</span>
        <span style={{ color: 'var(--teal)', cursor: 'pointer', textDecoration: 'underline' }}>{t('privacy')}</span>
      </span>
    </label>
  );
}

/* ---------- Google button ---------- */
export function GoogleButton({ onClick, disabled, t, lang }: { onClick: () => void; disabled?: boolean; t: T; lang: Lang }) {
  return (
    <button
      onClick={onClick}
      disabled={disabled}
      className="btn-ghost"
      style={{
        display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 10,
        border: '1px solid var(--border)', width: '100%', padding: '12px',
        fontSize: 14, fontWeight: 700, color: 'var(--text)',
      }}
    >
      <GoogleMark />
      <span>{t('continueGoogle')}</span>
    </button>
  );
}

/* ---------- Validation message ---------- */
export function ValidationMessage({ message, type = 'error' }: { message: string; type?: 'error' | 'success' }) {
  return (
    <div style={{ display: 'flex', alignItems: 'flex-start', gap: 8, fontSize: 12.5, color: type === 'error' ? 'var(--red)' : 'var(--green)', marginTop: 6 }}>
      {type === 'error' ? <IconAlertCircle size={14} color="currentColor" /> : <IconMail size={14} color="currentColor" />}
      <span>{message}</span>
    </div>
  );
}

/* ---------- Divider with text ---------- */
export function Divider({ text }: { text: string }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 12, margin: 16, color: 'var(--text3)', fontSize: 11, fontWeight: 700, letterSpacing: '.08em', textTransform: 'uppercase' }}>
      <span style={{ flex: 1, borderTop: '1px solid var(--border)' }} />
      <span>{text}</span>
      <span style={{ flex: 1, borderTop: '1px solid var(--border)' }} />
    </div>
  );
}

/* ---------- Auth card wrapper ---------- */
export function AuthCard({ children }: { children: React.ReactNode }) {
  return (
    <div className="card fade-up" style={{ padding: 24, display: 'flex', flexDirection: 'column', gap: 16 }}>{children}</div>
  );
}

/* ---------- Avatar upload ---------- */
export function AvatarUpload({
  src, onChange, disabled,
}: { src: string | null; onChange: (file: File) => void; disabled?: boolean }) {
  const [preview, setPreview] = React.useState<string | null>(null);
  const handleFile = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    if (file.size > 5 * 1024 * 1024) {
      alert('File too large (max 5MB)');
      return;
    }
    if (!file.type.startsWith('image/')) {
      alert('Please select an image file');
      return;
    }
    setPreview(URL.createObjectURL(file));
    onChange(file);
  };
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 12 }}>
      <div style={{ position: 'relative', width: 96, height: 96, borderRadius: 50, overflow: 'hidden', background: 'var(--surface2)', border: '1px solid var(--border)' }}>
        <img src={preview ?? src ?? 'data:image/svg+xml;utf8,<svg xmlns=%22http://www.w3.org/2000/svg%22 width=%2296%22 height=%2296%22><circle cx=%2248%22 cy=%2248%22 r=%2240%22 fill=%22%23e8f4f1%22/><text x=%2250%22 y=%2255%22 font-size=%2232%22 text-anchor=%22middle%22 fill=%22%2300bfa6%22>R</text></svg>'} alt="Avatar" style={{ width: '100%', height: '100%', objectFit: 'cover' }} />
        {!disabled && (
          <button
            onClick={() => document.getElementById('avatar-input')?.click()}
            style={{
              position: 'absolute', bottom: 4, right: 4, width: 32, height: 32, borderRadius: 50,
              background: 'var(--teal)', color: '#fff', display: 'flex', alignItems: 'center', justifyContent: 'center',
              boxShadow: '0 4px 12px rgba(0,191,166,.4)', border: 'none', cursor: 'pointer',
            }}
            aria-label="Change photo"
          >
            <Plus size={16} />
          </button>
        )}
      </div>
      {!disabled && <input id="avatar-input" type="file" accept="image/*" onChange={handleFile} style={{ display: 'none' }} />}
      {disabled && <span style={{ fontSize: 11, color: 'var(--text3)' }}>Photo upload unavailable</span>}
    </div>
  );
}

function Plus({ size = 16 }: { size?: number }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round">
      <line x1="12" y1="5" x2="12" y2="19" /><line x1="5" y1="12" x2="19" y2="12" />
    </svg>
  );
}
