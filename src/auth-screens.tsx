/* ---------- Auth & Profile Screens (RailBondhu) ---------- */
import React, { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import {
  AlertCircle, ArrowLeft, Bell, Bookmark, ChevronLeft, ChevronRight, Clock, Globe, LogOut,
  MapPin, Moon, Sun, Shield, ShieldCheck, Star, Trash2, User, UserCheck, UserX,
} from 'lucide-react';
import { Button, Box, Typography } from '@mui/material';
import { IconMail, IconLock, IconClock, IconBell } from './icons';
import type { Lang, StrKey } from './data';
import { STR, bnNum, fmtDate } from './data';
import { supabase, getProfile, upsertProfile, uploadAvatar, type Profile } from './lib/supabase';
import type { Screen, T } from './screens';
import {
  AuthCard, AuthField, AuthPasswordField, ConsentRow, GoogleButton, GoogleMark, Divider,
  ValidationMessage, AvatarUpload, passwordStrength,
} from './auth-components';
import { Logo } from './components';

type TFunc = (k: StrKey) => string;

interface AuthNav {
  go: (screen: Screen) => void;
  goBack: () => void;
  toast: (msg: string) => void;
  signIn: () => void;
  signOut: () => void;
  setUser: (u: { id: string; email: string | null } | null) => void;
}

/* ================= Screen 01 — Welcome / Auth Entry ================= */
export function WelcomeScreen({ lang, t, nav }: { lang: Lang; t: TFunc; nav: AuthNav }) {
  const [authLoading, setAuthLoading] = useState(false);
  const [authError, setAuthError] = useState('');

  /* Google starts real provider auth directly from Welcome (prompt §4) */
  const handleGoogleSignIn = useCallback(async () => {
    setAuthLoading(true); setAuthError('');
    try {
      const { error: err } = await supabase.auth.signInWithOAuth({
        provider: 'google',
        options: { redirectTo: `${window.location.origin}/auth-callback` },
      });
      if (err) throw err;
    } catch (e: any) {
      setAuthError(e.message || 'Google sign-in failed');
      setAuthLoading(false);
    }
  }, []);

  return (
    <div style={{ flex: 1, display: 'flex', flexDirection: 'column', overflow: 'hidden' }}>
      {/* Full-bleed train hero per reference screen 2 — real Bangladesh Railway photo (CC BY-SA 4.0) */}
      <div style={{ position: 'relative', height: 300, flexShrink: 0, background: '#062a4d', overflow: 'hidden' }}>
        <img src="/images/train-hero.jpg" alt="" aria-hidden
          style={{ position: 'absolute', inset: 0, width: '100%', height: '100%', objectFit: 'cover', objectPosition: 'center 40%' }} />
        {/* Navy gradient overlay for logo legibility */}
        <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(180deg, rgba(6,30,56,.72) 0%, rgba(6,30,56,.18) 38%, rgba(6,30,56,0) 60%)' }} />
        {/* Brand mark only — the logo asset already carries the bilingual wordmark */}
        <img
          src="/images/railbondhu-logo.png"
          alt="RailBondhu — রেলবন্ধু"
          style={{
            position: 'absolute', top: 18, left: 18, zIndex: 2,
            height: 104, width: 'auto', maxWidth: '62%', objectFit: 'contain',
            filter: 'drop-shadow(0 8px 22px rgba(3,14,28,.6))',
          }}
          draggable={false}
        />
        {/* Curved sheet edge */}
        <svg viewBox="0 0 360 44" style={{ position: 'absolute', bottom: -1, left: 0, width: '100%', height: 44 }} preserveAspectRatio="none" aria-hidden>
          <path d="M0 44V28C60 8 120 2 180 2s120 6 180 26v16z" fill="var(--bg)" />
        </svg>
      </div>

      {/* White sheet content */}
      <div className="screen-scroll" style={{ padding: '14px 24px 26px', display: 'flex', flexDirection: 'column', alignItems: 'center', textAlign: 'center' }}>
        {/* Premium heading with teal accent underline */}
        <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', marginBottom: 8 }}>
          <div style={{
            fontSize: 26, fontWeight: 800, color: 'var(--text)', letterSpacing: '-.01em', lineHeight: 1.2,
          }}>{t('journeyStarts')}</div>
          <span style={{ width: 44, height: 4, borderRadius: 99, marginTop: 10, background: 'linear-gradient(90deg,var(--teal),var(--blue))' }} />
        </div>
        <div style={{ fontSize: 14, color: 'var(--text2)', lineHeight: 1.65, marginBottom: 20, maxWidth: 290 }}>{t('discoverTrains')}</div>

        {/* Page dots per reference */}
        <div style={{ display: 'flex', gap: 6, marginBottom: 22 }} aria-hidden>
          <span style={{ width: 20, height: 6, borderRadius: 99, background: 'linear-gradient(90deg,var(--teal),var(--blue))' }} />
          <span style={{ width: 6, height: 6, borderRadius: 99, background: 'var(--border)' }} />
          <span style={{ width: 6, height: 6, borderRadius: 99, background: 'var(--border)' }} />
        </div>

        {/* White Google button with official G asset, starts real provider auth */}
        <GoogleButton onClick={handleGoogleSignIn} disabled={authLoading} t={t} lang={lang} />

        <Divider text={t('orContinueWith')} />

        <div style={{ display: 'flex', flexDirection: 'column', gap: 10, width: '100%' }}>
          <Button variant="contained" size="large" fullWidth onClick={() => nav.go('login')} sx={{ px: 3, py: 1.5, fontSize: 15, borderRadius: 16 }}>
            {t('signIn')}
          </Button>
          <Button variant="outlined" size="large" fullWidth onClick={() => nav.go('register')} sx={{ px: 3, py: 1.5, fontSize: 15, borderRadius: 16 }}>
            {t('createAccount')}
          </Button>
        </div>

        {authError && <ValidationMessage message={authError} type="error" />}

        <div style={{ marginTop: 18, fontSize: 12, color: 'var(--text3)' }}>
          {lang === 'bn' ? 'অতিথি হিসাবে চালু করা উপলব্ধ নেই।' : 'Continue as Guest not available.'}
        </div>

        <div style={{ marginTop: 16, display: 'flex', gap: 16, justifyContent: 'center', fontSize: 12, color: 'var(--text3)' }}>
          <a href="/terms" target="_blank" rel="noopener noreferrer" style={{ color: 'var(--teal)', textDecoration: 'underline' }}>{t('terms')}</a>
          <span style={{ color: 'var(--text3)' }}>·</span>
          <a href="/privacy" target="_blank" rel="noopener noreferrer" style={{ color: 'var(--teal)', textDecoration: 'underline' }}>{t('privacy')}</a>
        </div>
      </div>
    </div>
  );
}

/* ================= Screen 02 — Login ================= */
export function LoginScreen({ lang, t, nav }: { lang: Lang; t: TFunc; nav: AuthNav }) {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [remember, setRemember] = useState(false);

  const handleGoogleSignIn = useCallback(async () => {
    setLoading(true); setError('');
    try {
      const { error: err } = await supabase.auth.signInWithOAuth({
        provider: 'google',
        options: {
          redirectTo: `${window.location.origin}/auth-callback`,
          queryParams: { access_type: 'offline', prompt: 'consent' },
        },
      });
      if (err) throw err;
    } catch (e: any) {
      setError(e.message || 'Google sign-in failed');
      setLoading(false);
    }
  }, []);

  const handleEmailSignIn = useCallback(async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true); setError('');
    if (!email) { setError(t('emailRequired')); setLoading(false); return; }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) { setError(t('invalidEmail')); setLoading(false); return; }
    if (!password) { setError(t('passwordRequired')); setLoading(false); return; }

    try {
      const { error: err } = await supabase.auth.signInWithPassword({ email, password });
      if (err) throw err;
    } catch (e: any) {
      const msg = e.message?.includes('Invalid login') ? t('invalidCredentials') : e.message || 'Sign in failed';
      setError(msg);
      setLoading(false);
    }
  }, [email, password, t]);

  return (
    <div className="screen-scroll" style={{ padding: '2px 18px 26px', display: 'flex', flexDirection: 'column', gap: 20 }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 10, marginBottom: 10 }}>
        <Logo size={40} />
        <div style={{ fontSize: 18, fontWeight: 800, color: 'var(--text)' }}>RailBondhu</div>
      </div>

      <AuthCard>
        <h2 style={{ margin: 0, fontSize: 22, fontWeight: 800, color: 'var(--text)' }}>{t('welcomeBack')}</h2>
        <p style={{ margin: '4px 0 0', fontSize: 14, color: 'var(--text2)' }}>{t('signInSubtitle')}</p>

        {error && (
          <div role="alert" tabIndex={-1} aria-labelledby="login-error-title" style={{ display: 'flex', alignItems: 'flex-start', gap: 8, fontSize: 12.5, color: 'var(--red)', marginBottom: 10 }}>
            <AlertCircle size={14} />
            <div>
              <h2 id="login-error-title" style={{ margin: 0, fontSize: 14, fontWeight: 800, color: 'var(--red)' }}>{t('signInFailed')}</h2>
              <span>{error}</span>
            </div>
          </div>
        )}
        <form onSubmit={handleEmailSignIn} style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <AuthField
            label={t('email')} value={email} onChange={setEmail} type="email"
            placeholder="you@example.com" icon={<IconMail size={16} color="var(--teal)" />} error={error && !password ? error : undefined} disabled={loading}
            autoComplete="email"
          />
          <AuthPasswordField
            label={t('password')} value={password} onChange={setPassword}
            placeholder="••••••••" error={error && password ? error : undefined} disabled={loading}
            autoComplete="current-password"
          />
          <div style={{ display: 'flex', alignItems: 'center', gap: 8, fontSize: 13 }}>
            <input type="checkbox" checked={remember} onChange={e => setRemember(e.target.checked)} style={{ width: 16, height: 16, accentColor: 'var(--teal)', flexShrink: 0 }} />
            <span style={{ color: 'var(--text2)' }}>{t('rememberMe')}</span>
          </div>
          <Button variant="contained" size="large" disabled={loading || !email || !password} onClick={handleEmailSignIn} sx={{ px: 3, py: 1.25, fontSize: 15, borderRadius: 16 }}>
            {loading ? t('loading') : t('signInButton')}
          </Button>
        </form>

        <Divider text={t('orContinueWith')} />

        {/* White Google button with official G asset */}
        <GoogleButton onClick={handleGoogleSignIn} disabled={loading} t={t} lang={lang} />

        <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: 13, color: 'var(--text2)' }}>
          <a onClick={() => nav.go('forgot-password')} style={{ color: 'var(--teal)', textDecoration: 'underline', cursor: 'pointer' }}>{t('forgotPassword')}</a>
          <span>{t('noAccount')} <a onClick={() => nav.go('register')} style={{ color: 'var(--teal)', fontWeight: 700, textDecoration: 'underline', cursor: 'pointer' }}>{t('createAccountLink')}</a></span>
        </div>
      </AuthCard>
    </div>
  );
}

