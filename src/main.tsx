import React, { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { createRoot } from 'react-dom/client';
import { IconLogout2, IconUser, IconMapPin, IconBuilding2, IconShield2 } from './icons';
import { IconCalendar, IconBell, IconMoon, IconCheck } from './icons';
import 'leaflet/dist/leaflet.css';
import './index.css';
import { ThemeProvider } from '@mui/material/styles';
import CssBaseline from '@mui/material/CssBaseline';
import { lightTheme, darkTheme } from './theme';
import type { Train, Lang, ThemeMode, StrKey } from './data';
import { STR, TRAINS, toISODate } from './data';
import { supabase, getProfile, type Profile } from './lib/supabase';
import {
  SplashScreen, OnboardingScreen, HomeScreen, SearchScreen, TrainDetailsScreen,
  StationScreen, SavedScreen, SettingsScreen, AdminDashboardScreen, SignInScreen,
  BottomNav,
  type Screen, type AppState, type Nav,
} from './screens';
import { LiveMapScreen } from './LiveMap';
import { Logo } from './components';
import {
  WelcomeScreen, LoginScreen, RegisterScreen, ForgotPasswordScreen, VerifyEmailScreen,
  ProfileScreen, EditProfileScreen, SecurityScreen, LoggedOutScreen,
} from './auth-screens';

const LS_KEY = 'railbondhu-state-v1';
function loadState(): AppState {
  const def: AppState = {
    lang: 'en', themeMode: 'system', dark: false,
    fromId: 'dhaka', toId: 'chittagong', dateISO: toISODate(new Date()),
    savedIds: [], recent: [],
    alerts: {}, notifications: true, onboarded: false,
  };
  try {
    const raw = localStorage.getItem(LS_KEY);
    if (!raw) return def;
    return { ...def, ...(JSON.parse(raw) as Partial<AppState>) };
  } catch { return def; }
}

function App() {
  const [state, setStateRaw] = useState<AppState>(loadState);
  const [user, setUser] = useState<{ id: string; email: string | null } | null>(null);
  const [profile, setProfile] = useState<Profile | null>(null);
  const [authLoading, setAuthLoading] = useState(true);
  const [screen, setScreen] = useState<Screen>('splash');
  const [selectedTrain, setSelectedTrain] = useState<Train>(TRAINS[0]);
  const [stationId, setStationId] = useState('dhaka');
  const [backStack, setBackStack] = useState<Screen[]>([]);
  const [toastMsg, setToastMsg] = useState<string | null>(null);
  const toastTimer = useRef<ReturnType<typeof setTimeout> | null>(null);

  const setState = useCallback((p: Partial<AppState>) => setStateRaw(s => ({ ...s, ...p })), []);
  useEffect(() => { try { localStorage.setItem(LS_KEY, JSON.stringify(state)); } catch {} }, [state]);

  /* Supabase Auth state listener + profile load */
  useEffect(() => {
    const { data: { subscription } } = supabase.auth.onAuthStateChange(async (event, session) => {
      if (session?.user) {
        setUser({ id: session.user.id, email: session.user.email ?? null });
        const p = await getProfile(session.user.id);
        setProfile(p);
      } else {
        setUser(null);
        setProfile(null);
      }
      setAuthLoading(false);
    });
    return () => subscription.unsubscribe();
  }, []);

  /* Resolve dark from themeMode + system preference */
  useEffect(() => {
    const mq = window.matchMedia('(prefers-color-scheme: dark)');
    const apply = () => setStateRaw(s => ({ ...s, dark: s.themeMode === 'system' ? mq.matches : s.themeMode === 'dark' }));
    apply();
    mq.addEventListener('change', apply);
    return () => mq.removeEventListener('change', apply);
  }, [state.themeMode]);

  const t = useCallback((k: StrKey) => STR[state.lang][k] as string, [state.lang]);

  const toast = useCallback((msg: string) => {
    setToastMsg(msg);
    if (toastTimer.current) clearTimeout(toastTimer.current);
    toastTimer.current = setTimeout(() => setToastMsg(null), 2600);
  }, []);

  /* Splash -> auth or home (brief, never blocks on network) */
  useEffect(() => {
    if (authLoading) return;
    const id = setTimeout(() => {
      if (!user) setScreen('welcome');
      else if (!state.onboarded) setScreen('onboarding');
      else setScreen('home');
    }, 1600);
    return () => clearTimeout(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [authLoading, user, state.onboarded]);

  const go = useCallback((s: Screen) => {
    setScreen(prev => { if (prev !== s) setBackStack(st => [...st.slice(-9), prev]); return s; });
    window.scrollTo(0, 0);
  }, []);
  const goBack = useCallback(() => {
    setBackStack(st => {
      const prev = st[st.length - 1] ?? 'home';
      setScreen(prev);
      return st.slice(0, -1);
    });
  }, []);

  const toggleSave = useCallback(async (tr: Train) => {
    setStateRaw(s => {
      const has = s.savedIds.includes(tr.id);
      toast(has ? t('removedToast') : t('savedToast'));
      return { ...s, savedIds: has ? s.savedIds.filter(id => id !== tr.id) : [...s.savedIds, tr.id] };
    });
    if (user) {
      if (state.savedIds.includes(tr.id)) {
        await supabase.from('saved_journeys').delete().eq('user_id', user.id).eq('train_id', tr.id);
      } else {
        await supabase.from('saved_journeys').insert({ user_id: user.id, train_id: tr.id, alert_enabled: true });
      }
    }
  }, [user, state.savedIds, t, toast, supabase]);

  const nav: Nav = useMemo(() => ({
    go,
    openTrain: tr => { setSelectedTrain(tr); go('details'); },
    openStation: id => { setStationId(id); go('station'); },
    openMap: tr => { setSelectedTrain(tr); go('map'); },
    toast,
    signIn: () => setScreen('login'),
    signOut: async () => {
      await supabase.auth.signOut();
      setUser(null);
      setProfile(null);
      setState({ savedIds: [], recent: [], alerts: {}, onboarded: false });
      setScreen('logged-out');
      toast(t('logout'));
    },
  }), [go, toast, user, t, supabase]);

  const showNav = ['home', 'map', 'saved', 'settings', 'details', 'station', 'search', 'admin'].includes(screen);

  return (
    <ThemeProvider theme={state.dark ? darkTheme : lightTheme}>
      <CssBaseline />
      <div className="stage">
        {/* Desktop side panel (hidden on small screens) */}
        <aside className="stage-side" aria-hidden>
        <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
          <Logo size={72} />
        </div>
        <p>Your Train. Your Journey. Live.<br />Bangladesh railway companion — live tracking, schedules, stations and saved journeys in Bangla &amp; English.</p>
        <div className="stage-feats">
          <div><IconMapPin size={14} color="var(--teal)" style={{ flexShrink: 0 }} /> Live Tracking</div>
          <div><IconCalendar size={14} color="var(--teal)" style={{ flexShrink: 0 }} /> Train Schedule</div>
          <div><IconBuilding2 size={14} color="var(--teal)" style={{ flexShrink: 0 }} /> Station Info</div>
          <div><IconBell size={14} color="var(--teal)" style={{ flexShrink: 0 }} /> Smart Alerts</div>
          <div><IconShield2 size={14} color="var(--teal)" style={{ flexShrink: 0 }} /> Trusted &amp; Secure</div>
          <div><IconMoon size={14} color="var(--teal)" style={{ flexShrink: 0 }} /> Dark Mode</div>
        </div>
        <p className="stage-note">Interactive prototype built to the approved 10-screen reference board. Sample timetable data is labelled “Demo data — not live” in-app; connect a verified Bangladesh Railway API for production data.</p>
      </aside>

      <main className="phone" data-theme={state.dark ? 'dark' : 'light'} lang={state.lang}>
        {screen === 'splash' && <SplashScreen lang={state.lang} />}
        {screen === 'onboarding' && (
          <OnboardingScreen lang={state.lang} t={t} onDone={() => { setState({ onboarded: true }); go('home'); }} />
        )}
        {screen === 'home' && <HomeScreen state={state} setState={setState} lang={state.lang} t={t} nav={nav} toggleSave={toggleSave} />}
        {screen === 'search' && <SearchScreen state={state} setState={setState} lang={state.lang} t={t} nav={nav} toggleSave={toggleSave} />}
        {screen === 'details' && (
          <TrainDetailsScreen train={selectedTrain} lang={state.lang} t={t} nav={nav}
            saved={state.savedIds.includes(selectedTrain.id)} onToggleSave={toggleSave} onBack={goBack} />
        )}
        {screen === 'station' && (
          <StationScreen stationId={stationId} lang={state.lang} t={t} nav={nav} onBack={goBack}
            savedIds={state.savedIds} toggleSave={toggleSave} />
        )}
        {screen === 'map' && (
          <LiveMapScreen train={selectedTrain} lang={state.lang} t={t} dark={state.dark}
            onBack={goBack} onOpenStation={nav.openStation} />
        )}
        {screen === 'saved' && (
          <SavedScreen state={state} lang={state.lang} t={t} nav={nav} toggleSave={toggleSave}
            clearSaved={() => { setState({ savedIds: [], recent: [], alerts: {} }); toast(t('removedToast')); }}
            setAlert={(id, on) => setState({ alerts: { ...state.alerts, [id]: on } })} />
        )}
        {screen === 'settings' && (
          <SettingsScreen state={state} setState={setState} lang={state.lang} t={t} nav={nav}
            onReplayOnboarding={() => go('onboarding')}
            onLogout={() => { setState({ onboarded: false }); setScreen('welcome'); toast(t('logout')); }} />
        )}
        {screen === 'admin' && (
          <AdminDashboardScreen state={state} lang={state.lang} t={t} nav={nav} onBack={goBack} />
        )}
        {screen === 'signin' && (
          <SignInScreen lang={state.lang} t={t} nav={nav} />
        )}
        {screen === 'welcome' && (
          <WelcomeScreen lang={state.lang} t={t} nav={{ go, goBack, toast, signIn: () => setScreen('login'), signOut: () => {}, setUser: () => {} }} />
        )}
        {screen === 'login' && (
          <LoginScreen lang={state.lang} t={t} nav={{ go, goBack, toast, signIn: () => setScreen('login'), signOut: () => {}, setUser: () => {} }} />
        )}
        {screen === 'register' && (
          <RegisterScreen lang={state.lang} t={t} nav={{ go, goBack, toast, signIn: () => setScreen('login'), signOut: () => {}, setUser: () => {} }} />
        )}
        {screen === 'google' && (
          <LoginScreen lang={state.lang} t={t} nav={{ go, goBack, toast, signIn: () => setScreen('login'), signOut: () => {}, setUser: () => {} }} />
        )}
        {screen === 'forgot-password' && (
          <ForgotPasswordScreen lang={state.lang} t={t} nav={{ go, goBack, toast, signIn: () => setScreen('login'), signOut: () => {}, setUser: () => {} }} />
        )}
        {screen === 'verify-email' && (
          <VerifyEmailScreen lang={state.lang} t={t} nav={{ go, goBack, toast, signIn: () => setScreen('login'), signOut: () => {}, setUser: () => {} }} />
        )}
        {screen === 'profile' && user && (
          <ProfileScreen lang={state.lang} t={t} nav={{ go, goBack, toast, signIn: () => setScreen('login'), signOut: () => {}, setUser: () => {} }} user={user} profile={profile}
            savedCount={state.savedIds.length} recentCount={state.recent.length} journeyCount={Object.values(state.alerts).filter(Boolean).length} />
        )}
        {screen === 'edit-profile' && user && (
          <EditProfileScreen lang={state.lang} t={t} nav={{ go, goBack, toast, signIn: () => setScreen('login'), signOut: () => {}, setUser: () => {} }} user={user} profile={profile} />
        )}
        {screen === 'security' && user && (
          <SecurityScreen lang={state.lang} t={t} nav={{ go, goBack, toast, signIn: () => setScreen('login'), signOut: () => {}, setUser: () => {} }} user={user} />
        )}
        {screen === 'change-email' && (
          <VerifyEmailScreen lang={state.lang} t={t} nav={{ go, goBack, toast, signIn: () => setScreen('login'), signOut: () => {}, setUser: () => {} }} />
        )}
        {screen === 'logged-out' && (
          <LoggedOutScreen lang={state.lang} t={t} nav={{ go, goBack, toast, signIn: () => setScreen('login'), signOut: () => {}, setUser: () => {} }} />
        )}

        {showNav && <BottomNav screen={screen} lang={state.lang} t={t} go={go} savedCount={state.savedIds.length} />}
        {toastMsg && <div className="toast" role="status"><IconCheck size={17} color="#00d2b8" />{toastMsg}</div>}
      </main>
      </div>
    </ThemeProvider>
  );
}

createRoot(document.getElementById('root')!).render(<React.StrictMode><App /></React.StrictMode>);
