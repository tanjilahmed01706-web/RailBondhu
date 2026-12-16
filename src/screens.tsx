import React, { useEffect, useMemo, useRef, useState } from 'react';
import {
  Box, Button, Card, CardContent, Chip, CircularProgress, Dialog, DialogContent, DialogTitle,
  IconButton, InputAdornment, ListItemButton, ListItemIcon, ListItemText, Menu, MenuItem,
  Paper, Select, Skeleton, Snackbar, Switch, Tab, Tabs, TextField, Toolbar, Typography,
} from '@mui/material';
import { IconMenu, IconSearch2, IconArrowLeftRight, IconMapIcon, IconTrain, IconBuilding2, IconCalendarClock,
  IconChevronRight, IconChevronLeft, IconBookmark, IconMapPin, IconNavigation,
  IconGlobe, IconMonitor2, IconBellRing, IconShieldCheck, IconCircleHelp, IconInfo2, IconLogout2, IconTrash2, IconX2, IconPause2, IconPlay2,
  IconLocateFixed, IconPlus2, IconMinus2, IconTrainTrack, IconBadgeCheck, IconWifiOff, IconArrowRight2, IconSparkles, IconShield2, IconSearchX, IconUser,
  IconBell, IconSearch, IconCalendar, IconHome, IconSettings2, IconStar, IconClock, IconMoon, IconSun, IconCheck,
} from './icons';
import type { Train, Station, Lang, ThemeMode, StrKey } from './data';
import { supabase } from './lib/supabase';
import type { Database } from './lib/supabase';
import {
  STATIONS, TRAINS, POPULAR_ROUTES, stationById, fetchTrains, fetchStationTrains, bnNum, fmtDate, toISODate,
} from './data';
import { Logo, TrainArt, TrainCard, StatusChip, DemoTag, EmptyState, ErrorState, SkeletonCards, NoResults, StationSelect } from './components';

export type Screen = 'splash' | 'onboarding' | 'home' | 'map' | 'details' | 'station' | 'search' | 'settings' | 'saved' | 'admin' | 'signin' | 'welcome' | 'login' | 'register' | 'google' | 'forgot-password' | 'verify-email' | 'profile' | 'edit-profile' | 'security' | 'change-email' | 'logged-out';
export interface AppState {
  lang: Lang; themeMode: ThemeMode; dark: boolean;
  fromId: string; toId: string; dateISO: string;
  savedIds: string[]; recent: { fromId: string; toId: string; dateISO: string }[];
  alerts: Record<string, boolean>; notifications: boolean; onboarded: boolean;
}
export interface Nav {
  go: (s: Screen) => void; openTrain: (tr: Train) => void; openStation: (id: string) => void;
  openMap: (tr: Train) => void; toast: (msg: string) => void;
  signIn: () => void; signOut: () => void;
}
export type T = (k: StrKey) => string;

