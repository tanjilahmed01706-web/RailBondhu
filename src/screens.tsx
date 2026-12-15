import React, { useEffect, useMemo, useRef, useState } from 'react';
import {
  Bell, Menu, Search, ArrowLeftRight, CalendarDays, Map as MapIcon, TrainFront, Building2, CalendarClock,
  ChevronRight, ChevronLeft, Bookmark, Home, Settings as SettingsIcon, Star, Clock, MapPin, Navigation,
  Globe, Moon, Sun, Monitor, BellRing, ShieldCheck, CircleHelp, Info, LogOut, Trash2, X, Pause, Play,
  LocateFixed, Plus, Minus, TrainTrack, BadgeCheck, WifiOff, ArrowRight, Check, Sparkles, Shield, SearchX, User,
} from 'lucide-react';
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
                  <BellRing size={68} />
                </div>
                <span style={{ position: 'absolute', top: 8, right: -6 }} className="chip chip-amber"><Clock size={11} /> ETA</span>
                <span style={{ position: 'absolute', bottom: 14, left: -22 }} className="chip chip-green"><Check size={11} /> {t('onTime')}</span>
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
          {page < 2 ? t('next') : t('getStarted')} <ArrowRight size={18} />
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
    <div className="appbar">
      {back ? (
        <button className="icon-btn" onClick={onBack} aria-label="Back"><ChevronLeft size={22} /></button>
      ) : (
        <Logo size={44} />
      )}
      <div style={{ flex: 1, minWidth: 0 }}>
        {title && <div style={{ fontWeight: 800, fontSize: 18, color: 'var(--text)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{title}</div>}
        {subtitle && <div style={{ fontSize: 12, color: 'var(--text2)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{subtitle}</div>}
      </div>
      {onBell && <button className="icon-btn" onClick={onBell} aria-label={t('notifications')}><Bell size={20} /><span className="dot" /></button>}
      {onMenu && <button className="icon-btn" onClick={onMenu} aria-label="Menu"><Menu size={20} /></button>}
    </div>
  );
}

export function BottomNav({ screen, lang, t, go, savedCount }: { screen: Screen; lang: Lang; t: T; go: (s: Screen) => void; savedCount: number }) {
  const items: { id: Screen; label: string; icon: React.ReactNode; badge?: number }[] = [
    { id: 'home', label: t('home'), icon: <Home size={22} /> },
    { id: 'map', label: t('map'), icon: <MapIcon size={22} /> },
    { id: 'saved', label: t('saved'), icon: <Bookmark size={22} />, badge: savedCount },
    { id: 'settings', label: t('settings'), icon: <SettingsIcon size={22} /> },
  ];
  const activeFor = (id: Screen) =>
    id === 'home' ? ['home', 'details', 'station', 'search'].includes(screen) :
    id === 'map' ? screen === 'map' : screen === id;
  return (
    <nav className="bottom-nav" aria-label="Primary">
      {items.map(it => (
        <button key={it.id} className={activeFor(it.id) ? 'active' : ''} onClick={() => go(it.id)} aria-current={activeFor(it.id) ? 'page' : undefined}>
          {it.icon}{it.label}
          {!!it.badge && <span className="nav-badge">{bnNum(it.badge, lang)}</span>}
        </button>
      ))}
    </nav>
  );
}

export function SearchCard({ state, setState, lang, t, onSearch, compact }: {
  state: AppState; setState: (p: Partial<AppState>) => void; lang: Lang; t: T; onSearch: () => void; compact?: boolean;
}) {
  const swap = () => setState({ fromId: state.toId, toId: state.fromId });
  return (
    <div className="card fade-up" style={{ padding: compact ? 14 : 18 }}>
      <div style={{ display: 'flex', gap: 10, alignItems: 'flex-end' }}>
        <StationSelect label={t('from')} value={state.fromId} lang={lang} excludeId={state.toId} onChange={id => setState({ fromId: id })} />
        <button className="swap-btn" onClick={swap} aria-label="Swap stations" style={{ marginBottom: 6 }}><ArrowLeftRight size={18} /></button>
        <StationSelect label={t('to')} value={state.toId} lang={lang} excludeId={state.fromId} onChange={id => setState({ toId: id })} />
      </div>
      <div style={{ marginTop: 12 }}>
        <span className="field-label">{t('date')}</span>
        <div style={{ position: 'relative' }}>
          <CalendarDays size={18} style={{ position: 'absolute', left: 12, top: '50%', transform: 'translateY(-50%)', color: 'var(--teal)', pointerEvents: 'none' }} />
          <input type="date" className="date-input" style={{ paddingLeft: 40 }} value={state.dateISO}
            min={toISODate(new Date())} onChange={e => e.target.value && setState({ dateISO: e.target.value })} aria-label={t('date')} />
        </div>
        <div style={{ fontSize: 12, color: 'var(--text2)', marginTop: 6 }}>{fmtDate(new Date(state.dateISO + 'T00:00:00'), lang)}</div>
      </div>
      <button className="btn-primary" style={{ marginTop: 14 }} onClick={onSearch}><Search size={19} /> {t('searchTrains')}</button>
    </div>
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
    { label: t('liveMap'), icon: <MapIcon size={21} />, bg: 'linear-gradient(135deg,#00bfa6,#00c853)', act: () => { const tr = TRAINS.find(x => x.live); if (tr) nav.openMap(tr); } },
    { label: t('trains'), icon: <TrainFront size={21} />, bg: 'linear-gradient(135deg,#2196f3,#1565c0)', act: () => nav.go('search') },
    { label: t('stations'), icon: <Building2 size={21} />, bg: 'linear-gradient(135deg,#7c4dff,#512da8)', act: () => nav.openStation(state.fromId) },
    { label: t('timetable'), icon: <CalendarClock size={21} />, bg: 'linear-gradient(135deg,#ff9800,#f4511e)', act: () => nav.go('search') },
  ];

  return (
    <div className="screen-scroll">
      <AppBar lang={lang} t={t} onBell={() => nav.toast(t('notificationsOn') + ' · ' + t('trackAlerts'))} onMenu={() => nav.go('settings')} />
      <div style={{ padding: '2px 18px 26px', display: 'flex', flexDirection: 'column', gap: 20 }}>
        {/* Hero */}
        <div className="fade-up" style={{ borderRadius: 24, overflow: 'hidden', background: 'linear-gradient(120deg,#062a4d,#0a3a66 55%,#065f56)', color: '#fff', padding: '18px 18px 6px', boxShadow: 'var(--shadow-lg)', position: 'relative' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', position: 'relative', zIndex: 1 }}>
            <div>
              <div style={{ fontSize: 21, fontWeight: 800 }}>{greeting}</div>
              <div style={{ fontSize: 13, color: '#bcd6ee', marginTop: 2 }}>{t('planJourney')}</div>
              <div style={{ marginTop: 10 }}><DemoTag t={t} /></div>
            </div>
            <span className="chip" style={{ background: 'rgba(255,255,255,.14)', color: '#fff' }}><span className="live-dot" /> {t('live')}</span>
          </div>
          <div style={{ margin: '2px -8px 0' }}><TrainArt height={104} /></div>
        </div>

        {/* Search box */}
        <div className="card fade-up" style={{ padding: 12, display: 'flex', alignItems: 'center', gap: 10 }}>
          <Search size={19} color="var(--teal)" />
          <input value={query} onChange={e => setQuery(e.target.value)} placeholder={t('searchPlaceholder')}
            aria-label={t('searchPlaceholder')} style={{ flex: 1, border: 'none', outline: 'none', background: 'transparent', fontSize: 15, color: 'var(--text)', minWidth: 0 }} />
          {query && <button onClick={() => setQuery('')} aria-label="Clear"><X size={17} color="var(--text3)" /></button>}
        </div>

        {/* Journey planner */}
        <SearchCard state={state} setState={setState} lang={lang} t={t} onSearch={() => nav.go('search')} />

        {/* Quick actions */}
        <div className="quick-grid fade-up">
          {quick.map(q => (
            <button key={q.label} className="quick-tile" onClick={q.act}>
              <span className="qic" style={{ background: q.bg }}>{q.icon}</span>{q.label}
            </button>
          ))}
        </div>

        {/* Popular routes */}
        <section>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 11 }}>
            <h3 className="section-title">{t('popularRoutes')}</h3>
            <button className="see-all" onClick={() => nav.go('search')}>{t('seeAll')} <ChevronRight size={15} /></button>
          </div>
          <div style={{ display: 'flex', gap: 9, overflowX: 'auto', paddingBottom: 4, margin: '0 -18px', paddingLeft: 18, paddingRight: 18 }}>
            {POPULAR_ROUTES.map(([f, to]) => (
              <button key={f + to} className="route-chip" onClick={() => { setState({ fromId: f, toId: to }); nav.go('search'); }}>
                <MapPin size={14} color="#00bfa6" /> {lang === 'bn' ? stationById(f).bn : stationById(f).en}
                <ArrowRight size={13} color="var(--text3)" /> {lang === 'bn' ? stationById(to).bn : stationById(to).en}
              </button>
            ))}
          </div>
        </section>

        {/* Live / popular trains */}
        <section>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 11 }}>
            <h3 className="section-title">{t('liveTrains')}</h3>
            <button className="see-all" onClick={() => nav.go('search')}>{t('seeAll')} <ChevronRight size={15} /></button>
          </div>
          {!online && <div style={{ marginBottom: 12 }}><ErrorState t={t} offline onRetry={load} /></div>}
          {loading ? <SkeletonCards n={3} /> : error ? <ErrorState t={t} onRetry={load} /> :
            filtered.length === 0 ? <NoResults t={t} /> : (
              <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
                {filtered.map(tr => (
                  <TrainCard key={tr.id} train={tr} lang={lang} t={t} saved={state.savedIds.includes(tr.id)}
                    onToggleSave={toggleSave} onOpen={nav.openTrain} />
                ))}
              </div>
            )}
          <div style={{ fontSize: 11, color: 'var(--text3)', marginTop: 12, lineHeight: 1.5 }}>{t('demoNote')}</div>
        </section>
      </div>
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
      <div style={{ padding: '4px 18px 26px', display: 'flex', flexDirection: 'column', gap: 16 }}>
        <SearchCard state={state} setState={setState} lang={lang} t={t} onSearch={() => run()} />
        <div className="card" style={{ padding: 12, display: 'flex', alignItems: 'center', gap: 10 }}>
          <Search size={18} color="var(--teal)" />
          <input value={query} onChange={e => setQuery(e.target.value)} placeholder={t('searchTrainsHint')} aria-label={t('searchTrainsHint')}
            style={{ flex: 1, border: 'none', outline: 'none', background: 'transparent', fontSize: 14, color: 'var(--text)', minWidth: 0 }} />
          {query && <button onClick={() => setQuery('')} aria-label="Clear"><X size={16} color="var(--text3)" /></button>}
        </div>
        <div>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 9 }}>
            <span className="field-label" style={{ margin: 0 }}>{t('filters')}</span>
            <button className="see-all" onClick={() => { setCat('All'); setQuery(''); }}>{t('reset')}</button>
          </div>
          <div className="fchips">
            {cats.map(c => <button key={c} className={cat === c ? 'active' : ''} onClick={() => setCat(c)}>{c === 'All' ? t('all') : c}</button>)}
          </div>
        </div>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
          <span style={{ fontSize: 13, fontWeight: 700, color: 'var(--text2)' }}>
            {loading ? t('loading') : `${bnNum(shown.length, lang)} ${lang === 'bn' ? 'টি ট্রেন' : 'trains'}`}
          </span>
          <DemoTag t={t} />
        </div>
        {loading ? <SkeletonCards n={3} /> : error ? <ErrorState t={t} onRetry={() => run()} /> :
          shown.length === 0 ? <EmptyState icon={<SearchX size={32} />} title={query ? t('noMatch') : t('noResults')} sub={t('noResultsSub')} /> : (
            <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
              {shown.map(tr => (
                <TrainCard key={tr.id} train={tr} lang={lang} t={t} saved={state.savedIds.includes(tr.id)} onToggleSave={toggleSave} onOpen={nav.openTrain} />
              ))}
            </div>
          )}
      </div>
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
      <div style={{ padding: '2px 18px 26px', display: 'flex', flexDirection: 'column', gap: 16 }}>
        {/* Header card */}
        <div className="fade-up" style={{ borderRadius: 22, overflow: 'hidden', background: 'linear-gradient(120deg,#062a4d,#0a3a66 60%,#065f56)', color: '#fff', padding: '16px 18px 4px', boxShadow: 'var(--shadow-lg)' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', gap: 10 }}>
            <div style={{ minWidth: 0 }}>
              <div style={{ fontSize: 19, fontWeight: 800, lineHeight: 1.25 }}>{name}</div>
              <div className="bn" style={{ fontSize: 13, color: '#8fd8ff', marginTop: 2 }}>{lang === 'bn' ? train.en : train.bn}</div>
            </div>
            <span className="chip" style={{ background: '#ffb300', color: '#3e2723', fontSize: 13, padding: '5px 12px' }}>#{bnNum(train.no, lang)}</span>
          </div>
          <div style={{ display: 'flex', gap: 8, marginTop: 12, flexWrap: 'wrap' }}>
            <StatusChip status={train.status} delayMin={train.delayMin} t={t} lang={lang} />
            <span className="chip" style={{ background: 'rgba(255,255,255,.15)', color: '#fff' }}>{train.category}</span>
            <DemoTag t={t} />
          </div>
          <div style={{ margin: '4px -10px 0' }}><TrainArt height={92} /></div>
        </div>

        {/* Meta grid */}
        <div className="card fade-up" style={{ padding: 16, display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '14px 16px' }}>
          {[
            [t('trainNo'), bnNum(train.no, lang)],
            [t('category'), train.category],
            [t('route'), `${lang === 'bn' ? from.bn : from.en} → ${lang === 'bn' ? to.bn : to.en}`],
            [t('direction'), dirLabel],
            [t('operatingDays'), train.days.map(d => bnNum(d, lang)).join(' · ')],
            [t('lastUpdated'), train.live ? `${bnNum(train.live.updatedMinAgo, lang)} ${t('minAgo')}` : '—'],
          ].map(([k, v]) => (
            <div key={k}>
              <div className="field-label" style={{ marginBottom: 3 }}>{k}</div>
              <div style={{ fontSize: 14, fontWeight: 700, color: 'var(--text)' }}>{v}</div>
            </div>
          ))}
        </div>

        {/* Track live / save */}
        {train.live ? (
          <button className="btn-primary" onClick={() => nav.openMap(train)}><MapIcon size={19} /> {t('trackLive')} · {bnNum(train.live.speedKmh, lang)} {t('kmph')}</button>
        ) : (
          <div className="card" style={{ padding: 15, display: 'flex', gap: 12, alignItems: 'flex-start' }}>
            <span style={{ color: 'var(--amber)', marginTop: 1 }}><Info size={20} /></span>
            <div>
              <div style={{ fontWeight: 700, fontSize: 14, color: 'var(--text)' }}>{t('trackingUnavailable')}</div>
              <div style={{ fontSize: 12.5, color: 'var(--text2)', marginTop: 3, lineHeight: 1.55 }}>{t('trackingUnavailableSub')}</div>
            </div>
          </div>
        )}
        <button className="btn-ghost" onClick={() => onToggleSave(train)} aria-pressed={saved}>
          <Bookmark size={18} color={saved ? 'var(--pink)' : 'var(--text2)'} fill={saved ? 'currentColor' : 'none'} />
          {saved ? t('removeSaved') : t('addSaved')}
        </button>

        {/* Tabs */}
        <div className="tabs" role="tablist">
          {(['schedule', 'route', 'about'] as const).map(tb => (
            <button key={tb} role="tab" aria-selected={tab === tb} className={tab === tb ? 'active' : ''} onClick={() => setTab(tb)}>
              {tb === 'schedule' ? t('schedule') : tb === 'route' ? t('route') : t('about')}
            </button>
          ))}
        </div>

        {tab === 'schedule' && (
          <div className="card fade-up" style={{ padding: '16px 16px 10px' }}>
            <div className="tl">
              {train.stops.map((s, i) => {
                const st = stationById(s.stationId);
                const stt = stateOf(i);
                return (
                  <div key={i} className="tl-row">
                    <span className={`tl-dot ${stt}`} />
                    <button style={{ flex: 1, textAlign: 'left', minWidth: 0 }} onClick={() => nav.openStation(s.stationId)} aria-label={lang === 'bn' ? st.bn : st.en}>
                      <div style={{ display: 'flex', justifyContent: 'space-between', gap: 8, alignItems: 'baseline' }}>
                        <span style={{ fontWeight: 700, fontSize: 15, color: 'var(--text)' }}>{lang === 'bn' ? st.bn : st.en}</span>
                        <span className={`chip ${stt === 'passed' ? 'chip-green' : stt === 'current' ? 'chip-blue' : 'chip-grey'}`}>
                          {stt === 'passed' ? t('passed') : stt === 'current' ? t('current') : t('upcoming')}
                        </span>
                      </div>
                      <div style={{ fontSize: 12.5, color: 'var(--text2)', marginTop: 3, display: 'flex', gap: 12, flexWrap: 'wrap' }}>
                        <span>{t('arrivals')} <b style={{ color: 'var(--text)' }}>{bnNum(s.arr, lang)}</b></span>
                        <span>{t('departures')} <b style={{ color: 'var(--text)' }}>{bnNum(s.dep, lang)}</b></span>
                        {s.platform && <span>{t('platform')} <b style={{ color: 'var(--text)' }}>{bnNum(s.platform, lang)}</b></span>}
                      </div>
                    </button>
                  </div>
                );
              })}
            </div>
            <div style={{ fontSize: 11, color: 'var(--text3)', padding: '8px 0 6px', lineHeight: 1.55 }}>
              {t('scheduled')} · {t('estimated')} · {t('actual')} — {t('demoNote')}
            </div>
          </div>
        )}

        {tab === 'route' && (
          <div className="fade-up" style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <div className="card" style={{ padding: 16 }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
                <span style={{ fontWeight: 800, fontSize: 16, color: 'var(--text)' }}>{lang === 'bn' ? from.bn : from.en}</span>
                <span style={{ flex: 1, height: 3, borderRadius: 99, background: 'linear-gradient(90deg,var(--green),var(--blue))' }} />
                <span style={{ fontWeight: 800, fontSize: 16, color: 'var(--text)' }}>{lang === 'bn' ? to.bn : to.en}</span>
              </div>
              <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: 12, color: 'var(--text2)', marginTop: 6 }}>
                <span>{bnNum(train.dep, lang)}</span><span>{bnNum(train.duration, lang)}</span><span>{bnNum(train.arr, lang)}</span>
              </div>
            </div>
            <div style={{ display: 'flex', flexWrap: 'wrap', gap: 7 }}>
              {train.stops.map((s, i) => {
                const st = stationById(s.stationId);
                return <button key={i} className="route-chip" onClick={() => nav.openStation(s.stationId)}><MapPin size={13} color="#00bfa6" />{lang === 'bn' ? st.bn : st.en}</button>;
              })}
            </div>
            <button className="btn-primary btn-navy" onClick={() => nav.openMap(train)} disabled={!train.live}>
              <MapIcon size={18} /> {train.live ? t('trackLive') : t('trackingUnavailable')}
            </button>
          </div>
        )}

        {tab === 'about' && (
          <div className="card fade-up" style={{ padding: 18, display: 'flex', flexDirection: 'column', gap: 13, fontSize: 14, color: 'var(--text2)', lineHeight: 1.65 }}>
            <p style={{ margin: 0 }}>
              <b style={{ color: 'var(--text)' }}>{name}</b> ({train.category}, #{bnNum(train.no, lang)}) runs from{' '}
              <b style={{ color: 'var(--text)' }}>{lang === 'bn' ? from.bn : from.en}</b> to{' '}
              <b style={{ color: 'var(--text)' }}>{lang === 'bn' ? to.bn : to.en}</b> in about {bnNum(train.duration, lang)}.
            </p>
            <p style={{ margin: 0 }}>{t('operatingDays')}: {train.days.map(d => bnNum(d, lang)).join(', ')}.</p>
            <p style={{ margin: 0 }}>{t('demoNote')}</p>
            <div><DemoTag t={t} /></div>
          </div>
        )}
      </div>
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
        <div className="fade-up" style={{ borderRadius: 22, overflow: 'hidden', background: 'linear-gradient(120deg,#062a4d,#0a3a66 60%,#065f56)', color: '#fff', padding: '18px 18px 14px', boxShadow: 'var(--shadow-lg)' }}>
          <div style={{ display: 'flex', gap: 12, alignItems: 'center' }}>
            <span style={{ width: 54, height: 54, borderRadius: 16, background: 'rgba(255,255,255,.14)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}><Building2 size={28} /></span>
            <div style={{ minWidth: 0 }}>
              <div style={{ fontSize: 20, fontWeight: 800, lineHeight: 1.2 }}>{lang === 'bn' ? st.bn : st.en}</div>
              <div className="bn" style={{ fontSize: 14, color: '#8fd8ff' }}>{lang === 'bn' ? st.en : st.bn}</div>
            </div>
            <span className="chip" style={{ marginLeft: 'auto', background: '#ffb300', color: '#3e2723' }}>{st.code}</span>
          </div>
          <div style={{ display: 'flex', gap: 14, marginTop: 13, fontSize: 12.5, color: '#bcd6ee', flexWrap: 'wrap' }}>
            <span style={{ display: 'inline-flex', gap: 5, alignItems: 'center' }}><MapPin size={14} /> {t('location')}: {st.district}, Bangladesh</span>
            <span style={{ display: 'inline-flex', gap: 5, alignItems: 'center' }}><Navigation size={14} /> {st.lat.toFixed(4)}°, {st.lng.toFixed(4)}°</span>
          </div>
          <div style={{ marginTop: 12 }}><DemoTag t={t} /></div>
        </div>

        <div className="tabs" role="tablist">
          {(['arrivals', 'departures', 'info'] as const).map(tb => (
            <button key={tb} role="tab" aria-selected={tab === tb} className={tab === tb ? 'active' : ''} onClick={() => setTab(tb)}>
              {tb === 'arrivals' ? t('arrivals') : tb === 'departures' ? t('departures') : t('info')}
            </button>
          ))}
        </div>

        {tab !== 'info' ? (
          <>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
              <h3 className="section-title">{t('upcomingTrains')}</h3>
              <span className="chip chip-blue">{bnNum(rows.length, lang)}</span>
            </div>
            {loading ? <SkeletonCards n={3} /> : error ? <ErrorState t={t} onRetry={load} /> :
              rows.length === 0 ? <EmptyState icon={<TrainFront size={32} />} title={t('noStationTrains')} sub={t('noResultsSub')} /> : (
                <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
                  {rows.map(({ tr, stop }) => (
                    <div key={tr.id} className="train-card fade-up" role="button" tabIndex={0} onClick={() => nav.openTrain(tr)}
                      onKeyDown={e => { if (e.key === 'Enter') nav.openTrain(tr); }}>
                      <div style={{ display: 'flex', gap: 12, alignItems: 'center' }}>
                        <div className="train-thumb"><TrainFront size={32} color="#00d2b8" /></div>
                        <div style={{ flex: 1, minWidth: 0 }}>
                          <div style={{ fontWeight: 700, fontSize: 15, color: 'var(--text)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                            {lang === 'bn' ? tr.bn : tr.en} <span style={{ color: 'var(--text3)', fontWeight: 600 }}>#{bnNum(tr.no, lang)}</span>
                          </div>
                          <div style={{ fontSize: 12.5, color: 'var(--text2)', marginTop: 2 }}>
                            {tab === 'arrivals' ? t('arrivals') : t('departures')}: <b style={{ color: 'var(--text)' }}>{bnNum(tab === 'arrivals' ? stop.arr : stop.dep, lang)}</b>
                            {stop.platform && <> · {t('platform')} {bnNum(stop.platform, lang)}</>}
                          </div>
                        </div>
                        <StatusChip status={tr.status} delayMin={tr.delayMin} t={t} lang={lang} />
                      </div>
                    </div>
                  ))}
                </div>
              )}
          </>
        ) : (
          <div className="card fade-up" style={{ padding: 18, display: 'flex', flexDirection: 'column', gap: 14 }}>
            {[
              [t('code'), st.code],
              [t('location'), `${st.district}, Bangladesh`],
              [t('stationInfo'), `${lang === 'bn' ? st.bn : st.en} (${st.code})`],
            ].map(([k, v]) => (
              <div key={k} style={{ display: 'flex', justifyContent: 'space-between', gap: 12 }}>
                <span style={{ color: 'var(--text2)', fontSize: 13.5 }}>{k}</span>
                <b style={{ color: 'var(--text)', fontSize: 13.5, textAlign: 'right' }}>{v}</b>
              </div>
            ))}
            <div style={{ borderTop: '1px solid var(--border)', paddingTop: 13 }}>
              <div className="field-label">{t('facilities')}</div>
              <div style={{ fontSize: 13, color: 'var(--text2)', lineHeight: 1.6 }}>{t('demoNote')}</div>
            </div>
          </div>
        )}

        <div style={{ display: 'flex', gap: 10 }}>
          <button className="btn-primary" style={{ flex: 1 }} onClick={() => {
            const tr = trains.find(x => x.live) ?? TRAINS.find(x => x.live);
            if (tr) nav.openMap(tr); else nav.toast(t('trackingUnavailable'));
          }}><MapIcon size={18} /> {t('viewOnMap')}</button>
          <button className="btn-ghost" style={{ flex: 1 }} onClick={() => nav.toast(`${t('routeToStation')}: ${lang === 'bn' ? st.bn : st.en}`)}>
            <Navigation size={17} color="var(--teal)" /> {t('routeToStation')}
          </button>
        </div>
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
        <div className="tabs" role="tablist">
          <button role="tab" aria-selected={tab === 'trains'} className={tab === 'trains' ? 'active' : ''} onClick={() => setTab('trains')}>{t('savedTrains')}</button>
          <button role="tab" aria-selected={tab === 'recent'} className={tab === 'recent' ? 'active' : ''} onClick={() => setTab('recent')}>{t('recentSearches')}</button>
        </div>

        {tab === 'trains' ? (
          savedTrains.length === 0 ? (
            <EmptyState icon={<Bookmark size={32} />} title={t('emptySaved')} sub={t('emptySavedSub')}
              action={<button className="btn-primary" style={{ width: 'auto', padding: '12px 26px' }} onClick={() => nav.go('search')}>{t('searchTrains')}</button>} />
          ) : (
            <>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
                {savedTrains.map(tr => {
                  const alertOn = !!state.alerts[tr.id];
                  return (
                    <div key={tr.id} style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                      <TrainCard train={tr} lang={lang} t={t} saved onToggleSave={toggleSave} onOpen={nav.openTrain} />
                      <div className="card" style={{ padding: '10px 14px', display: 'flex', alignItems: 'center', gap: 10 }}>
                        <BellRing size={17} color={alertOn ? 'var(--teal)' : 'var(--text3)'} />
                        <span style={{ flex: 1, fontSize: 13.5, fontWeight: 600, color: 'var(--text)' }}>{t('trackAlerts')}</span>
                        <span style={{ fontSize: 12, color: 'var(--text2)' }}>{alertOn ? t('notificationsOn') : t('notificationsOff')}</span>
                        <button className={`switch ${alertOn ? 'on' : ''}`} role="switch" aria-checked={alertOn} aria-label={t('trackAlerts')}
                          onClick={() => setAlert(tr.id, !alertOn)} />
                      </div>
                    </div>
                  );
                })}
              </div>
              <button className="btn-ghost" style={{ color: 'var(--red)', borderColor: 'var(--red)' }} onClick={() => setConfirm(true)}>
                <Trash2 size={17} /> {t('clearAll')}
              </button>
            </>
          )
        ) : state.recent.length === 0 ? (
          <EmptyState icon={<Clock size={32} />} title={t('noResults')} sub={t('noResultsSub')} />
        ) : (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
            {state.recent.map((r, i) => (
              <button key={i} className="card" style={{ padding: '14px 16px', display: 'flex', alignItems: 'center', gap: 12, textAlign: 'left' }}
                onClick={() => nav.go('search')}>
                <span style={{ width: 40, height: 40, borderRadius: 12, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--teal)', flexShrink: 0 }}><Clock size={19} /></span>
                <span style={{ flex: 1, minWidth: 0 }}>
                  <span style={{ display: 'block', fontWeight: 700, fontSize: 14.5, color: 'var(--text)' }}>
                    {lang === 'bn' ? stationById(r.fromId).bn : stationById(r.fromId).en} → {lang === 'bn' ? stationById(r.toId).bn : stationById(r.toId).en}
                  </span>
                  <span style={{ display: 'block', fontSize: 12, color: 'var(--text2)', marginTop: 2 }}>{fmtDate(new Date(r.dateISO + 'T00:00:00'), lang)}</span>
                </span>
                <ChevronRight size={18} color="var(--text3)" />
              </button>
            ))}
          </div>
        )}
      </div>

      {confirm && (
        <div className="modal-back" onClick={() => setConfirm(false)}>
          <div className="modal center fade-up" onClick={e => e.stopPropagation()} role="dialog" aria-modal="true" aria-label={t('confirmClear')}>
            <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', textAlign: 'center' }}>
              <span style={{ width: 58, height: 58, borderRadius: '50%', background: '#fde8e8', color: 'var(--red)', display: 'flex', alignItems: 'center', justifyContent: 'center', marginBottom: 13 }}><Trash2 size={26} /></span>
              <div style={{ fontSize: 17, fontWeight: 800, color: 'var(--text)' }}>{t('confirmClear')}</div>
              <p style={{ fontSize: 13.5, color: 'var(--text2)', lineHeight: 1.6, margin: '8px 0 20px' }}>{t('confirmClearSub')}</p>
              <div style={{ display: 'flex', gap: 10, width: '100%' }}>
                <button className="btn-ghost" style={{ flex: 1 }} onClick={() => setConfirm(false)}>{t('cancel')}</button>
                <button className="btn-primary" style={{ flex: 1, background: 'linear-gradient(90deg,#e53935,#c62828)', boxShadow: '0 10px 22px rgba(229,57,53,.3)' }}
                  onClick={() => { clearSaved(); setConfirm(false); }}>{t('clear')}</button>
              </div>
            </div>
          </div>
        </div>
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
    <button className="set-row" onClick={onClick}>
      <span className="sic" style={{ background: bg }}>{icon}</span>
      <span style={{ flex: 1, minWidth: 0 }}>
        <span style={{ display: 'block', fontWeight: 700, fontSize: 15, color: 'var(--text)' }}>{label}</span>
        {value && <span style={{ display: 'block', fontSize: 12.5, color: 'var(--text2)', marginTop: 1 }}>{value}</span>}
      </span>
      {chevron && <ChevronRight size={19} color="var(--text3)" />}
    </button>
  );

  return (
    <div className="screen-scroll">
      <AppBar lang={lang} t={t} title={t('settings')} />
      <div style={{ padding: '2px 18px 26px', display: 'flex', flexDirection: 'column', gap: 12 }}>
        {/* Profile */}
        <div className="card fade-up" style={{ padding: 16, display: 'flex', alignItems: 'center', gap: 13 }}>
          <span style={{ width: 54, height: 54, borderRadius: 50, background: 'linear-gradient(135deg,#00bfa6,#2196f3)', color: '#fff', display: 'flex', alignItems: 'center', justifyContent: 'center', fontWeight: 800, fontSize: 20, flexShrink: 0 }}>R</span>
          <div style={{ flex: 1, minWidth: 0 }}>
            <div style={{ fontWeight: 800, fontSize: 16, color: 'var(--text)' }}>{t('guestUser')}</div>
            <div style={{ fontSize: 12.5, color: 'var(--text2)' }}>{t('guestSub')}</div>
          </div>
          <span className="chip chip-green"><BadgeCheck size={12} /> {t('demoData')}</span>
        </div>

        {/* Appearance — segmented control per reference screen 11 */}
        <div className="card fade-up" style={{ padding: 16 }}>
          <div className="field-label" style={{ marginBottom: 10 }}>{t('appearance')}</div>
          <div className="seg" role="radiogroup" aria-label={t('theme')}>
            {([['light', t('light'), <Sun key="l" size={16} />], ['dark', t('dark'), <Moon key="d" size={16} />], ['system', t('system'), <Monitor key="s" size={16} />]] as const).map(([code, label, icon]) => (
              <button key={code} role="radio" aria-checked={state.themeMode === code} className={state.themeMode === code ? 'active' : ''}
                onClick={() => { setState({ themeMode: code }); nav.toast(label); }}>
                {icon} {label}
              </button>
            ))}
          </div>
        </div>

        <Row icon={<Globe size={20} />} bg="linear-gradient(135deg,#2196f3,#1565c0)" label={t('language')}
          value={lang === 'bn' ? `${t('bangla')} / English` : `বাংলা / ${t('english')}`} onClick={() => setSheet('language')} />

        <div className="set-row" style={{ cursor: 'default' }}>
          <span className="sic" style={{ background: 'linear-gradient(135deg,#ff9800,#f4511e)' }}><BellRing size={20} /></span>
          <span style={{ flex: 1 }}>
            <span style={{ display: 'block', fontWeight: 700, fontSize: 15, color: 'var(--text)' }}>{t('notifications')}</span>
            <span style={{ display: 'block', fontSize: 12.5, color: 'var(--text2)', marginTop: 1 }}>{state.notifications ? t('notificationsOn') : t('notificationsOff')}</span>
          </span>
          <button className={`switch ${state.notifications ? 'on' : ''}`} role="switch" aria-checked={state.notifications} aria-label={t('notifications')}
            onClick={() => { setState({ notifications: !state.notifications }); nav.toast(!state.notifications ? t('notificationsOn') : t('notificationsOff')); }} />
        </div>

        <Row icon={<MapPin size={20} />} bg="linear-gradient(135deg,#00bfa6,#00897b)" label={t('locationAccess')} value={locLabel} onClick={() => setSheet('location')} />
        <Row icon={<ShieldCheck size={20} />} bg="linear-gradient(135deg,#26a69a,#00695c)" label={t('privacy')} onClick={() => setSheet('privacy')} />
        <Row icon={<CircleHelp size={20} />} bg="linear-gradient(135deg,#5c6bc0,#283593)" label={t('help')} onClick={() => setSheet('help')} />
        <Row icon={<Info size={20} />} bg="linear-gradient(135deg,#78909c,#37474f)" label={t('aboutApp')} onClick={() => setSheet('about')} />
        <Row icon={<Sparkles size={20} />} bg="linear-gradient(135deg,#ec407a,#ad1457)" label={lang === 'bn' ? 'অনবোর্ডিং আবার দেখুন' : 'Replay onboarding'} onClick={onReplayOnboarding} />

        <button className="btn-ghost" style={{ color: 'var(--red)', borderColor: 'var(--red)', marginTop: 6 }} onClick={onLogout}>
          <LogOut size={18} /> {t('logout')}
        </button>
        <div style={{ textAlign: 'center', fontSize: 11, color: 'var(--text3)', marginTop: 4 }}>RailBondhu v1.0.0 · {t('demoNote')}</div>
      </div>

      {sheet && (
        <div className="modal-back" onClick={() => setSheet(null)}>
          <div className="modal fade-up" onClick={e => e.stopPropagation()} role="dialog" aria-modal="true">
            <div className="grab" />
            {sheet === 'language' && (
              <>
                <h3 style={{ margin: '0 0 14px', fontSize: 18, color: 'var(--text)' }}>{t('language')}</h3>
                {([['bn', 'বাংলা', 'Bangla'], ['en', 'English', 'ইংরেজি']] as const).map(([code, label, sub]) => (
                  <button key={code} className="set-row" style={{ marginBottom: 10, ...(lang === code ? { borderColor: 'var(--teal)', boxShadow: '0 0 0 2px rgba(0,191,166,.25)' } : {}) }}
                    onClick={() => { setState({ lang: code }); setSheet(null); }}>
                    <span className="sic" style={{ background: 'linear-gradient(135deg,#2196f3,#1565c0)' }}><Globe size={19} /></span>
                    <span style={{ flex: 1 }}><span style={{ display: 'block', fontWeight: 700, color: 'var(--text)' }}>{label}</span><span style={{ fontSize: 12, color: 'var(--text2)' }}>{sub}</span></span>
                    {lang === code && <Check size={19} color="var(--teal)" />}
                  </button>
                ))}
              </>
            )}
            {sheet === 'theme' && (
              <>
                <h3 style={{ margin: '0 0 14px', fontSize: 18, color: 'var(--text)' }}>{t('theme')}</h3>
                {([['system', t('system'), <Monitor key="m" size={19} />], ['light', t('light'), <Sun key="s" size={19} />], ['dark', t('dark'), <Moon key="d" size={19} />]] as const).map(([code, label, icon]) => (
                  <button key={code} className="set-row" style={{ marginBottom: 10, ...(state.themeMode === code ? { borderColor: 'var(--teal)', boxShadow: '0 0 0 2px rgba(0,191,166,.25)' } : {}) }}
                    onClick={() => { setState({ themeMode: code }); setSheet(null); }}>
                    <span className="sic" style={{ background: 'linear-gradient(135deg,#7c4dff,#512da8)' }}>{icon}</span>
                    <span style={{ flex: 1, fontWeight: 700, color: 'var(--text)' }}>{label}</span>
                    {state.themeMode === code && <Check size={19} color="var(--teal)" />}
                  </button>
                ))}
              </>
            )}
            {sheet === 'location' && (
              <>
                <h3 style={{ margin: '0 0 8px', fontSize: 18, color: 'var(--text)' }}>{t('locationAccess')}</h3>
                <p style={{ fontSize: 13.5, color: 'var(--text2)', lineHeight: 1.65, margin: '0 0 6px' }}>
                  {lang === 'bn'
                    ? 'আপনার অবস্থান শুধুমাত্র তখনই ব্যবহার করা হয় যখন আপনি অবস্থান-নির্ভর কোনো ফিচার চালু করেন (যেমন নিকটতম স্টেশন)। ট্রেন ট্র্যাকিং আপনার নিজের GPS ব্যবহার করে না।'
                    : 'Your location is only used when you invoke a location-dependent feature (such as nearest station). Train tracking never uses your own GPS as the train position.'}
                </p>
                <div style={{ display: 'flex', justifyContent: 'space-between', padding: '12px 0', fontSize: 14 }}>
                  <span style={{ color: 'var(--text2)' }}>{t('locationAccess')}</span><b style={{ color: 'var(--text)' }}>{locLabel}</b>
                </div>
                <button className="btn-primary" onClick={() => { requestLoc(); setSheet(null); }}><MapPin size={18} /> {t('alwaysAllow')}</button>
              </>
            )}
            {sheet === 'privacy' && (
              <>
                <h3 style={{ margin: '0 0 10px', fontSize: 18, color: 'var(--text)' }}>{t('privacy')}</h3>
                <p style={{ fontSize: 13.5, color: 'var(--text2)', lineHeight: 1.7, margin: 0 }}>
                  {lang === 'bn'
                    ? 'রেলবন্ধু আপনার পছন্দ (ভাষা, থিম, সংরক্ষিত যাত্রা) শুধুমাত্র এই ডিভাইসে সংরক্ষণ করে। কোনো অ্যাকাউন্ট তৈরি হয় না এবং কোনো ব্যক্তিগত তথ্য বিক্রি করা হয় না। অবস্থান অনুমতি শুধুমাত্র আপনার অনুরোধে চাওয়া হয়।'
                    : 'RailBondhu stores your preferences (language, theme, saved journeys) only on this device. No account is created and no personal data is sold. Location permission is requested only when you ask for a location-dependent feature.'}
                </p>
              </>
            )}
            {sheet === 'help' && (
              <>
                <h3 style={{ margin: '0 0 10px', fontSize: 18, color: 'var(--text)' }}>{t('help')}</h3>
                <p style={{ fontSize: 13.5, color: 'var(--text2)', lineHeight: 1.7, margin: '0 0 14px' }}>
                  {lang === 'bn'
                    ? 'সাহায্যের জন্য: প্রথমে ট্রেন খুঁজুন, তারপর ট্রেন কার্ডে ট্যাপ করে বিবরণ দেখুন। লাইভ ট্র্যাকিং শুধুমাত্র যাচাইকৃত অবস্থান ফিডযুক্ত ট্রেনের জন্য উপলব্ধ।'
                    : 'Help: search for a train, then tap its card for details. Live tracking is available only for trains with a verified position feed.'}
                </p>
                <button className="btn-primary" onClick={() => { setSheet(null); onReplayOnboarding(); }}><Sparkles size={18} /> {lang === 'bn' ? 'অনবোর্ডিং দেখুন' : 'View onboarding'}</button>
              </>
            )}
            {sheet === 'about' && (
              <div style={{ textAlign: 'center', paddingBottom: 6 }}>
                <Logo size={96} />
                <p style={{ fontSize: 13.5, color: 'var(--text2)', lineHeight: 1.65, margin: '12px 0' }}>
                  {t('tagline')}<br />{t('demoNote')}

                </p>
                <span className="chip chip-grey">v1.0.0</span>
                {/* CC BY-SA 4.0 attribution for train photography (Wikimedia Commons) */}
                <p style={{ fontSize: 10.5, color: 'var(--text3)', lineHeight: 1.6, margin: '14px 0 0' }}>
                  Train photos: Wasiul Bahar, Rafsanahmed, Tufan Mazhar Khan — Wikimedia Commons, CC BY-SA 4.0
                </p>
              </div>
            )}
            <button className="btn-ghost" style={{ width: '100%', marginTop: 16 }} onClick={() => setSheet(null)}>{t('cancel')}</button>
          </div>
        </div>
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
          <User size={16} /> Continue as guest
        </button>
      </div>
    </div>
  );
}