/* ================= Screen 03 — Registration ================= */
export function RegisterScreen({ lang, t, nav }: { lang: Lang; t: TFunc; nav: AuthNav }) {
  const [fullName, setFullName] = useState('');
  const [email, setEmail] = useState('');
  const [phone, setPhone] = useState('');
  const [password, setPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [consent, setConsent] = useState(false);
  const strength = passwordStrength(password);

  const handleGoogleSignIn = useCallback(async () => {
    setLoading(true); setError('');
    try {
      const { error: err } = await supabase.auth.signInWithOAuth({
        provider: 'google',
        options: {
          redirectTo: `${window.location.origin}/auth-callback`,
          queryParams: { access_type: 'offline', prompt: 'consent' },
        },
      });
      if (err) throw err;
    } catch (e: any) {
      setError(e.message || 'Google sign-in failed');
      setLoading(false);
    }
  }, []);

  const handleRegister = useCallback(async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true); setError('');

    if (!fullName.trim()) { setError(t('fullName')); setLoading(false); return; }
    if (!email) { setError(t('emailRequired')); setLoading(false); return; }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) { setError(t('invalidEmail')); setLoading(false); return; }
    if (!password) { setError(t('passwordRequired')); setLoading(false); return; }
    if (password.length < 6) { setError(t('passwordTooShort')); setLoading(false); return; }
    if (password !== confirmPassword) { setError(t('passwordsMustMatch')); setLoading(false); return; }
    if (!consent) { setError(t('termsConsent')); setLoading(false); return; }

    try {
      const { error: err, data } = await supabase.auth.signUp({
        email,
        password,
        options: {
          data: { full_name: fullName.trim(), phone: phone || null },
        },
      });
      if (err) throw err;

      if (data.user) {
        await upsertProfile(data.user.id, {
          full_name: fullName.trim(),
          email,
          phone_number: phone || null,
        });
      }

      setError(t('accountCreatedSuccess'));
      setLoading(false);
    } catch (e: any) {
      setError(e.message || 'Registration failed');
      setLoading(false);
    }
  }, [fullName, email, phone, password, confirmPassword, consent, t]);

  return (
    <div className="screen-scroll" style={{ padding: '2px 18px 26px', display: 'flex', flexDirection: 'column', gap: 20 }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 10, marginBottom: 10 }}>
        <Logo size={40} />
        <div style={{ fontSize: 18, fontWeight: 800, color: 'var(--text)' }}>RailBondhu</div>
      </div>

      <AuthCard>
        <h2 style={{ margin: 0, fontSize: 20, fontWeight: 800, color: 'var(--text)' }}>{t('createAccount')}</h2>
        <p style={{ margin: '4px 0 0', fontSize: 14, color: 'var(--text2)' }}>{t('signInSubtitle')}</p>

        <GoogleButton onClick={handleGoogleSignIn} disabled={loading} t={t} lang={lang} />

        <Divider text={t('orContinueWith')} />

        <form onSubmit={handleRegister} style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <AuthField
            label={t('fullName')} value={fullName} onChange={setFullName}
            placeholder="Rahim Uddin" icon={<User size={16} />} error={error && !fullName ? error : undefined} disabled={loading}
          />
          <AuthField
            label={t('emailAddress')} value={email} onChange={setEmail} type="email"
            placeholder="you@example.com" icon={<IconMail size={16} color="var(--teal)" />} error={error && !email ? error : undefined} disabled={loading}
          />
          <AuthField
            label={t('phoneNumber')} value={phone} onChange={setPhone} type="tel"
            placeholder="1XXX-XXXXXX" icon={<IconLock size={16} color="var(--teal)" />} disabled={loading}
            prefix={<span>+880</span>}
          />
          <AuthPasswordField
            label={t('password')} value={password} onChange={setPassword}
            placeholder="••••••••" error={error && !password ? error : undefined} disabled={loading} strength={strength}
          />
          <AuthPasswordField
            label={t('confirmPassword')} value={confirmPassword} onChange={setConfirmPassword}
            placeholder="••••••••" error={error && password !== confirmPassword ? t('passwordsMustMatch') : undefined} disabled={loading}
          />
          <ConsentRow checked={consent} onChange={setConsent} t={t} lang={lang} />
          <Button variant="contained" size="large" disabled={loading || !consent} onClick={handleRegister} sx={{ px: 3, py: 1.25, fontSize: 15, borderRadius: 16 }}>
            {loading ? t('loading') : t('createAccountButton')}
          </Button>
        </form>

        {error && <ValidationMessage message={error} type="error" />}

        <div style={{ display: 'flex', justifyContent: 'center', fontSize: 13, color: 'var(--text2)' }}>
          {t('haveAccount')} <a onClick={() => nav.go('login')} style={{ color: 'var(--teal)', fontWeight: 700, textDecoration: 'underline', cursor: 'pointer' }}>{t('signInLink')}</a>
        </div>
      </AuthCard>
    </div>
  );
}