/* ================= Screen 1 — Splash ================= */
export function SplashScreen({ lang }: { lang: Lang }) {
  return (
    <div className="splash">
      <div className="route-line" />
      <div className="fade-up" style={{ display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
        {/* Logo asset carries both wordmarks — no duplicate text */}
        <Logo size={150} />
        <div style={{ fontSize: 14, color: '#bcd6ee', marginTop: 18, fontWeight: 500 }}>
          {lang === 'bn' ? 'আপনার ট্রেন। আপনার যাত্রা। লাইভ।' : 'Your Train. Your Journey. Live.'}
        </div>
        <div className="loadbar" role="progressbar" aria-label="Loading"><div /></div>
      </div>
      <div style={{ position: 'absolute', bottom: 26, left: 0, right: 0, fontSize: 11, color: '#6f8dab' }}>
        {lang === 'bn' ? 'বাংলাদেশ রেলওয়ে যাত্রীদের জন্য' : 'For Bangladesh Railway passengers'}
      </div>
    </div>
  );
}

/* ================= Screen 2 — Onboarding ================= */
export function OnboardingScreen({ lang, t, onDone }: { lang: Lang; t: T; onDone: () => void }) {
  const [page, setPage] = useState(0);
  const pages = [
    { title: t('onboard1T'), body: t('onboard1B'), art: 'train' },
    { title: t('onboard2T'), body: t('onboard2B'), art: 'map' },
    { title: t('onboard3T'), body: t('onboard3B'), art: 'bell' },
  ] as const;
  const p = pages[page];
  return (
    <div style={{ flex: 1, display: 'flex', flexDirection: 'column', background: 'var(--bg)' }}>
      <div style={{ padding: '18px 20px 0', display: 'flex', justifyContent: 'flex-end' }}>
        {page < 2 && <button onClick={onDone} style={{ color: 'var(--text2)', fontWeight: 700, fontSize: 14, padding: 8 }}>{t('skip')}</button>}
      </div>
      <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', padding: '0 28px', textAlign: 'center' }}>
        <div key={page} className="fade-up" style={{ width: '100%', display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
          {p.art === 'train' && (
            <div style={{ width: '100%', maxWidth: 330 }}>
              <svg viewBox="0 0 340 190" style={{ width: '100%' }} aria-hidden>
                <circle cx="170" cy="88" r="80" fill="#e3f0fd" />
                <path d="M40 150 Q170 110 300 150" stroke="#00bfa6" strokeWidth="4" fill="none" strokeDasharray="2 10" strokeLinecap="round" />
                <circle cx="70" cy="140" r="7" fill="#2196f3" /><circle cx="270" cy="140" r="7" fill="#ff9800" />
                <g transform="translate(72 52) scale(.55)"><TrainArtSvgInner /></g>
              </svg>
            </div>
          )}
          {p.art === 'map' && (
            <div style={{ width: '100%', maxWidth: 330 }}>
              <svg viewBox="0 0 340 190" style={{ width: '100%' }} aria-hidden>
                <rect x="30" y="20" width="280" height="150" rx="18" fill="#e8f4e9" />
                <path d="M50 150 C120 90 200 120 290 45" stroke="#2196f3" strokeWidth="6" fill="none" strokeLinecap="round" />
                <path d="M50 150 C120 90 200 120 290 45" stroke="#fff" strokeWidth="2" fill="none" strokeDasharray="1 9" strokeLinecap="round" />
                <circle cx="50" cy="150" r="10" fill="#16b364" stroke="#fff" strokeWidth="3" />
                <circle cx="290" cy="45" r="10" fill="#ff9800" stroke="#fff" strokeWidth="3" />
                <g transform="translate(140 78) rotate(24)"><rect x="-26" y="-11" width="52" height="22" rx="7" fill="#0a3a66" /><rect x="-20" y="-6" width="34" height="8" rx="3" fill="#b3e5fc" /><rect x="8" y="-2" width="16" height="9" fill="#ffb300" /></g>
              </svg>
            </div>
          )}
          {p.art === 'bell' && (
            <div style={{ width: '100%', maxWidth: 330, display: 'flex', justifyContent: 'center' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ width: 150, height: 150, borderRadius: '50%', background: 'linear-gradient(135deg,#00bfa6,#2196f3)', display: 'flex', alignItems: 'center', justifyContent: 'center', color: '#fff', boxShadow: '0 20px 40px rgba(0,191,166,.35)' }}>
                  <IconBellRing size={68} />
                </div>
                <span style={{ position: 'absolute', top: 8, right: -6 }} className="chip chip-amber"><IconClock size={11} color="#c26a00" /> ETA</span>
                <span style={{ position: 'absolute', bottom: 14, left: -22 }} className="chip chip-green"><IconCheck size={11} color="#0d8a4c" /> {t('onTime')}</span>
              </div>
            </div>
          )}
          <h2 style={{ fontSize: 25, fontWeight: 800, color: 'var(--text)', margin: '26px 0 10px', lineHeight: 1.25 }}>{p.title}</h2>
          <p style={{ fontSize: 15, color: 'var(--text2)', lineHeight: 1.65, margin: 0, maxWidth: 300 }}>{p.body}</p>
        </div>
      </div>
      <div style={{ padding: '0 24px 34px' }}>
        <div className="ob-dots" style={{ marginBottom: 22 }}>
          {pages.map((_, i) => <span key={i} className={i === page ? 'on' : ''} />)}
        </div>
        <button className="btn-primary" onClick={() => (page < 2 ? setPage(page + 1) : onDone())}>
          {page < 2 ? t('next') : t('getStarted')} <IconArrowRight2 size={18} />
        </button>
      </div>
    </div>
  );
}
function TrainArtSvgInner() {
  return (
    <g>
      <rect x="0" y="30" width="300" height="70" rx="16" fill="#0a3a66" />
      <rect x="0" y="30" width="300" height="18" rx="9" fill="#0d47a1" />
      {[18, 58, 98, 138, 178, 218].map(x => <rect key={x} x={x} y="56" width="30" height="20" rx="5" fill="#b3e5fc" />)}
      <rect x="0" y="82" width="300" height="8" fill="#00bfa6" />
      <path d="M300 30h36l26 30v40h-62z" fill="#0a3a66" />
      <rect x="300" y="66" width="62" height="24" fill="#ffb300" />
      <circle cx="60" cy="108" r="13" fill="#263238" /><circle cx="180" cy="108" r="13" fill="#263238" /><circle cx="320" cy="108" r="13" fill="#263238" />
    </g>
  );
}

/* ================= Shared chrome ================= */
export function AppBar({ lang, t, onBell, onMenu, title, subtitle, back, onBack }: {
  lang: Lang; t: T; onBell?: () => void; onMenu?: () => void; title?: string; subtitle?: string; back?: boolean; onBack?: () => void;
}) {
  return (
    <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, px: 1.5, py: 1, borderBottom: 1, borderColor: 'divider' }}>
      {back ? (
        <IconButton size="small" onClick={onBack} aria-label="Back" sx={{ p: 1 }}>
          <IconChevronLeft size={22} />
        </IconButton>
      ) : (
        <Logo size={40} />
      )}
      <Box sx={{ flex: 1, minWidth: 0 }}>
        {title && <Typography variant="h6" sx={{ fontWeight: 800, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', mb: 0.5 }}>{title}</Typography>}
        {subtitle && <Typography variant="body2" sx={{ fontSize: '0.875rem', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', mb: 0, color: 'text.secondary' }}>{subtitle}</Typography>}
      </Box>
      {onBell && (
        <IconButton size="small" onClick={onBell} aria-label={t('notifications')} sx={{ p: 1, position: 'relative' }}>
          <IconBell size={20} />
          <Box sx={{ position: 'absolute', top: 0, right: 0, width: 8, height: 8, borderRadius: '50%', bgcolor: 'error.main', border: '2px solid', borderColor: 'background.paper' }} />
        </IconButton>
      )}
      {onMenu && <IconButton size="small" onClick={onMenu} aria-label="Menu" sx={{ p: 1 }}><IconMenu size={20} /></IconButton>}
    </Box>
  );
}

export function BottomNav({ screen, lang, t, go, savedCount }: { screen: Screen; lang: Lang; t: T; go: (s: Screen) => void; savedCount: number }) {
  const items: { id: Screen; label: string; icon: React.ReactNode; badge?: number }[] = [
    { id: 'home', label: t('home'), icon: <IconHome size={22} /> },
    { id: 'map', label: t('map'), icon: <IconMapIcon size={22} /> },
    { id: 'saved', label: t('saved'), icon: <IconBookmark size={22} />, badge: savedCount },
    { id: 'settings', label: t('settings'), icon: <IconSettings2 size={22} /> },
  ];
  const activeFor = (id: Screen) =>
    id === 'home' ? ['home', 'details', 'station', 'search'].includes(screen) :
    id === 'map' ? screen === 'map' : screen === id;
  return (
    <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5, px: 1, py: 1, borderTop: 1, borderColor: 'divider', bgcolor: 'background.paper' }}>
      {items.map(it => (
        <Button key={it.id} size="small" variant="text" onClick={() => go(it.id)} sx={{ flex: 1, minWidth: 0, textTransform: 'none', py: 1, borderRadius: 10, '&.Mui-active': { bgcolor: 'action.hover' } }}>
          <Box sx={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 0.5 }}>{it.icon}
            <Typography variant="caption" sx={{ fontWeight: 700, fontSize: '0.7rem' }}>{it.label}</Typography>
          </Box>
          {!!it.badge && <Box sx={{ position: 'absolute', top: 2, right: 2, minWidth: 18, height: 16, borderRadius: 8, bgcolor: 'error.main', color: 'error.contrastText', fontSize: '0.65rem', fontWeight: 700, display: 'flex', alignItems: 'center', justifyContent: 'center', px: 0.5 }}>{bnNum(it.badge, lang)}</Box>}
        </Button>
      ))}
    </Box>
  );
}

export function SearchCard({ state, setState, lang, t, onSearch, compact }: {
  state: AppState; setState: (p: Partial<AppState>) => void; lang: Lang; t: T; onSearch: () => void; compact?: boolean;
}) {
  const swap = () => setState({ fromId: state.toId, toId: state.fromId });
  return (
    <Card sx={{ p: compact ? 1.5 : 2, borderRadius: 3, mb: 1 }}>
      <Box sx={{ display: 'flex', gap: 1, alignItems: 'flex-end', mb: 1.5 }}>
        <Box sx={{ flex: 1, minWidth: 0 }}>
          <Typography variant="caption" sx={{ textTransform: 'uppercase', fontWeight: 700, fontSize: '0.7rem', mb: 0.5, color: 'text.secondary' }}>{t('from')}</Typography>
          <StationSelect label={t('from')} value={state.fromId} lang={lang} excludeId={state.toId} onChange={id => setState({ fromId: id })} />
        </Box>
        <Button size="small" variant="contained" onClick={swap} sx={{ p: 1, borderRadius: '50%', minWidth: 0, height: 44, width: 44, mb: 1 }} aria-label="Swap stations">
          <IconArrowLeftRight size={18} />
        </Button>
        <Box sx={{ flex: 1, minWidth: 0 }}>
          <Typography variant="caption" sx={{ textTransform: 'uppercase', fontWeight: 700, fontSize: '0.7rem', mb: 0.5, color: 'text.secondary' }}>{t('to')}</Typography>
          <StationSelect label={t('to')} value={state.toId} lang={lang} excludeId={state.fromId} onChange={id => setState({ toId: id })} />
        </Box>
      </Box>
      <Box sx={{ mb: 1 }}>
        <Typography variant="caption" sx={{ textTransform: 'uppercase', fontWeight: 700, fontSize: '0.7rem', mb: 0.5, color: 'text.secondary' }}>{t('date')}</Typography>
        <TextField
          type="date"
          size="small"
          sx={{ minHeight: 44, borderRadius: 2, '& .MuiOutlinedInput-root': { backgroundColor: 'rgba(255,255,255,.55)', backdropFilter: 'blur(10px)' } }}
          value={state.dateISO}
          onChange={e => e.target.value && setState({ dateISO: e.target.value })}
          aria-label={t('date')}
          slotProps={{ input: { startAdornment: <InputAdornment position="start"><IconCalendar size={18} /></InputAdornment> } }}
        />
        <Typography variant="caption" sx={{ mt: 0.5, color: 'text.secondary' }}>{fmtDate(new Date(state.dateISO + 'T00:00:00'), lang)}</Typography>
      </Box>
      <Button variant="contained" size="large" fullWidth onClick={onSearch} sx={{ mt: 1, borderRadius: 2, minHeight: 48 }}>
        <IconSearch size={19} /> {t('searchTrains')}
      </Button>
    </Card>
  );
}

/* ================= Screen 3 — Home ================= */
export function HomeScreen({ state, setState, lang, t, nav, toggleSave }: {
  state: AppState; setState: (p: Partial<AppState>) => void; lang: Lang; t: T; nav: Nav; toggleSave: (tr: Train) => void;
}) {
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(false);
  const [trains, setTrains] = useState<Train[]>([]);
  const [query, setQuery] = useState('');
  const online = typeof navigator !== 'undefined' ? navigator.onLine : true;

  const load = () => {
    setLoading(true); setError(false);
    fetchTrains(state.fromId, state.toId)
      .then(list => setTrains(list.length ? list : TRAINS.filter(tr => tr.live).slice(0, 3)))
      .catch(() => setError(true))
      .finally(() => setLoading(false));
  };
  useEffect(load, [state.fromId, state.toId]);

  const filtered = query.trim()
    ? trains.filter(tr => `${tr.en} ${tr.bn} ${tr.no}`.toLowerCase().includes(query.trim().toLowerCase()))
    : trains;
  const hour = new Date().getHours();
  const greeting = hour < 12 ? t('goodMorning') : lang === 'bn' ? 'শুভ অপরাহ্ন!' : 'Good Afternoon!';

  const quick = [
    { label: t('liveMap'), icon: <IconMapIcon size={21} />, bg: 'linear-gradient(135deg,#00bfa6,#00c853)', act: () => { const tr = TRAINS.find(x => x.live); if (tr) nav.openMap(tr); } },
    { label: t('trains'), icon: <IconTrain size={21} />, bg: 'linear-gradient(135deg,#2196f3,#1565c0)', act: () => nav.go('search') },
    { label: t('stations'), icon: <IconBuilding2 size={21} />, bg: 'linear-gradient(135deg,#7c4dff,#512da8)', act: () => nav.openStation(state.fromId) },
    { label: t('timetable'), icon: <IconCalendarClock size={21} />, bg: 'linear-gradient(135deg,#ff9800,#f4511e)', act: () => nav.go('search') },
  ];

  return (
    <div className="screen-scroll">
      <AppBar lang={lang} t={t} onBell={() => nav.toast(t('notificationsOn') + ' · ' + t('trackAlerts'))} onMenu={() => nav.go('settings')} />
      <Box sx={{ p: 1, display: 'flex', flexDirection: 'column', gap: 2 }}>
        {/* Hero */}
        <Card sx={{ borderRadius: 3, overflow: 'hidden', color: 'common.white', p: 2, mb: 1, position: 'relative', boxShadow: 'var(--shadow-lg)' }} style={{ background: 'linear-gradient(120deg,#062a4d,#0a3a66 55%,#065f56)' }}>
          <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', position: 'relative', zIndex: 1 }}>
            <Box>
              <Typography variant="h5" sx={{ fontWeight: 800, mb: 0.5 }}>{greeting}</Typography>
              <Typography variant="body2" sx={{ fontSize: '0.875rem', opacity: 0.85, mt: 0.5, mb: 1 }}>{t('planJourney')}</Typography>
              <DemoTag t={t} />
            </Box>
            <Chip label={t('live')} icon={<IconCircleHelp size={14} />} size="small" sx={{ color: 'common.white', bgcolor: 'rgba(255,255,255,.14)', '& .MuiChip-icon': { color: 'common.white' } }} />
          </Box>
          <Box sx={{ mt: 1, mx: -1 }}><TrainArt height={104} /></Box>
        </Card>

        {/* Search box */}
        <Card sx={{ p: 1.5, display: 'flex', alignItems: 'center', gap: 1, borderRadius: 2, mb: 1 }}>
          <IconSearch size={19} style={{ color: 'primary.main' }} />
          <TextField
            size="small"
            sx={{ flex: 1, minWidth: 0, border: 'none', outline: 'none', background: 'transparent', fontSize: 15, '& .MuiOutlinedInput-root': { border: 'none', background: 'transparent', boxShadow: 'none' } }}
            value={query}
            onChange={e => setQuery(e.target.value)}
            placeholder={t('searchPlaceholder')}
            aria-label={t('searchPlaceholder')}
            slotProps={{ input: { readOnly: true } }}
          />
          {query && <IconButton size="small" onClick={() => setQuery('')} aria-label="Clear" sx={{ p: 0.5 }}><IconX2 size={17} /></IconButton>}
        </Card>

        {/* Journey planner */}
        <SearchCard state={state} setState={setState} lang={lang} t={t} onSearch={() => nav.go('search')} />

        {/* Quick actions */}
        <Box sx={{ display: 'grid', gridTemplateColumns: 'repeat(2, 1fr)', gap: 1, mb: 1 }}>
          {quick.map(q => (
            <Button key={q.label} variant="contained" size="large" onClick={q.act} sx={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'flex-start', px: 2, py: 1.5, borderRadius: 2, textTransform: 'none', fontWeight: 700, gap: 1, background: q.bg, color: 'common.white', '&:hover': { background: q.bg, opacity: 0.9 } }}>
              <Box sx={{ p: 0.5, borderRadius: 1, bgcolor: 'rgba(255,255,255,.2)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>{q.icon}</Box>
              {q.label}
            </Button>
          ))}
        </Box>

        {/* Popular routes */}
        <Box sx={{ mb: 0.5 }}>
          <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 0.5 }}>
            <Typography variant="h6" sx={{ fontWeight: 800, mb: 0 }}>{t('popularRoutes')}</Typography>
            <Button size="small" variant="text" onClick={() => nav.go('search')} sx={{ p: 0, minWidth: 0 }}>{t('seeAll')} <IconChevronRight size={15} /></Button>
          </Box>
          <Box sx={{ display: 'flex', gap: 0.5, overflowX: 'auto', px: -1, pb: 0.5, scrollbarWidth: 'none' }}>
            {POPULAR_ROUTES.map(([f, to]) => (
              <Button key={f + to} variant="outlined" size="small" onClick={() => { setState({ fromId: f, toId: to }); nav.go('search'); }} sx={{ px: 1.5, py: 0.75, borderRadius: '999px', whiteSpace: 'nowrap', display: 'flex', alignItems: 'center', gap: 0.5, minWidth: 0 }}>
                <IconMapPin size={14} style={{ color: 'info.main' }} /> {lang === 'bn' ? stationById(f).bn : stationById(f).en}
                <IconArrowRight2 size={13} style={{ color: 'text.secondary' }} /> {lang === 'bn' ? stationById(to).bn : stationById(to).en}
              </Button>
            ))}
          </Box>
        </Box>

        {/* Live / popular trains */}
        <Box sx={{ mb: 0.5 }}>
          <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 0.5 }}>
            <Typography variant="h6" sx={{ fontWeight: 800, mb: 0 }}>{t('liveTrains')}</Typography>
            <Button size="small" variant="text" onClick={() => nav.go('search')} sx={{ p: 0, minWidth: 0 }}>{t('seeAll')} <IconChevronRight size={15} /></Button>
          </Box>
          {!online && <Box sx={{ mb: 1 }}><ErrorState t={t} offline onRetry={load} /></Box>}
          {loading ? <SkeletonCards n={3} /> : error ? <ErrorState t={t} onRetry={load} /> :
            filtered.length === 0 ? <NoResults t={t} /> : (
              <Box sx={{ display: 'flex', flexDirection: 'column', gap: 1 }}>
                {filtered.map(tr => (
                  <TrainCard key={tr.id} train={tr} lang={lang} t={t} saved={state.savedIds.includes(tr.id)}
                    onToggleSave={toggleSave} onOpen={nav.openTrain} />
                ))}
              </Box>
            )}
          <Typography variant="caption" sx={{ mt: 1, color: 'text.secondary' }}>{t('demoNote')}</Typography>
        </Box>
      </Box>
    </div>
  );
}

/* ================= Screen 7 — Search & Filters ================= */
export function SearchScreen({ state, setState, lang, t, nav, toggleSave }: {
  state: AppState; setState: (p: Partial<AppState>) => void; lang: Lang; t: T; nav: Nav; toggleSave: (tr: Train) => void;
}) {
  const [cat, setCat] = useState('All');
  const [query, setQuery] = useState('');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(false);
  const [results, setResults] = useState<Train[]>([]);
  const [searched, setSearched] = useState(false);
  const abortRef = useRef<AbortController | null>(null);

  const run = (fromId = state.fromId, toId = state.toId, c = cat) => {
    abortRef.current?.abort();
    const ac = new AbortController(); abortRef.current = ac;
    setLoading(true); setError(false); setSearched(true);
    fetchTrains(fromId, toId, c, ac.signal)
      .then(list => {
        setResults(list);
        setState({ recent: [{ fromId, toId, dateISO: state.dateISO }, ...state.recent.filter(r => !(r.fromId === fromId && r.toId === toId))].slice(0, 6) });
      })
      .catch(e => { if (e?.name !== 'AbortError') setError(true); })
      .finally(() => { if (!ac.signal.aborted) setLoading(false); });
  };
  useEffect(() => { run(); return () => abortRef.current?.abort(); /* eslint-disable-next-line */ }, []);
  useEffect(() => { if (searched) run(state.fromId, state.toId, cat); /* eslint-disable-next-line */ }, [cat]);

  const shown = query.trim() ? results.filter(tr => `${tr.en} ${tr.bn} ${tr.no}`.toLowerCase().includes(query.trim().toLowerCase())) : results;
  const cats = ['All', 'Intercity', 'Express', 'Mail', 'Local'];

  return (
    <div className="screen-scroll">
      <AppBar lang={lang} t={t} back onBack={() => nav.go('home')} title={t('searchTitle')} subtitle={`${lang === 'bn' ? stationById(state.fromId).bn : stationById(state.fromId).en} → ${lang === 'bn' ? stationById(state.toId).bn : stationById(state.toId).en}`} />
      <Box sx={{ p: 1, display: 'flex', flexDirection: 'column', gap: 1 }}>
        <SearchCard state={state} setState={setState} lang={lang} t={t} onSearch={() => run()} />
        <Card sx={{ p: 1.5, display: 'flex', alignItems: 'center', gap: 1, borderRadius: 2, mb: 0.5 }}>
          <IconSearch2 size={18} style={{ color: 'primary.main' }} />
          <TextField
            size="small"
            sx={{ flex: 1, minWidth: 0, border: 'none', outline: 'none', background: 'transparent', fontSize: 14, '& .MuiOutlinedInput-root': { border: 'none', background: 'transparent', boxShadow: 'none' } }}
            value={query}
            onChange={e => setQuery(e.target.value)}
            placeholder={t('searchTrainsHint')}
            aria-label={t('searchTrainsHint')}
            slotProps={{ input: { readOnly: true } }}
          />
          {query && <IconButton size="small" onClick={() => setQuery('')} aria-label="Clear" sx={{ p: 0.5 }}><IconX2 size={16} /></IconButton>}
        </Card>
        <Box sx={{ mb: 0.5 }}>
          <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 0.5 }}>
            <Typography variant="caption" sx={{ textTransform: 'uppercase', fontWeight: 700, fontSize: '0.7rem', mb: 0, color: 'text.secondary' }}>{t('filters')}</Typography>
            <Button size="small" variant="text" onClick={() => { setCat('All'); setQuery(''); }} sx={{ p: 0, minWidth: 0 }}>{t('reset')}</Button>
          </Box>
          <Box sx={{ display: 'flex', gap: 0.5, overflowX: 'auto', px: -0.5, pb: 0.5 }}>
            {cats.map(c => (
              <Button key={c} variant={cat === c ? 'contained' : 'outlined'} size="small" onClick={() => setCat(c)} sx={{ px: 1, py: 0.5, borderRadius: '999px', whiteSpace: 'nowrap', minWidth: 0 }}>
                {c === 'All' ? t('all') : c}
              </Button>
            ))}
          </Box>
        </Box>
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5, mb: 0.5 }}>
          <Typography variant="body2" sx={{ fontWeight: 700, fontSize: '0.875rem', color: 'text.secondary', whiteSpace: 'nowrap' }}>
            {loading ? t('loading') : `${bnNum(shown.length, lang)} ${lang === 'bn' ? 'টি ট্রেন' : 'trains'}`}
          </Typography>
          <DemoTag t={t} />
        </Box>
        {loading ? <SkeletonCards n={3} /> : error ? <ErrorState t={t} onRetry={() => run()} /> :
          shown.length === 0 ? <EmptyState icon={<IconSearchX size={32} />} title={query ? t('noMatch') : t('noResults')} sub={t('noResultsSub')} /> : (
            <Box sx={{ display: 'flex', flexDirection: 'column', gap: 1 }}>
              {shown.map(tr => (
                <TrainCard key={tr.id} train={tr} lang={lang} t={t} saved={state.savedIds.includes(tr.id)} onToggleSave={toggleSave} onOpen={nav.openTrain} />
              ))}
            </Box>
          )}
      </Box>
    </div>
  );
}

/* ================= Screen 5 — Train Details ================= */
export function TrainDetailsScreen({ train, lang, t, nav, saved, onToggleSave, onBack }: {
  train: Train; lang: Lang; t: T; nav: Nav; saved: boolean; onToggleSave: (tr: Train) => void; onBack: () => void;
}) {
  const [tab, setTab] = useState<'schedule' | 'route' | 'about'>('schedule');
  const from = stationById(train.fromId), to = stationById(train.toId);
  const name = lang === 'bn' ? train.bn : train.en;
  const liveIdx = train.live ? train.stops.findIndex(s => s.stationId === train.live!.nextStationId) : -1;
  const stateOf = (i: number): 'passed' | 'current' | 'upcoming' => {
    if (!train.live) return i === 0 ? 'current' : 'upcoming';
    if (i < liveIdx) return 'passed';
    if (i === liveIdx) return 'current';
    return 'upcoming';
  };
  const dirLabel = train.no && Number(train.no) % 2 === 1 ? t('up') : t('down');

  return (
    <div className="screen-scroll">
      <AppBar lang={lang} t={t} back onBack={onBack} title={name} subtitle={`#${bnNum(train.no, lang)} · ${train.category}`} />
      <Box sx={{ p: 1, display: 'flex', flexDirection: 'column', gap: 1 }}>
        {/* Header card */}
        <Card sx={{ borderRadius: 3, overflow: 'hidden', color: 'common.white', p: 2, mb: 0.5, position: 'relative', boxShadow: 'var(--shadow-lg)' }} style={{ background: 'linear-gradient(120deg,#062a4d,#0a3a66 60%,#065f56)' }}>
          <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', gap: 1 }}>
            <Box sx={{ minWidth: 0 }}>
              <Typography variant="h5" sx={{ fontWeight: 800, lineHeight: 1.25, mb: 0.5 }}>{name}</Typography>
              <Typography variant="body2" sx={{ fontSize: '0.875rem', opacity: 0.85, mt: 0.5, mb: 0, color: 'common.white' }}>{lang === 'bn' ? train.en : train.bn}</Typography>
            </Box>
            <Chip label={`#${bnNum(train.no, lang)}`} size="small" sx={{ color: '#3e2723', bgcolor: '#ffb300', fontSize: 13, px: 1.5, py: 0.5 }} />
          </Box>
          <Box sx={{ display: 'flex', gap: 0.5, mt: 1, flexWrap: 'wrap' }}>
            <StatusChip status={train.status} delayMin={train.delayMin} t={t} lang={lang} />
            <Chip label={train.category} size="small" sx={{ color: 'common.white', bgcolor: 'rgba(255,255,255,.15)' }} />
            <DemoTag t={t} />
          </Box>
          <Box sx={{ mt: 0.5, mx: -0.5 }}><TrainArt height={92} /></Box>
        </Card>

        {/* Meta grid */}
        <Card sx={{ p: 2, borderRadius: 2, mb: 0.5 }}>
          <Box sx={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '14px 16px' }}>
            {[
              [t('trainNo'), bnNum(train.no, lang)],
              [t('category'), train.category],
              [t('route'), `${lang === 'bn' ? from.bn : from.en} → ${lang === 'bn' ? to.bn : to.en}`],
              [t('direction'), dirLabel],
              [t('operatingDays'), train.days.map(d => bnNum(d, lang)).join(' · ')],
              [t('lastUpdated'), train.live ? `${bnNum(train.live.updatedMinAgo, lang)} ${t('minAgo')}` : '—'],
            ].map(([k, v], idx) => (
              <Box key={k}>
                <Typography variant="caption" sx={{ textTransform: 'uppercase', fontWeight: 700, fontSize: '0.7rem', mb: 0.25, color: 'text.secondary' }}>{k}</Typography>
                <Typography variant="body2" sx={{ fontWeight: 700, fontSize: 14, mb: 0 }}>{v}</Typography>
              </Box>
            ))}
          </Box>
        </Card>

        {/* Track live / save */}
        {train.live ? (
          <Button variant="contained" size="large" fullWidth onClick={() => nav.openMap(train)} sx={{ mb: 0.5, borderRadius: 2, minHeight: 48 }}>
            <IconMapIcon size={19} /> {t('trackLive')} · {bnNum(train.live.speedKmh, lang)} {t('kmph')}
          </Button>
        ) : (
          <Card sx={{ p: 1.5, display: 'flex', gap: 1, alignItems: 'flex-start', borderRadius: 2, mb: 0.5 }}>
            <Box sx={{ color: 'warning.main', mt: 0.25 }}><IconInfo2 size={20} /></Box>
            <Box>
              <Typography variant="body2" sx={{ fontWeight: 700, fontSize: 14, mb: 0.25 }}>{t('trackingUnavailable')}</Typography>
              <Typography variant="caption" sx={{ color: 'text.secondary', lineHeight: 1.55, mb: 0 }}>{t('trackingUnavailableSub')}</Typography>
            </Box>
          </Card>
        )}
        <Button variant="outlined" size="large" fullWidth onClick={() => onToggleSave(train)} aria-pressed={saved} sx={{ mb: 0.5, borderRadius: 2, minHeight: 48, color: saved ? 'secondary.main' : 'text.secondary', borderColor: saved ? 'secondary.main' : 'divider' }}>
          <IconBookmark size={18} style={{ color: saved ? 'secondary.main' : 'text.secondary' }} />
          {saved ? t('removeSaved') : t('addSaved')}
        </Button>

        {/* Tabs */}
        <Tabs value={tab} onChange={(_, v) => setTab(v)} sx={{ mb: 0.5, borderRadius: 2, border: '1px solid', borderColor: 'divider', bgcolor: 'background.paper' }} variant="scrollable">
          {(['schedule', 'route', 'about'] as const).map(tb => (
            <Tab key={tb} label={tb === 'schedule' ? t('schedule') : tb === 'route' ? t('route') : t('about')} />
          ))}
        </Tabs>

        {tab === 'schedule' && (
          <Card sx={{ p: 1.5, borderRadius: 2, mb: 0.5 }}>
            <Box sx={{ display: 'flex', flexDirection: 'column', gap: 1 }}>
              {train.stops.map((s, i) => {
                const st = stationById(s.stationId);
                const stt = stateOf(i);
                return (
                  <Box key={i} sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 0.5 }}>
                    <Box sx={{ width: 8, height: 8, borderRadius: '50%', bgcolor: stt === 'passed' ? 'success.main' : stt === 'current' ? 'primary.main' : 'text.disabled' }} />
                    <Button variant="text" startIcon={<></>} onClick={() => nav.openStation(s.stationId)} aria-label={lang === 'bn' ? st.bn : st.en} sx={{ flex: 1, textAlign: 'left', minWidth: 0, p: 0, justifyContent: 'flex-start', color: 'inherit' }}>
                      <Box sx={{ display: 'flex', justifyContent: 'space-between', gap: 0.5, alignItems: 'baseline', mb: 0.25 }}>
                        <Typography variant="body2" sx={{ fontWeight: 700, fontSize: 15, mb: 0 }}>{lang === 'bn' ? st.bn : st.en}</Typography>
                        <Chip label={stt === 'passed' ? t('passed') : stt === 'current' ? t('current') : t('upcoming')} size="small" sx={{ color: stt === 'passed' ? 'success.main' : stt === 'current' ? 'primary.main' : 'text.secondary', borderColor: stt === 'passed' ? 'success.light' : stt === 'current' ? 'primary.light' : 'divider' }} />
                      </Box>
                      <Box sx={{ display: 'flex', gap: 1, flexWrap: 'wrap', fontSize: '0.875rem', color: 'text.secondary' }}>
                        <Typography sx={{ mb: 0 }}>{t('arrivals')} <b>{bnNum(s.arr, lang)}</b></Typography>
                        <Typography sx={{ mb: 0 }}>{t('departures')} <b>{bnNum(s.dep, lang)}</b></Typography>
                        {s.platform && <Typography sx={{ mb: 0 }}>{t('platform')} <b>{bnNum(s.platform, lang)}</b></Typography>}
                      </Box>
                    </Button>
                  </Box>
                );
              })}
            </Box>
            <Typography variant="caption" sx={{ mt: 0.5, color: 'text.secondary', lineHeight: 1.55, mb: 0 }}>{t('scheduled')} · {t('estimated')} · {t('actual')} — {t('demoNote')}</Typography>
          </Card>
        )}

        {tab === 'route' && (
          <Box sx={{ display: 'flex', flexDirection: 'column', gap: 1, mb: 0.5 }}>
            <Card sx={{ p: 1.5, borderRadius: 2 }}>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                <Typography variant="body2" sx={{ fontWeight: 800, fontSize: 16, mb: 0 }}>{lang === 'bn' ? from.bn : from.en}</Typography>
                <Box sx={{ flex: 1, height: 3, borderRadius: '99px', background: 'linear-gradient(90deg,success.main,primary.main)' }} />
                <Typography variant="body2" sx={{ fontWeight: 800, fontSize: 16, mb: 0 }}>{lang === 'bn' ? to.bn : to.en}</Typography>
              </Box>
              <Box sx={{ display: 'flex', justifyContent: 'space-between', fontSize: 12, color: 'text.secondary', mt: 0.5 }}>
                <Typography>{bnNum(train.dep, lang)}</Typography><Typography>{bnNum(train.duration, lang)}</Typography><Typography>{bnNum(train.arr, lang)}</Typography>
              </Box>
            </Card>
            <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 0.5 }}>
              {train.stops.map((s, i) => {
                const st = stationById(s.stationId);
                return <Button key={i} variant="outlined" size="small" onClick={() => nav.openStation(s.stationId)} sx={{ px: 1, py: 0.5, borderRadius: '999px', whiteSpace: 'nowrap', minWidth: 0, display: 'flex', alignItems: 'center', gap: 0.5 }}><IconMapPin size={13} style={{ color: 'info.main' }} />{lang === 'bn' ? st.bn : st.en}</Button>;
              })}
            </Box>
            <Button variant="contained" size="large" fullWidth onClick={() => nav.openMap(train)} disabled={!train.live} sx={{ mt: 0.5, borderRadius: 2, minHeight: 48 }}>
              <IconMapIcon size={18} /> {train.live ? t('trackLive') : t('trackingUnavailable')}
            </Button>
          </Box>
        )}

        {tab === 'about' && (
          <Card sx={{ p: 2, borderRadius: 2, mb: 0.5, display: 'flex', flexDirection: 'column', gap: 1, fontSize: 14, color: 'text.secondary', lineHeight: 1.65 }}>
            <Typography sx={{ mb: 0.5 }}><b>{name}</b> ({train.category}, #{bnNum(train.no, lang)}) runs from{' '}<b>{lang === 'bn' ? from.bn : from.en}</b> to{' '}<b>{lang === 'bn' ? to.bn : to.en}</b> in about {bnNum(train.duration, lang)}.</Typography>
            <Typography sx={{ mb: 0.5 }}>{t('operatingDays')}: {train.days.map(d => bnNum(d, lang)).join(', ')}.</Typography>
            <Typography sx={{ mb: 0.5 }}>{t('demoNote')}</Typography>
            <DemoTag t={t} />
          </Card>
        )}
      </Box>
    </div>
  );
}