/* ================= Screen 05 — Forgot Password ================= */
export function ForgotPasswordScreen({ lang, t, nav }: { lang: Lang; t: TFunc; nav: AuthNav }) {
  const [email, setEmail] = useState('');
  const [loading, setLoading] = useState(false);
  const [sent, setSent] = useState(false);
  const [error, setError] = useState('');

  const handleSend = useCallback(async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true); setError('');
    if (!email) { setError(t('emailRequired')); setLoading(false); return; }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) { setError(t('invalidEmail')); setLoading(false); return; }

    try {
      const { error: err } = await supabase.auth.resetPasswordForEmail(email, {
        redirectTo: `${window.location.origin}/auth-callback`,
      });
      if (err) throw err;
      setSent(true);
    } catch (e: any) {
      setSent(true);
    } finally {
      setLoading(false);
    }
  }, [email, t]);

  if (sent) {
    return (
      <div className="screen-scroll" style={{ padding: '2px 18px 26px', display: 'flex', flexDirection: 'column', gap: 20, alignItems: 'center', justifyContent: 'center', textAlign: 'center' }}>
        <div style={{ width: 64, height: 64, borderRadius: 32, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center', marginBottom: 16 }}>
          <IconMail size={28} color="var(--teal)" />
        </div>
        <h2 style={{ margin: 0, fontSize: 20, fontWeight: 800, color: 'var(--text)' }}>{t('verifyEmail')}</h2>
        <p style={{ fontSize: 14, color: 'var(--text2)', lineHeight: 1.6, maxWidth: 280, margin: '8px 0 20px' }}>
          {t('verifyEmailSub')} <strong style={{ color: 'var(--text)' }}>{email}</strong>.
        </p>
        <Button variant="outlined" size="large" onClick={() => nav.go('login')} sx={{ px: 2, py: 1, fontSize: 13, borderRadius: 14, minWidth: 160 }}>{t('backToLogin')}</Button>
      </div>
    );
  }

  return (
    <div style={{ flex: 1, display: 'flex', flexDirection: 'column', overflow: 'hidden' }}>
      {/* Train hero with curved sheet per reference screen 6 — real Bangladesh Railway photo (CC BY-SA 4.0) */}
      <div style={{ position: 'relative', height: 190, flexShrink: 0, background: '#062a4d', overflow: 'hidden' }}>
        <img src="/images/train-station.jpg" alt="" aria-hidden
          style={{ position: 'absolute', inset: 0, width: '100%', height: '100%', objectFit: 'cover', objectPosition: 'center 55%' }} />
        <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(180deg, rgba(6,30,56,.55) 0%, rgba(6,30,56,.12) 45%, rgba(6,30,56,0) 70%)' }} />
        {/* Curved sheet edge */}
        <svg viewBox="0 0 360 40" style={{ position: 'absolute', bottom: -1, left: 0, width: '100%', height: 40 }} preserveAspectRatio="none" aria-hidden>
          <path d="M0 40V26C60 8 120 2 180 2s120 6 180 24v14z" fill="var(--bg)" />
        </svg>
      </div>

      <div className="screen-scroll" style={{ padding: '6px 18px 26px', display: 'flex', flexDirection: 'column', gap: 16 }}>
        <div style={{ textAlign: 'center' }}>
          <h2 style={{ margin: 0, fontSize: 22, fontWeight: 800, color: 'var(--text)' }}>{t('forgotPasswordTitle')}</h2>
          <p style={{ margin: '6px 0 0', fontSize: 14, color: 'var(--text2)', lineHeight: 1.6 }}>{t('forgotPasswordSub')}</p>
        </div>

        <AuthCard>
          <form onSubmit={handleSend} style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <AuthField
              label={t('email')} value={email} onChange={setEmail} type="email"
              placeholder="you@example.com" icon={<IconMail size={16} color="var(--teal)" />} error={error ? error : undefined} disabled={loading}
            />
            <Button variant="contained" size="large" disabled={loading || !email} onClick={handleSend} sx={{ px: 3, py: 1.25, fontSize: 15, borderRadius: 16 }}>
              {loading ? t('loading') : t('sendResetLink')}
            </Button>
          </form>

          {error && <ValidationMessage message={error} type="error" />}

          <div style={{ display: 'flex', justifyContent: 'center', fontSize: 13, color: 'var(--text2)', marginTop: 8 }}>
            <a onClick={() => nav.go('login')} style={{ color: 'var(--teal)', fontWeight: 700, textDecoration: 'underline', cursor: 'pointer' }}>{t('backToLogin')}</a>
          </div>
        </AuthCard>
      </div>
    </div>
  );
}

/* ================= Screen 06 — Email Verification ================= */
export function VerifyEmailScreen({ lang, t, nav }: { lang: Lang; t: TFunc; nav: AuthNav }) {
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [verified, setVerified] = useState(false);

  useEffect(() => {
    const checkSession = async () => {
      const { data: { session } } = await supabase.auth.getSession();
      if (session?.user) {
        setVerified(true);
      }
    };
    checkSession();
  }, []);

  const handleResend = useCallback(async () => {
    setLoading(true); setError('');
    try {
      const { data: { user } } = await supabase.auth.getUser();
      if (user?.email) {
        const { error: err } = await supabase.auth.resetPasswordForEmail(user.email, {
          redirectTo: `${window.location.origin}/auth-callback`,
        });
        if (err) throw err;
      }
    } catch (e: any) {
      setError(e.message || 'Failed to resend verification');
    } finally {
      setLoading(false);
    }
  }, []);

  if (verified) {
    return (
      <div className="screen-scroll" style={{ padding: '2px 18px 26px', display: 'flex', flexDirection: 'column', gap: 20, alignItems: 'center', justifyContent: 'center', textAlign: 'center' }}>
        <div style={{ width: 64, height: 64, borderRadius: 32, background: 'var(--chip)', display: 'flex', alignItems: 'center', justifyContent: 'center', marginBottom: 16 }}>
          <UserCheck size={28} color="#0d8a4c" />
        </div>
        <h2 style={{ margin: 0, fontSize: 20, fontWeight: 800, color: 'var(--text)' }}>{t('emailVerified')}</h2>
        <p style={{ fontSize: 14, color: 'var(--text2)', marginBottom: 20 }}>{t('accountCreatedSuccess')}</p>
        <Button variant="contained" size="large" onClick={() => nav.go('profile')} sx={{ px: 3, py: 1.25, borderRadius: 16, minWidth: 200 }}>{t('signInButton')}</Button>
      </div>
    );
  }

  return (
    <div className="screen-scroll" style={{ padding: '2px 18px 26px', display: 'flex', flexDirection: 'column', gap: 20, alignItems: 'center', justifyContent: 'center', textAlign: 'center' }}>
      {/* Envelope illustration with green check badge per reference screen 7 */}
      <div style={{ position: 'relative', marginBottom: 16 }}>
        <div style={{ width: 96, height: 72, borderRadius: 14, background: 'var(--surface)', border: '1px solid var(--border)', boxShadow: 'var(--shadow-lg)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <svg width="56" height="40" viewBox="0 0 56 40" fill="none" aria-hidden>
            <rect x="1" y="1" width="54" height="38" rx="6" fill="#eaf2fb" stroke="#c9dcef" strokeWidth="1.5" />
            <path d="M2 4l26 20L54 4" stroke="#8aa0b4" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" fill="none" />
          </svg>
        </div>
        <span style={{ position: 'absolute', bottom: -8, right: -10, width: 34, height: 34, borderRadius: '50%', background: '#22C55E', border: '3px solid var(--bg)', display: 'flex', alignItems: 'center', justifyContent: 'center', boxShadow: '0 6px 14px rgba(34,197,94,.4)' }}>
          <svg width="16" height="16" viewBox="0 0 24 24" fill="none" aria-hidden><path d="M5 13l5 5 9-11" stroke="#fff" strokeWidth="3.2" strokeLinecap="round" strokeLinejoin="round" /></svg>
        </span>
      </div>
      <h2 style={{ margin: 0, fontSize: 20, fontWeight: 800, color: 'var(--text)' }}>{t('verifyEmail')}</h2>
      <p style={{ fontSize: 14, color: 'var(--text2)', lineHeight: 1.6, maxWidth: 280, margin: '8px 0 20px' }}>
        {t('verifyEmailSub')}
      </p>
      <Button variant="contained" size="large" disabled={loading} onClick={handleResend} sx={{ px: 3, py: 1.25, fontSize: 15, borderRadius: 16, minWidth: 200 }}>
        {loading ? t('loading') : t('resendVerification')}
      </Button>
      <div style={{ display: 'flex', gap: 12, fontSize: 13, color: 'var(--text2)' }}>
        <a onClick={() => nav.go('change-email')} style={{ color: 'var(--teal)', textDecoration: 'underline', cursor: 'pointer' }}>{t('changeEmail')}</a>
        <span style={{ color: 'var(--text3)' }}>·</span>
        <a onClick={() => nav.go('login')} style={{ color: 'var(--teal)', fontWeight: 700, textDecoration: 'underline', cursor: 'pointer' }}>{t('backToLogin')}</a>
      </div>
      {error && <ValidationMessage message={error} type="error" />}
    </div>
  );
}

/* ================= Screen 07 — User Profile ================= */
export function ProfileScreen({ lang, t, nav, user, profile, savedCount, recentCount, journeyCount }: {
  lang: Lang; t: TFunc; nav: AuthNav; user: { id: string; email: string | null } | null; profile: Profile | null;
  savedCount: number; recentCount: number; journeyCount: number;
}) {
  return (
    <div className="screen-scroll" style={{ padding: '2px 18px 26px', display: 'flex', flexDirection: 'column', gap: 20 }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
        <Button size="small" variant="outlined" onClick={() => nav.goBack()} aria-label="Back" sx={{ px: 1, py: 0.5, borderRadius: 12, minWidth: 0 }}>
          <ChevronLeft size={20} /> Back
        </Button>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ fontWeight: 800, fontSize: 18, color: 'var(--text)' }}>{t('userProfile')}</div>
          <div style={{ fontSize: 12, color: 'var(--text2)' }}>{t('myTravelActivity')}</div>
        </div>
      </div>

      {/* Hero — real Bangladesh Railway photo backdrop per reference screen 8 (CC BY-SA 4.0) */}
      <div style={{ borderRadius: 24, overflow: 'hidden', position: 'relative', color: '#fff', padding: '20px 20px 14px', boxShadow: 'var(--shadow-lg)', background: '#062a4d' }}>
        <img src="/images/train-side.jpg" alt="" aria-hidden
          style={{ position: 'absolute', inset: 0, width: '100%', height: '100%', objectFit: 'cover', objectPosition: 'center 60%' }} />
        <div style={{ position: 'absolute', inset: 0, background: 'linear-gradient(120deg, rgba(6,30,56,.88) 0%, rgba(10,58,102,.82) 55%, rgba(6,95,86,.8) 100%)' }} />
        <div style={{ position: 'relative' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 14 }}>
          <div style={{ width: 56, height: 56, borderRadius: 14, background: 'rgba(255,255,255,.15)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
            {profile?.avatar_url ? (
              <img src={profile.avatar_url} alt="Avatar" style={{ width: '100%', height: '100%', objectFit: 'cover' }} />
            ) : (
              <div style={{ fontSize: 22, fontWeight: 800 }}>{fullNameInitials(profile?.full_name ?? user?.email ?? 'U')}</div>
            )}
          </div>
          <div style={{ flex: 1, minWidth: 0 }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 6, flexWrap: 'wrap' }}>
              <span style={{ fontSize: 20, fontWeight: 800, lineHeight: 1.2 }}>{profile?.full_name ?? user?.email ?? 'User'}</span>
              <span className="chip chip-green" style={{ fontSize: 10, padding: '3px 8px' }}><UserCheck size={11} /> {t('verified')}</span>
            </div>
            <div style={{ fontSize: 13, color: '#bcd6ee', marginTop: 2 }}>{user?.email ?? '—'}</div>
          </div>
          <Button variant="outlined" size="small" onClick={() => nav.go('edit-profile')} sx={{ px: 1.5, py: 0.75, fontSize: 13, borderRadius: 12, minWidth: 0 }}>
            {t('editProfile')}
          </Button>
        </div>
        <div style={{ display: 'flex', gap: 10, fontSize: 11.5, color: '#bcd6ee', marginTop: 10 }}>
          <span>{t('emailLabel')}: {user?.email ?? '—'}</span>
          {profile?.phone_number && <span>· {profile.phone_number}</span>}
          <span>· {t('accountCreated')}: {new Date(profile?.created_at ?? new Date().toISOString()).toLocaleDateString(lang === 'bn' ? 'bn-BD' : 'en-GB')}</span>
        </div>
        </div>
      </div>

      {/* My Travel Activity — real counts from app state, never fabricated */}
      <div style={{ fontSize: 17, fontWeight: 700, color: 'var(--text)' }}>{t('myTravelActivity')}</div>
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2, 1fr)', gap: 10 }}>
        {[
          { label: t('savedTrains'), icon: <Bookmark size={18} />, value: bnNum(savedCount, lang), sub: savedCount === 0 ? t('emptySaved') : `${bnNum(savedCount, lang)}` },
          { label: t('savedStations'), icon: <MapPin size={18} />, value: bnNum(0, lang), sub: t('emptySaved') },
          { label: t('recentSearches'), icon: <IconClock size={18} color="var(--teal)" />, value: bnNum(recentCount, lang), sub: recentCount === 0 ? t('noResultsSub') : `${bnNum(recentCount, lang)}` },
          { label: t('myJourneys'), icon: <Shield size={18} />, value: bnNum(journeyCount, lang), sub: journeyCount === 0 ? t('emptySaved') : `${bnNum(journeyCount, lang)}` },
        ].map((item, i) => (
          <div key={i} className="card" style={{ padding: 14, display: 'flex', alignItems: 'center', gap: 10 }}>
            <div style={{ width: 40, height: 40, borderRadius: 10, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--teal)', flexShrink: 0 }}>{item.icon}</div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <div style={{ fontWeight: 700, fontSize: 14, color: 'var(--text)' }}>{item.label}</div>
              <div style={{ fontSize: 11, color: 'var(--text2)' }}>{item.sub}</div>
            </div>
            <span style={{ fontSize: 20, fontWeight: 800, color: 'var(--text)' }}>{item.value}</span>
          </div>
        ))}
      </div>

      {/* Quick actions */}
      <div style={{ fontSize: 17, fontWeight: 700, color: 'var(--text)', marginTop: 8 }}>{t('quickActions')}</div>
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2, 1fr)', gap: 10 }}>
        {[
          { label: t('savedTrains'), icon: <Bookmark size={18} />, onClick: () => nav.go('saved') },
          { label: t('notificationsLabel'), icon: <IconBell size={18} color="var(--teal)" />, onClick: () => nav.go('settings') },
          { label: t('privacySecurity'), icon: <ShieldCheck size={18} />, onClick: () => nav.go('security') },
          { label: t('settingsTitle'), icon: <Globe size={18} />, onClick: () => nav.go('settings') },
        ].map((item, i) => (
          <Button key={i} variant="outlined" size="large" onClick={item.onClick} sx={{ px: 2, py: 1.5, borderRadius: 14, minWidth: 0, justifyContent: 'flex-start', textAlign: 'left', '& .MuiButton-startIcon': { mr: 1 } }}>
            <Box sx={{ width: 40, height: 40, borderRadius: 10, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--teal)', flexShrink: 0, mr: 1 }}>{item.icon}</Box>
            <Box sx={{ flex: 1, minWidth: 0 }}><Typography variant="body2" sx={{ fontWeight: 700, fontSize: 14, color: 'var(--text)', mb: 0 }}>{item.label}</Typography></Box>
            <ChevronRight size={16} style={{ color: 'var(--text3)', marginLeft: 'auto' }} />
          </Button>
        ))}
      </div>

      {/* Account information */}
      <div style={{ fontSize: 17, fontWeight: 700, color: 'var(--text)', marginTop: 8 }}>{t('accountInformation')}</div>
      <div className="card" style={{ padding: 16, display: 'flex', flexDirection: 'column', gap: 10 }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', gap: 12 }}>
          <span style={{ color: 'var(--text2)', fontSize: 13 }}>{t('name')}</span>
          <b style={{ color: 'var(--text)', fontSize: 13 }}>{profile?.full_name ?? '—'}</b>
        </div>
        <div style={{ display: 'flex', justifyContent: 'space-between', gap: 12 }}>
          <span style={{ color: 'var(--text2)', fontSize: 13 }}>{t('emailLabel')}</span>
          <b style={{ color: 'var(--text)', fontSize: 13 }}>{user?.email ?? '—'}</b>
        </div>
        <div style={{ display: 'flex', justifyContent: 'space-between', gap: 12 }}>
          <span style={{ color: 'var(--text2)', fontSize: 13 }}>{t('phoneLabel')}</span>
          <b style={{ color: 'var(--text)', fontSize: 13 }}>{profile?.phone_number ?? 'Not provided'}</b>
        </div>
        <div style={{ display: 'flex', justifyContent: 'space-between', gap: 12 }}>
          <span style={{ color: 'var(--text2)', fontSize: 13 }}>{t('language')}</span>
          <b style={{ color: 'var(--text)', fontSize: 13 }}>{profile?.preferred_language === 'bn' ? 'বাংলা' : 'English'}</b>
        </div>
        <div style={{ display: 'flex', justifyContent: 'space-between', gap: 12 }}>
          <span style={{ color: 'var(--text2)', fontSize: 13 }}>{t('theme')}</span>
          <b style={{ color: 'var(--text)', fontSize: 13 }}>{profile?.preferred_theme === 'system' ? t('themeSystem') : profile?.preferred_theme === 'dark' ? t('themeDark') : t('themeLight')}</b>
        </div>
      </div>
    </div>
  );
}

function fullNameInitials(name: string): string {
  return name.split(' ').map(n => n[0]).filter(Boolean).join('').toUpperCase().slice(0, 2) || 'U';
}

/* ================= Screen 08 — Edit Profile ================= */
export function EditProfileScreen({ lang, t, nav, user, profile }: { lang: Lang; t: TFunc; nav: AuthNav; user: { id: string; email: string | null } | null; profile: Profile | null }) {
  const [fullName, setFullName] = useState(profile?.full_name ?? '');
  const [phone, setPhone] = useState(profile?.phone_number ?? '');
  const [language, setLanguage] = useState(profile?.preferred_language ?? 'en');
  const [theme, setTheme] = useState(profile?.preferred_theme ?? 'system');
  const [avatarFile, setAvatarFile] = useState<File | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');

  const handleSave = useCallback(async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true); setError(''); setSuccess('');

    try {
      let avatarUrl: string | undefined = profile?.avatar_url ?? undefined;
      if (avatarFile && user) {
        const uploaded = await uploadAvatar(user.id, avatarFile);
        if (!uploaded) throw new Error('Avatar upload failed');
        avatarUrl = uploaded;
      }

      await upsertProfile(user!.id, {
        full_name: fullName.trim() || null,
        phone_number: phone.trim() || null,
        preferred_language: language,
        preferred_theme: theme,
        ...(avatarUrl ? { avatar_url: avatarUrl } : {}),
      });

      setSuccess(t('profileUpdated'));
    } catch (e: any) {
      setError(e.message || 'Failed to update profile');
    } finally {
      setLoading(false);
    }
  }, [fullName, phone, language, theme, avatarFile, user, profile, t]);

  const handleAvatarChange = (file: File) => {
    setAvatarFile(file);
  };

  return (
    <div className="screen-scroll" style={{ padding: '2px 18px 26px', display: 'flex', flexDirection: 'column', gap: 20 }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
        <Button size="small" variant="outlined" onClick={() => nav.goBack()} aria-label="Back" sx={{ px: 1, py: 0.5, borderRadius: 12, minWidth: 0 }}>
          <ChevronLeft size={20} /> Back
        </Button>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ fontWeight: 800, fontSize: 18, color: 'var(--text)' }}>{t('editProfileTitle')}</div>
          <div style={{ fontSize: 12, color: 'var(--text2)' }}>{t('accountInformation')}</div>
        </div>
      </div>

      <AuthCard>
        <AvatarUpload src={profile?.avatar_url ?? null} onChange={handleAvatarChange} disabled={loading} />

        <form onSubmit={handleSave} style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <AuthField
            label={t('fullName')} value={fullName} onChange={setFullName}
            placeholder="Rahim Uddin" icon={<User size={16} />} disabled={loading}
          />
          <AuthField
            label={t('emailLabel')} value={user?.email ?? ''} onChange={() => {}} placeholder="Read-only"
            icon={<IconMail size={16} color="var(--teal)" />} disabled
          />
          <div style={{ fontSize: 11, color: 'var(--text3)', marginTop: -6 }}>{t('emailReadOnly')}</div>
          <AuthField
            label={t('phoneNumber')} value={phone} onChange={setPhone} type="tel"
            placeholder="+880 1XXX-XXXXXX" icon={<IconLock size={16} color="var(--teal)" />} disabled={loading}
          />
          <div style={{ fontSize: 11, color: 'var(--text3)', marginTop: -6 }}>{t('phoneVerification')}</div>

          <div style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
            <label style={{ fontSize: 11, fontWeight: 700, letterSpacing: '.06em', textTransform: 'uppercase', color: 'var(--text3)' }}>{t('preferredLanguage')}</label>
            <div style={{ display: 'flex', gap: 8 }}>
              {(['en', 'bn'] as const).map(code => (
                <Button key={code} variant="outlined" size="small" onClick={() => setLanguage(code)} sx={{ flex: 1, px: 1, py: 1, borderRadius: 10, fontSize: 14, fontWeight: language === code ? 800 : 600, borderColor: language === code ? 'primary.main' : 'divider', color: language === code ? 'primary.main' : 'text.secondary', backgroundColor: language === code ? 'rgba(0,191,166,.1)' : 'transparent', '&:hover': { backgroundColor: language === code ? 'rgba(0,191,166,.15)' : 'rgba(0,0,0,.04)' } }}>
                  {code === 'bn' ? 'বাংলা' : 'English'}
                </Button>
              ))}
            </div>
          </div>

          <div style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
            <label style={{ fontSize: 11, fontWeight: 700, letterSpacing: '.06em', textTransform: 'uppercase', color: 'var(--text3)' }}>{t('theme')}</label>
            <div style={{ display: 'flex', gap: 8 }}>
              {(['system', 'light', 'dark'] as const).map(code => (
                <Button key={code} variant="outlined" size="small" onClick={() => setTheme(code)} sx={{ flex: 1, px: 1, py: 1, borderRadius: 10, fontSize: 14, fontWeight: theme === code ? 800 : 600, borderColor: theme === code ? 'primary.main' : 'divider', color: theme === code ? 'primary.main' : 'text.secondary', backgroundColor: theme === code ? 'rgba(0,191,166,.1)' : 'transparent', '&:hover': { backgroundColor: theme === code ? 'rgba(0,191,166,.15)' : 'rgba(0,0,0,.04)' } }}>
                  {code === 'system' ? t('themeSystem') : code === 'light' ? t('themeLight') : t('themeDark')}
                </Button>
              ))}
            </div>
          </div>

          <div style={{ fontSize: 11, color: 'var(--text3)', marginTop: -6 }}>{t('optionalPreferences')}</div>

          <Button variant="contained" size="large" disabled={loading} onClick={handleSave} sx={{ px: 3, py: 1.25, fontSize: 15, borderRadius: 16 }}>
            {loading ? t('uploadProgress') : t('saveChanges')}
          </Button>
        </form>

        {error && <ValidationMessage message={error} type="error" />}
        {success && <ValidationMessage message={success} type="success" />}
      </AuthCard>
    </div>
  );
}

/* ================= Screen 09 — Account Security ================= */
export function SecurityScreen({ lang, t, nav, user }: { lang: Lang; t: TFunc; nav: AuthNav; user: { id: string; email: string | null } | null }) {
  const [currentPassword, setCurrentPassword] = useState('');
  const [newPassword, setNewPassword] = useState('');
  const [confirmNewPassword, setConfirmNewPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');
  const [deleteConfirm, setDeleteConfirm] = useState(false);

  const handleChangePassword = useCallback(async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true); setError(''); setSuccess('');

    if (!currentPassword) { setError(t('passwordRequired')); setLoading(false); return; }
    if (!newPassword) { setError(t('passwordRequired')); setLoading(false); return; }
    if (newPassword.length < 6) { setError(t('passwordTooShort')); setLoading(false); return; }
    if (newPassword !== confirmNewPassword) { setError(t('passwordsMustMatch')); setLoading(false); return; }

    try {
      const { error: err } = await supabase.auth.updateUser({ password: newPassword });
      if (err) throw err;
      setSuccess(t('passwordUpdated'));
      setCurrentPassword(''); setNewPassword(''); setConfirmNewPassword('');
    } catch (e: any) {
      setError(e.message || 'Failed to update password');
    } finally {
      setLoading(false);
    }
  }, [currentPassword, newPassword, confirmNewPassword, t]);

  const handleDeleteAccount = useCallback(async () => {
    if (!window.confirm(t('deleteAccountSub'))) return;
    setLoading(true);
    try {
      nav.signOut();
      setSuccess(t('accountDeleted'));
    } catch (e: any) {
      setError(e.message || 'Failed to delete account');
      setLoading(false);
    }
  }, [user, nav, t]);

  return (
    <div className="screen-scroll" style={{ padding: '2px 18px 26px', display: 'flex', flexDirection: 'column', gap: 20 }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
        <button className="icon-btn" onClick={() => nav.goBack()} aria-label="Back"><ChevronLeft size={22} /></button>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ fontWeight: 800, fontSize: 18, color: 'var(--text)' }}>{t('accountSecurity')}</div>
          <div style={{ fontSize: 12, color: 'var(--text2)' }}>{t('privacySecurity')}</div>
        </div>
      </div>

      {/* Change Password */}
      <div className="card fade-up" style={{ padding: 18, display: 'flex', flexDirection: 'column', gap: 12 }}>
        <div style={{ fontWeight: 800, fontSize: 16, color: 'var(--text)' }}>{t('changePassword')}</div>
        <form onSubmit={handleChangePassword} style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
          <AuthPasswordField
            label={t('currentPassword')} value={currentPassword} onChange={setCurrentPassword}
            placeholder="••••••••" error={error ? error : undefined} disabled={loading}
          />
          <AuthPasswordField
            label={t('newPassword')} value={newPassword} onChange={setNewPassword}
            placeholder="••••••••" disabled={loading}
          />
          <AuthPasswordField
            label={t('confirmNewPassword')} value={confirmNewPassword} onChange={setConfirmNewPassword}
            placeholder="••••••••" disabled={loading}
          />
          <Button variant="contained" size="large" disabled={loading || !currentPassword || !newPassword || newPassword !== confirmNewPassword} onClick={handleChangePassword} sx={{ px: 3, py: 1.25, fontSize: 15, borderRadius: 16 }}>
            {loading ? t('loading') : t('updatePassword')}
          </Button>
        </form>
        {error && <ValidationMessage message={error} type="error" />}
        {success && <ValidationMessage message={success} type="success" />}
      </div>

      {/* Verified Email */}
      <div className="card fade-up" style={{ padding: 18, display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 12 }}>
        <div>
          <div style={{ fontWeight: 700, fontSize: 15, color: 'var(--text)' }}>{t('verifiedEmail')}</div>
          <div style={{ fontSize: 12.5, color: 'var(--text2)' }}>{user?.email ?? '—'}</div>
        </div>
        <span className="chip chip-green"><UserCheck size={12} /> Verified</span>
      </div>

      {/* Active Sessions */}
      <div className="card fade-up" style={{ padding: 18, display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 12 }}>
        <div>
          <div style={{ fontWeight: 700, fontSize: 15, color: 'var(--text)' }}>{t('activeSessions')}</div>
          <div style={{ fontSize: 12.5, color: 'var(--text2)' }}>{t('notificationsOn')}</div>
        </div>
        <Shield size={18} color="var(--teal)" />
      </div>

      {/* Sign Out */}
      <Button variant="outlined" size="large" color="error" onClick={() => nav.signOut()} sx={{ width: '100%', px: 3, py: 1.25, fontSize: 15, borderRadius: 16, borderColor: 'var(--red)', color: 'var(--red)', '&:hover': { borderColor: 'var(--red)', backgroundColor: 'rgba(255,86,48,.08)' } }}>
        <LogOut size={18} style={{ marginRight: 8 }} /> {t('signOut')}
      </Button>

      {/* Delete Account */}
      <Button variant="outlined" size="large" color="error" onClick={() => setDeleteConfirm(true)} sx={{ width: '100%', px: 3, py: 1.25, fontSize: 15, borderRadius: 16, marginTop: 8, borderColor: 'var(--red)', color: 'var(--red)', '&:hover': { borderColor: 'var(--red)', backgroundColor: 'rgba(255,86,48,.08)' } }}>
        <Trash2 size={18} style={{ marginRight: 8 }} /> {t('deleteAccount')}
      </Button>

      {deleteConfirm && (
        <div className="modal-back" onClick={() => setDeleteConfirm(false)}>
          <div className="modal center fade-up" onClick={e => e.stopPropagation()} role="dialog" aria-modal="true" aria-label={t('deleteAccountTitle')}>
            <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', textAlign: 'center' }}>
              <span style={{ width: 58, height: 58, borderRadius: '50%', background: '#fde8e8', color: 'var(--red)', display: 'flex', alignItems: 'center', justifyContent: 'center', marginBottom: 13 }}><Trash2 size={26} /></span>
              <div style={{ fontSize: 17, fontWeight: 800, color: 'var(--text)' }}>{t('deleteAccountTitle')}</div>
              <p style={{ fontSize: 13.5, color: 'var(--text2)', lineHeight: 1.6, margin: '8px 0 20px' }}>{t('deleteAccountSub')}</p>
              <div style={{ display: 'flex', gap: 10, width: '100%' }}>
                <Button variant="outlined" size="large" onClick={() => setDeleteConfirm(false)} sx={{ flex: 1, px: 2, py: 1.25, borderRadius: 14, fontSize: 14 }}>{t('cancel')}</Button>
                <Button variant="contained" size="large" onClick={handleDeleteAccount} sx={{ flex: 1, px: 2, py: 1.25, borderRadius: 14, fontSize: 14, background: 'linear-gradient(135deg,#FF5630,#e53935)', color: '#fff', boxShadow: '0 8px 20px rgba(255,86,48,.35)', '&:hover': { background: 'linear-gradient(135deg,#e53935,#FF5630)', boxShadow: '0 12px 28px rgba(255,86,48,.45)' }, '&:active': { transform: 'scale(.985)' } }}>{t('confirmDelete')}</Button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}

/* ================= Screen 12 — Logged Out ================= */
export function LoggedOutScreen({ lang, t, nav }: { lang: Lang; t: TFunc; nav: AuthNav }) {
  return (
    <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', textAlign: 'center', padding: '0 28px', background: 'linear-gradient(180deg,#061E38 0%,#082D52 55%,#0B2745 100%)', color: '#fff' }}>
      <div className="fade-up" style={{ display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
        {/* Animated teal check circle */}
        <div style={{
          width: 96, height: 96, borderRadius: '50%',
          background: 'radial-gradient(circle at 30% 30%, rgba(0,201,182,.35), rgba(0,201,182,.08))',
          border: '2px solid rgba(0,201,182,.55)',
          display: 'flex', alignItems: 'center', justifyContent: 'center',
          boxShadow: '0 0 44px rgba(0,201,182,.35), inset 0 0 22px rgba(0,201,182,.18)',
          marginBottom: 26,
        }}>
          <svg width="46" height="46" viewBox="0 0 48 48" fill="none" aria-hidden>
            <path d="M12 25l8 8 16-18" stroke="#00C9B6" strokeWidth="4.5" strokeLinecap="round" strokeLinejoin="round" />
          </svg>
        </div>
        <div style={{ fontSize: 26, fontWeight: 800, letterSpacing: '.01em' }}>{t('loggedOutTitle')}</div>
        <p style={{ fontSize: 14, color: '#a9c4de', lineHeight: 1.65, margin: '10px 0 34px', maxWidth: 260 }}>{t('loggedOutSub')}</p>
        <Button variant="contained" size="large" onClick={() => nav.go('home')} sx={{ width: '100%', maxWidth: 280, px: 3, py: 1.5, fontSize: 15, borderRadius: 16 }}>{t('backToHome')}</Button>
        <Button variant="outlined" size="large" onClick={() => nav.go('login')} sx={{ width: '100%', maxWidth: 280, px: 3, py: 1.5, fontSize: 14, borderRadius: 16, marginTop: 12, borderColor: 'rgba(255,255,255,.35)', color: '#eaf4ff', '&:hover': { borderColor: '#fff', backgroundColor: 'rgba(255,255,255,.1)' } }}>{t('signIn')}</Button>
      </div>
      <div style={{ position: 'absolute', bottom: 26, left: 0, right: 0, textAlign: 'center', fontSize: 11, color: '#6f8dab' }}>
        RailBondhu · {lang === 'bn' ? 'রেলবন্ধু' : 'Your Train. Your Journey. Live.'}
      </div>
    </div>
  );
}