/* ================= Screen 6 — Station Information ================= */
export function StationScreen({ stationId, lang, t, nav, onBack, savedIds, toggleSave }: {
  stationId: string; lang: Lang; t: T; nav: Nav; onBack: () => void; savedIds: string[]; toggleSave: (tr: Train) => void;
}) {
  const [tab, setTab] = useState<'arrivals' | 'departures' | 'info'>('arrivals');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(false);
  const [trains, setTrains] = useState<Train[]>([]);
  const st = stationById(stationId);

  const load = () => {
    setLoading(true); setError(false);
    fetchStationTrains(stationId).then(setTrains).catch(() => setError(true)).finally(() => setLoading(false));
  };
  useEffect(load, [stationId]);

  const rows = useMemo(() => {
    const list = trains.map(tr => {
      const stop = tr.stops.find(s => s.stationId === stationId)!;
      const isOrigin = tr.stops[0].stationId === stationId;
      const isTerminus = tr.stops[tr.stops.length - 1].stationId === stationId;
      return { tr, stop, isOrigin, isTerminus };
    });
    if (tab === 'arrivals') return list.filter(r => !r.isOrigin);
    if (tab === 'departures') return list.filter(r => !r.isTerminus);
    return list;
  }, [trains, tab, stationId]);

  return (
    <div className="screen-scroll">
      <AppBar lang={lang} t={t} back onBack={onBack} title={lang === 'bn' ? st.bn : st.en} subtitle={t('stationInfo')} />
      <div style={{ padding: '2px 18px 26px', display: 'flex', flexDirection: 'column', gap: 16 }}>
        {/* Hero */}
        <Card sx={{ borderRadius: 3, overflow: 'hidden', color: 'common.white', p: 2, mb: 0.5, position: 'relative', boxShadow: 'var(--shadow-lg)' }} style={{ background: 'linear-gradient(120deg,#062a4d,#0a3a66 60%,#065f56)' }}>
          <Box sx={{ display: 'flex', gap: 1, alignItems: 'center' }}>
            <Box sx={{ width: 54, height: 54, borderRadius: 2, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0, bgcolor: 'rgba(255,255,255,.14)' }}><IconBuilding2 size={28} /></Box>
            <Box sx={{ minWidth: 0 }}>
              <Typography variant="h5" sx={{ fontWeight: 800, lineHeight: 1.2, mb: 0.25 }}>{lang === 'bn' ? st.bn : st.en}</Typography>
              <Typography variant="body2" sx={{ fontSize: '0.875rem', opacity: 0.85, mb: 0 }}>{lang === 'bn' ? st.en : st.bn}</Typography>
            </Box>
            <Chip label={st.code} size="small" sx={{ ml: 'auto', color: '#3e2723', bgcolor: '#ffb300', fontSize: 13, px: 1.5, py: 0.5 }} />
          </Box>
          <Box sx={{ display: 'flex', gap: 1, mt: 1, flexWrap: 'wrap', fontSize: '0.875rem', opacity: 0.85 }}>
            <Box sx={{ display: 'inline-flex', gap: 0.5, alignItems: 'center' }}><IconMapPin size={14} /> {t('location')}: {st.district}, Bangladesh</Box>
            <Box sx={{ display: 'inline-flex', gap: 0.5, alignItems: 'center' }}><IconNavigation size={14} /> {st.lat.toFixed(4)}°, {st.lng.toFixed(4)}°</Box>
          </Box>
          <Box sx={{ mt: 1 }}><DemoTag t={t} /></Box>
        </Card>

        <Tabs value={tab} onChange={(_, v) => setTab(v)} sx={{ mb: 0.5, borderRadius: 2, border: '1px solid', borderColor: 'divider', bgcolor: 'background.paper' }} variant="scrollable">
          {(['arrivals', 'departures', 'info'] as const).map(tb => (
            <Tab key={tb} label={tb === 'arrivals' ? t('arrivals') : tb === 'departures' ? t('departures') : t('info')} />
          ))}
        </Tabs>

        {tab !== 'info' ? (
          <>
            <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 0.5 }}>
              <Typography variant="h6" sx={{ fontWeight: 800, mb: 0 }}>{t('upcomingTrains')}</Typography>
              <Chip label={bnNum(rows.length, lang)} size="small" sx={{ color: 'primary.main', borderColor: 'primary.light' }} />
            </Box>
            {loading ? <SkeletonCards n={3} /> : error ? <ErrorState t={t} onRetry={load} /> :
              rows.length === 0 ? <EmptyState icon={<IconTrain size={32} />} title={t('noStationTrains')} sub={t('noResultsSub')} /> : (
                <Box sx={{ display: 'flex', flexDirection: 'column', gap: 0.5 }}>
                  {rows.map(({ tr, stop }) => (
                    <Card key={tr.id} sx={{ p: 1.5, borderRadius: 2, cursor: 'pointer', '&:hover': { bgcolor: 'action.hover' } }} onClick={() => nav.openTrain(tr)} onKeyDown={e => { if (e.key === 'Enter') nav.openTrain(tr); }} role="button" tabIndex={0}>
                      <Box sx={{ display: 'flex', gap: 1, alignItems: 'center' }}>
                        <Box sx={{ p: 0.5, borderRadius: 1, bgcolor: 'rgba(0,210,184,.12)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}><IconTrain size={32} style={{ color: 'info.main' }} /></Box>
                        <Box sx={{ flex: 1, minWidth: 0 }}>
                          <Typography variant="body2" sx={{ fontWeight: 700, fontSize: 15, mb: 0.25, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{lang === 'bn' ? tr.bn : tr.en} <Typography sx={{ fontWeight: 600, color: 'text.secondary', display: 'inline', ml: 0.5 }}>{`#${bnNum(tr.no, lang)}`}</Typography></Typography>
                          <Typography variant="caption" sx={{ color: 'text.secondary', mb: 0 }}>
                            {tab === 'arrivals' ? t('arrivals') : t('departures')}: <b>{bnNum(tab === 'arrivals' ? stop.arr : stop.dep, lang)}</b>{stop.platform && ` · ${t('platform')} ${bnNum(stop.platform, lang)}`}
                          </Typography>
                        </Box>
                        <StatusChip status={tr.status} delayMin={tr.delayMin} t={t} lang={lang} />
                      </Box>
                    </Card>
                  ))}
                </Box>
              )}
          </>
        ) : (
          <Card sx={{ p: 2, borderRadius: 2, mb: 0.5, display: 'flex', flexDirection: 'column', gap: 1 }}>
            {[
              [t('code'), st.code],
              [t('location'), `${st.district}, Bangladesh`],
              [t('stationInfo'), `${lang === 'bn' ? st.bn : st.en} (${st.code})`],
            ].map(([k, v]) => (
              <Box key={k} sx={{ display: 'flex', justifyContent: 'space-between', gap: 1 }}>
                <Typography variant="body2" sx={{ color: 'text.secondary', fontSize: '0.875rem', mb: 0 }}>{k}</Typography>
                <Typography variant="body2" sx={{ fontWeight: 700, color: 'text.primary', fontSize: '0.875rem', mb: 0, textAlign: 'right' }}>{v}</Typography>
              </Box>
            ))}
            <Box sx={{ borderTop: '1px solid', borderColor: 'divider', pt: 1, mt: 0.5 }}>
              <Typography variant="caption" sx={{ textTransform: 'uppercase', fontWeight: 700, fontSize: '0.7rem', mb: 0.5, color: 'text.secondary' }}>{t('facilities')}</Typography>
              <Typography variant="body2" sx={{ color: 'text.secondary', lineHeight: 1.6, mb: 0 }}>{t('demoNote')}</Typography>
            </Box>
          </Card>
        )}

        <Box sx={{ display: 'flex', gap: 0.5, mt: 0.5 }}>
          <Button variant="contained" size="large" fullWidth onClick={() => {
            const tr = trains.find(x => x.live) ?? TRAINS.find(x => x.live);
            if (tr) nav.openMap(tr); else nav.toast(t('trackingUnavailable'));
          }} sx={{ borderRadius: 2, minHeight: 48 }}><IconMapIcon size={18} /> {t('viewOnMap')}</Button>
          <Button variant="outlined" size="large" fullWidth onClick={() => nav.toast(`${t('routeToStation')}: ${lang === 'bn' ? st.bn : st.en}`)} sx={{ borderRadius: 2, minHeight: 48 }}><IconNavigation size={17} style={{ color: 'primary.main' }} /> {t('routeToStation')}</Button>
        </Box>
      </div>
    </div>
  );
}

/* ================= Screen 9 — Saved Journeys ================= */
export function SavedScreen({ state, lang, t, nav, toggleSave, clearSaved, setAlert }: {
  state: AppState; lang: Lang; t: T; nav: Nav; toggleSave: (tr: Train) => void;
  clearSaved: () => void; setAlert: (id: string, on: boolean) => void;
}) {
  const [tab, setTab] = useState<'trains' | 'recent'>('trains');
  const [confirm, setConfirm] = useState(false);
  const savedTrains = TRAINS.filter(tr => state.savedIds.includes(tr.id));

  return (
    <div className="screen-scroll">
      <AppBar lang={lang} t={t} title={t('savedJourneys')} subtitle={t('savedTrains')} />
      <div style={{ padding: '2px 18px 26px', display: 'flex', flexDirection: 'column', gap: 16 }}>
        <Tabs value={tab} onChange={(_, v) => setTab(v)} sx={{ mb: 0.5, borderRadius: 2, border: '1px solid', borderColor: 'divider', bgcolor: 'background.paper' }} variant="scrollable">
          <Tab label={t('savedTrains')} value="trains" />
          <Tab label={t('recentSearches')} value="recent" />
        </Tabs>

        {tab === 'trains' ? (
          savedTrains.length === 0 ? (
            <EmptyState icon={<IconBookmark size={32} />} title={t('emptySaved')} sub={t('emptySavedSub')}
              action={<Button variant="contained" size="large" onClick={() => nav.go('search')} sx={{ mt: 1, borderRadius: 2, minHeight: 48 }}>{t('searchTrains')}</Button>} />
          ) : (
            <>
              <Box sx={{ display: 'flex', flexDirection: 'column', gap: 0.5 }}>
                {savedTrains.map(tr => {
                  const alertOn = !!state.alerts[tr.id];
                  return (
                    <Box key={tr.id} sx={{ display: 'flex', flexDirection: 'column', gap: 0.5 }}>
                      <TrainCard train={tr} lang={lang} t={t} saved onToggleSave={toggleSave} onOpen={nav.openTrain} />
                      <Card sx={{ p: 1, display: 'flex', alignItems: 'center', gap: 1, borderRadius: 2 }}>
                        <IconBellRing size={17} style={{ color: alertOn ? 'primary.main' : 'text.disabled' }} />
                        <Box sx={{ flex: 1 }}><Typography variant="body2" sx={{ fontWeight: 600, fontSize: '0.875rem', mb: 0, color: 'text.primary' }}>{t('trackAlerts')}</Typography><Typography variant="caption" sx={{ color: 'text.secondary', mb: 0 }}>{alertOn ? t('notificationsOn') : t('notificationsOff')}</Typography></Box>
                        <Switch size="small" checked={alertOn} onChange={() => setAlert(tr.id, !alertOn)} sx={{ color: alertOn ? 'primary.main' : 'text.disabled' }} />
                      </Card>
                    </Box>
                  );
                })}
              </Box>
              <Button variant="outlined" size="large" fullWidth onClick={() => setConfirm(true)} sx={{ mt: 0.5, borderRadius: 2, minHeight: 48, color: 'error.main', borderColor: 'error.main' }}>
                <IconTrash2 size={17} /> {t('clearAll')}
              </Button>
            </>
          )
        ) : state.recent.length === 0 ? (
          <EmptyState icon={<IconClock size={32} style={{ color: 'primary.main' }} />} title={t('noResults')} sub={t('noResultsSub')} />
        ) : (
          <Box sx={{ display: 'flex', flexDirection: 'column', gap: 0.5 }}>
            {state.recent.map((r, i) => (
              <Card key={i} sx={{ p: 1.5, display: 'flex', alignItems: 'center', gap: 1, borderRadius: 2, cursor: 'pointer', '&:hover': { bgcolor: 'action.hover' } }} onClick={() => nav.go('search')} role="button" tabIndex={0}>
                <Box sx={{ width: 40, height: 40, borderRadius: 2, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0, bgcolor: 'background.paper' }}><IconClock size={19} style={{ color: 'primary.main' }} /></Box>
                <Box sx={{ flex: 1, minWidth: 0 }}>
                  <Typography variant="body2" sx={{ fontWeight: 700, fontSize: '0.875rem', mb: 0.25, color: 'text.primary' }}>{lang === 'bn' ? stationById(r.fromId).bn : stationById(r.fromId).en} → {lang === 'bn' ? stationById(r.toId).bn : stationById(r.toId).en}</Typography>
                  <Typography variant="caption" sx={{ color: 'text.secondary', mb: 0 }}>{fmtDate(new Date(r.dateISO + 'T00:00:00'), lang)}</Typography>
                </Box>
                <IconChevronRight size={18} style={{ color: 'text.disabled' }} />
              </Card>
            ))}
          </Box>
        )}
      </div>

      {confirm && (
        <Dialog open onClose={() => setConfirm(false)} maxWidth="sm" fullWidth>
          <DialogContent sx={{ p: 3, display: 'flex', flexDirection: 'column', alignItems: 'center', textAlign: 'center', gap: 1 }}>
            <Box sx={{ width: 58, height: 58, borderRadius: '50%', bgcolor: 'error.light', color: 'error.main', display: 'flex', alignItems: 'center', justifyContent: 'center', mb: 1 }}><IconTrash2 size={26} /></Box>
            <Typography variant="h6" sx={{ fontWeight: 800, mb: 0.5 }}>{t('confirmClear')}</Typography>
            <Typography variant="body2" sx={{ color: 'text.secondary', lineHeight: 1.6, mb: 2 }}>{t('confirmClearSub')}</Typography>
            <Box sx={{ display: 'flex', gap: 0.5, width: '100%' }}>
              <Button variant="outlined" size="large" fullWidth onClick={() => setConfirm(false)} sx={{ borderRadius: 2, minHeight: 48 }}>{t('cancel')}</Button>
              <Button variant="contained" size="large" fullWidth onClick={() => { clearSaved(); setConfirm(false); }} sx={{ borderRadius: 2, minHeight: 48 }}>{t('clear')}</Button>
            </Box>
          </DialogContent>
        </Dialog>
      )}
    </div>
  );
}

/* ================= Screen 8 — Settings ================= */
export function SettingsScreen({ state, setState, lang, t, nav, onReplayOnboarding, onLogout }: {
  state: AppState; setState: (p: Partial<AppState>) => void; lang: Lang; t: T; nav: Nav;
  onReplayOnboarding: () => void; onLogout: () => void;
}) {
  const [sheet, setSheet] = useState<null | 'language' | 'theme' | 'privacy' | 'help' | 'about' | 'location'>(null);
  const [locState, setLocState] = useState<'granted' | 'denied' | 'prompt'>('prompt');
  useEffect(() => {
    if (!('permissions' in navigator)) return;
    navigator.permissions.query({ name: 'geolocation' as PermissionName })
      .then(p => { setLocState(p.state as typeof locState); p.onchange = () => setLocState(p.state as typeof locState); })
      .catch(() => {});
  }, []);
  const locLabel = locState === 'granted' ? t('alwaysAllow') : locState === 'denied' ? t('denied') : t('notAsked');

  const requestLoc = () => {
    if (!navigator.geolocation) { nav.toast(t('serviceUnavailable')); return; }
    navigator.geolocation.getCurrentPosition(
      () => { setLocState('granted'); nav.toast(t('alwaysAllow')); },
      () => { setLocState('denied'); nav.toast(t('denied')); },
      { timeout: 8000 },
    );
  };

  const Row = ({ icon, bg, label, value, onClick, chevron = true }: { icon: React.ReactNode; bg: string; label: string; value?: string; onClick?: () => void; chevron?: boolean }) => (
    <Card sx={{ p: 1, display: 'flex', alignItems: 'center', gap: 1, borderRadius: 2, cursor: onClick ? 'pointer' : 'default', '&:hover': { bgcolor: onClick ? 'action.hover' : undefined } }} onClick={onClick} role="button" tabIndex={0}>
      <Box sx={{ p: 0.5, borderRadius: 1, display: 'flex', alignItems: 'center', justifyContent: 'center', bgcolor: bg }}>{icon}</Box>
      <Box sx={{ flex: 1, minWidth: 0 }}>
        <Typography variant="body2" sx={{ fontWeight: 700, fontSize: '0.875rem', mb: 0.125, color: 'text.primary' }}>{label}</Typography>
        {value && <Typography variant="caption" sx={{ color: 'text.secondary', mb: 0 }}>{value}</Typography>}
      </Box>
      {chevron && <IconChevronRight size={18} style={{ color: 'text.disabled' }} />}
    </Card>
  );

  return (
    <div className="screen-scroll">
      <AppBar lang={lang} t={t} title={t('settings')} />
      <Box sx={{ p: 1, display: 'flex', flexDirection: 'column', gap: 0.5 }}>
        {/* Profile */}
        <Card sx={{ p: 1.5, display: 'flex', alignItems: 'center', gap: 1, borderRadius: 2 }}>
          <Box sx={{ width: 54, height: 54, borderRadius: '50%', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0, bgcolor: 'linear-gradient(135deg,#00bfa6,#2196f3)', color: 'common.white', fontWeight: 800, fontSize: 20 }}>R</Box>
          <Box sx={{ flex: 1, minWidth: 0 }}>
            <Typography variant="body2" sx={{ fontWeight: 800, fontSize: 16, mb: 0.125, color: 'text.primary' }}>{t('guestUser')}</Typography>
            <Typography variant="caption" sx={{ color: 'text.secondary', mb: 0 }}>{t('guestSub')}</Typography>
          </Box>
          <Chip label={t('demoData')} icon={<IconBadgeCheck size={12} />} size="small" sx={{ color: 'success.main', borderColor: 'success.light' }} />
        </Card>

        {/* Appearance */}
        <Card sx={{ p: 1.5, borderRadius: 2 }}>
          <Typography variant="caption" sx={{ textTransform: 'uppercase', fontWeight: 700, fontSize: '0.7rem', mb: 0.5, color: 'text.secondary' }}>{t('appearance')}</Typography>
          <Box sx={{ display: 'flex', gap: 0.5, role: 'radiogroup', ariaLabel: t('theme') }}>
            {([['light', t('light'), <IconSun key="l" size={16} />], ['dark', t('dark'), <IconMoon key="d" size={16} />], ['system', t('system'), <IconMonitor2 key="s" size={16} />]] as const).map(([code, label, icon]) => (
              <Button key={code} variant="outlined" size="small" onClick={() => { setState({ themeMode: code }); nav.toast(label); }} sx={{ px: 1, py: 0.5, borderRadius: 1, textTransform: 'none', fontWeight: 700, minWidth: 0, display: 'flex', alignItems: 'center', gap: 0.5, color: state.themeMode === code ? 'primary.main' : 'text.secondary', borderColor: state.themeMode === code ? 'primary.main' : 'divider' }}>
                {icon} {label}
              </Button>
            ))}
          </Box>
        </Card>

        <Row icon={<IconGlobe size={20} />} bg="linear-gradient(135deg,#2196f3,#1565c0)" label={t('language')}
          value={lang === 'bn' ? `${t('bangla')} / English` : `বাংলা / ${t('english')}`} onClick={() => setSheet('language')} />

        <Card sx={{ p: 1, display: 'flex', alignItems: 'center', gap: 1, borderRadius: 2, cursor: 'default' }}>
          <Box sx={{ p: 0.5, borderRadius: 1, display: 'flex', alignItems: 'center', justifyContent: 'center', bgcolor: 'linear-gradient(135deg,#ff9800,#f4511e)' }}><IconBellRing size={20} /></Box>
          <Box sx={{ flex: 1, minWidth: 0 }}>
            <Typography variant="body2" sx={{ fontWeight: 700, fontSize: '0.875rem', mb: 0.125, color: 'text.primary' }}>{t('notifications')}</Typography>
            <Typography variant="caption" sx={{ color: 'text.secondary', mb: 0 }}>{state.notifications ? t('notificationsOn') : t('notificationsOff')}</Typography>
          </Box>
          <Switch size="small" checked={state.notifications} onChange={() => { setState({ notifications: !state.notifications }); nav.toast(!state.notifications ? t('notificationsOn') : t('notificationsOff')); }} />
        </Card>

        <Row icon={<IconMapPin size={20} />} bg="linear-gradient(135deg,#00bfa6,#00897b)" label={t('locationAccess')} value={locLabel} onClick={() => setSheet('location')} />
        <Row icon={<IconShieldCheck size={20} />} bg="linear-gradient(135deg,#26a69a,#00695c)" label={t('privacy')} onClick={() => setSheet('privacy')} />
        <Row icon={<IconCircleHelp size={20} />} bg="linear-gradient(135deg,#5c6bc0,#283593)" label={t('help')} onClick={() => setSheet('help')} />
        <Row icon={<IconInfo2 size={20} />} bg="linear-gradient(135deg,#78909c,#37474f)" label={t('aboutApp')} onClick={() => setSheet('about')} />
        <Row icon={<IconSparkles size={20} />} bg="linear-gradient(135deg,#ec407a,#ad1457)" label={lang === 'bn' ? 'অনবোর্ডিং আবার দেখুন' : 'Replay onboarding'} onClick={onReplayOnboarding} />

        <Button variant="outlined" size="large" fullWidth onClick={onLogout} sx={{ mt: 0.5, borderRadius: 2, minHeight: 48, color: 'error.main', borderColor: 'error.main' }}>
          <IconLogout2 size={18} /> {t('logout')}
        </Button>
        <Typography variant="caption" sx={{ textAlign: 'center', color: 'text.secondary', mt: 0.5, mb: 0 }}>RailBondhu v1.0.0 · {t('demoNote')}</Typography>
      </Box>

      {sheet && (
        <Dialog open onClose={() => setSheet(null)} maxWidth="sm" fullWidth>
          <DialogContent sx={{ p: 3, display: 'flex', flexDirection: 'column', alignItems: 'center', textAlign: 'center', gap: 1 }}>
            <Box sx={{ width: 58, height: 58, borderRadius: '50%', bgcolor: 'error.light', color: 'error.main', display: 'flex', alignItems: 'center', justifyContent: 'center', mb: 1 }}><IconTrash2 size={26} /></Box>
            <Typography variant="h6" sx={{ fontWeight: 800, mb: 0.5 }}>{t('confirmClear')}</Typography>
            <Typography variant="body2" sx={{ color: 'text.secondary', lineHeight: 1.6, mb: 2 }}>{t('confirmClearSub')}</Typography>
            <Box sx={{ display: 'flex', gap: 0.5, width: '100%' }}>
              <Button variant="outlined" size="large" fullWidth onClick={() => setSheet(null)} sx={{ borderRadius: 2, minHeight: 48 }}>{t('cancel')}</Button>
              <Button variant="contained" size="large" fullWidth onClick={() => { onLogout(); setSheet(null); }} sx={{ borderRadius: 2, minHeight: 48 }}>{t('clear')}</Button>
            </Box>
          </DialogContent>
        </Dialog>
      )}
    </div>
  );
}

/* ================= Screen 10 — Admin Dashboard ================= */
export function AdminDashboardScreen({ state, lang, t, nav, onBack }: {
  state: AppState; lang: Lang; t: T; nav: Nav; onBack: () => void;
}) {
  const [tab, setTab] = useState<'stations' | 'trains' | 'live' | 'audit'>('stations');
  const [stations, setStations] = useState<Database['public']['Tables']['stations']['Row'][]>([]);
  const [trains, setTrains] = useState<Database['public']['Tables']['trains']['Row'][]>([]);
  const [live, setLive] = useState<Database['public']['Tables']['live_positions']['Row'][]>([]);
  const [audit, setAudit] = useState<Database['public']['Tables']['admin_audit_log']['Row'][]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const load = async () => {
      setLoading(true);
      const [s, t, l, a] = await Promise.all([
        supabase.from('stations').select('*'),
        supabase.from('trains').select('*'),
        supabase.from('live_positions').select('*').order('updated_at', { ascending: false }),
        supabase.from('admin_audit_log').select('*').order('created_at', { ascending: false }).limit(50),
      ]);
      setStations(s.data ?? []);
      setTrains(t.data ?? []);
      setLive(l.data ?? []);
      setAudit(a.data ?? []);
      setLoading(false);
    };
    load();
  }, [tab]);

  const track = async (action: string, table: string, recordId: string, oldVals: any, newVals: any) => {
    await supabase.rpc('track_admin_action', {
      p_action: action, p_table_name: table, p_record_id: recordId,
      p_old_values: oldVals, p_new_values: newVals,
    });
  };

  if (loading) return (
    <div className="screen-scroll" style={{ padding: '2px 18px 26px' }}>
      <AppBar lang={lang} t={t} back onBack={onBack} title={t('admin')} subtitle={t('dashboard')} />
      <SkeletonCards n={4} />
    </div>
  );

  return (
    <div className="screen-scroll" style={{ padding: '2px 18px 26px' }}>
      <AppBar lang={lang} t={t} back onBack={onBack} title={t('admin')} subtitle={t('dashboard')} />
      <div style={{ display: 'flex', gap: 8, marginBottom: 16 }}>
        {(['stations', 'trains', 'live', 'audit'] as const).map(tb => (
          <button key={tb} className={tab === tb ? 'btn-primary' : 'btn-ghost'}
            onClick={() => setTab(tb)}>
            {tb === 'stations' ? t('stations') : tb === 'trains' ? t('trains') : tb === 'live' ? t('liveTrains') : t('audit')}
          </button>
        ))}
      </div>

      {tab === 'stations' && (
        <div className="card fade-up" style={{ padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <h3 className="section-title">{t('stations')}</h3>
            <span className="chip chip-blue">{bnNum(stations.length, lang)}</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            {stations.map(s => (
              <div key={s.id} style={{ display: 'flex', justifyContent: 'space-between', gap: 12, padding: '8px 0', borderBottom: '1px solid var(--border)' }}>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={{ fontWeight: 700, color: 'var(--text)' }}>{s.name_en}</div>
                  <div style={{ fontSize: 12.5, color: 'var(--text2)' }}>{s.name_bn} · {s.code} · {s.district}</div>
                </div>
                <span style={{ fontSize: 12, color: 'var(--text3)', fontFamily: 'monospace' }}>{s.id.slice(0, 8)}</span>
              </div>
            ))}
          </div>
        </div>
      )}

      {tab === 'trains' && (
        <div className="card fade-up" style={{ padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <h3 className="section-title">{t('trains')}</h3>
            <span className="chip chip-blue">{bnNum(trains.length, lang)}</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            {trains.map(tr => (
              <div key={tr.id} style={{ display: 'flex', justifyContent: 'space-between', gap: 12, padding: '8px 0', borderBottom: '1px solid var(--border)' }}>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={{ fontWeight: 700, color: 'var(--text)' }}>{tr.name_en}</div>
                  <div style={{ fontSize: 12.5, color: 'var(--text2)' }}>{tr.train_no} · {tr.category} · {tr.status}</div>
                </div>
                <span style={{ fontSize: 12, color: 'var(--text3)', fontFamily: 'monospace' }}>{tr.id.slice(0, 8)}</span>
              </div>
            ))}
          </div>
        </div>
      )}

      {tab === 'live' && (
        <div className="card fade-up" style={{ padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <h3 className="section-title">{t('liveTrains')}</h3>
            <span className="chip chip-blue">{bnNum(live.length, lang)}</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            {live.map(lp => (
              <div key={lp.id} style={{ display: 'flex', justifyContent: 'space-between', gap: 12, padding: '8px 0', borderBottom: '1px solid var(--border)' }}>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={{ fontWeight: 700, color: 'var(--text)' }}>{lp.train_id.slice(0, 8)}</div>
                  <div style={{ fontSize: 12.5, color: 'var(--text2)' }}>
                    {lp.lat.toFixed(4)}°, {lp.lng.toFixed(4)}° · {lp.speed_kmh?.toFixed(1)} km/h · {lp.confidence}
                  </div>
                </div>
                <span style={{ fontSize: 12, color: 'var(--text3)' }}>{lp.source}</span>
              </div>
            ))}
          </div>
        </div>
      )}

      {tab === 'audit' && (
        <div className="card fade-up" style={{ padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <h3 className="section-title">{t('audit')}</h3>
            <span className="chip chip-blue">{bnNum(audit.length, lang)}</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            {audit.map(entry => (
              <div key={entry.id} style={{ display: 'flex', justifyContent: 'space-between', gap: 12, padding: '8px 0', borderBottom: '1px solid var(--border)' }}>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={{ fontWeight: 700, color: 'var(--text)' }}>{entry.action}</div>
                  <div style={{ fontSize: 12.5, color: 'var(--text2)' }}>{entry.table_name} · {entry.record_id?.slice(0, 8) ?? '—'}</div>
                </div>
                <span style={{ fontSize: 12, color: 'var(--text3)' }}>{new Date(entry.created_at).toLocaleString()}</span>
              </div>
            ))}
          </div>
        </div>
      )}
    </div>
  );
}

/* ================= Screen 11 — Sign In ================= */
export function SignInScreen({ lang, t, nav }: { lang: Lang; t: T; nav: Nav }) {
  const [mode, setMode] = useState<'signin' | 'signup'>('signin');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const handleGoogleSignIn = async () => {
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
  };

  const handleEmailAuth = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true); setError('');
    try {
      const fn = mode === 'signin' ? supabase.auth.signInWithPassword : supabase.auth.signUp;
      const { error: err } = await fn({ email, password });
      if (err) throw err;
      if (mode === 'signup') {
        setError('Account created. Please check your email to confirm.');
        setLoading(false);
      }
    } catch (e: any) {
      setError(e.message || 'Authentication failed');
      setLoading(false);
    }
  };

  return (
    <div className="screen-scroll" style={{ padding: '2px 18px 26px' }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 10, marginBottom: 24 }}>
        <Logo size={40} />
        <div style={{ fontSize: 20, fontWeight: 800, color: 'var(--text)' }}>RailBondhu</div>
      </div>

      <div className="card fade-up" style={{ padding: 24, display: 'flex', flexDirection: 'column', gap: 16 }}>
        <h2 style={{ margin: 0, fontSize: 22, fontWeight: 800, color: 'var(--text)' }}>
          {mode === 'signin' ? t('signin') : t('signup')}
        </h2>

        {/* Google Sign-In */}
        <button
          className="btn-ghost"
          style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 10, border: '1px solid var(--border)' }}
          onClick={handleGoogleSignIn}
          disabled={loading}
        >
          <span style={{ width: 20, height: 20, background: '#4285F4', borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <span style={{ color: '#fff', fontSize: 12, fontWeight: 700 }}>G</span>
          </span>
          <span style={{ fontSize: 14, fontWeight: 600, color: 'var(--text)' }}>Continue with Google</span>
        </button>

        <div style={{ display: 'flex', alignItems: 'center', gap: 8, fontSize: 11, color: 'var(--text3)' }}>
          <span style={{ flex: 1, borderTop: '1px solid var(--border)' }} />
          <span>or continue with email</span>
          <span style={{ flex: 1, borderTop: '1px solid var(--border)' }} />
        </div>

        <form onSubmit={handleEmailAuth} style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
            <label style={{ fontSize: 13, fontWeight: 600, color: 'var(--text2)' }}>Email</label>
            <input
              type="email"
              value={email}
              onChange={e => setEmail(e.target.value)}
              placeholder="you@example.com"
              style={{ padding: '10px 12px', border: '1px solid var(--border)', borderRadius: 10, background: 'var(--surface)', color: 'var(--text)', fontSize: 14 }}
              disabled={loading}
            />
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 6 }}>
            <label style={{ fontSize: 13, fontWeight: 600, color: 'var(--text2)' }}>Password</label>
            <input
              type="password"
              value={password}
              onChange={e => setPassword(e.target.value)}
              placeholder="••••••••"
              style={{ padding: '10px 12px', border: '1px solid var(--border)', borderRadius: 10, background: 'var(--surface)', color: 'var(--text)', fontSize: 14 }}
              disabled={loading}
            />
          </div>
          <button
            className="btn-primary"
            style={{ padding: '12px', fontSize: 15, fontWeight: 700 }}
            disabled={loading || !email || !password}
          >
            {loading ? t('loading') : mode === 'signin' ? t('signin') : t('signup')}
          </button>
        </form>

        {error && <div style={{ fontSize: 12.5, color: 'var(--red)', marginTop: 8 }}>{error}</div>}

        <div style={{ display: 'flex', justifyContent: 'center', gap: 8, fontSize: 13, color: 'var(--text2)', marginTop: 12 }}>
          {mode === 'signin'
            ? <span>Don't have an account? <button onClick={() => setMode('signup')} style={{ color: 'var(--teal)', fontWeight: 700, background: 'transparent', border: 'none', cursor: 'pointer' }}>{t('signup')}</button></span>
            : <span>Already have an account? <button onClick={() => setMode('signin')} style={{ color: 'var(--teal)', fontWeight: 700, background: 'transparent', border: 'none', cursor: 'pointer' }}>{t('signin')}</button></span>}
        </div>
      </div>

      <div style={{ display: 'flex', justifyContent: 'center', marginTop: 16 }}>
        <button className="btn-ghost" onClick={() => nav.go('home')}>
          <IconUser size={16} /> Continue as guest
        </button>
      </div>
    </div>
  );
}
