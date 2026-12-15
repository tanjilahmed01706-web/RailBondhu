import React from 'react';
import { TrainFront, Bookmark, Clock, AlertTriangle, WifiOff, SearchX, ChevronRight, MapPin } from 'lucide-react';
import type { Train, TrainStatus, Lang, StrKey } from './data';
import { STATIONS, stationById, bnNum } from './data';

/* ---------- Brand logo (official RailBondhu mark: train + location pin + bilingual wordmark) ----------
   Single source of truth for the brand mark, used across the entire project.
   The asset carries both English and Bangla wordmarks baked in, so it renders
   identically in light/dark mode and for both languages — no adjacent text needed. */
export function Logo({ size = 44 }: { size?: number }) {
  return (
    <img
      src="/images/railbondhu-logo.png"
      alt="RailBondhu — রেলবন্ধু"
      width={size}
      height={size}
      style={{ width: size, height: size, objectFit: 'contain', display: 'block' }}
      draggable={false}
    />
  );
}

/* ---------- Train illustration (hero, per reference board) ---------- */
export function TrainArt({ height = 120 }: { height?: number }) {
  return (
    <svg viewBox="0 0 360 150" style={{ width: '100%', height }} preserveAspectRatio="xMidYMid meet" aria-hidden>
      <defs>
        <linearGradient id="tb" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stopColor="#1565c0" /><stop offset="1" stopColor="#0a3a66" /></linearGradient>
        <linearGradient id="ty" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stopColor="#ffd54f" /><stop offset="1" stopColor="#ffb300" /></linearGradient>
      </defs>
      <ellipse cx="180" cy="138" rx="165" ry="7" fill="rgba(0,0,0,.18)" />
      <rect x="8" y="128" width="344" height="5" rx="2" fill="#5b7186" />
      {Array.from({ length: 18 }).map((_, i) => <rect key={i} x={14 + i * 19} y="133" width="9" height="4" rx="1" fill="#8aa0b4" />)}
      <rect x="30" y="52" width="250" height="62" rx="14" fill="url(#tb)" />
      <rect x="30" y="52" width="250" height="16" rx="8" fill="#0d47a1" />
      {Array.from({ length: 7 }).map((_, i) => <rect key={i} x={44 + i * 33} y="74" width="24" height="17" rx="4" fill="#b3e5fc" />)}
      <rect x="30" y="96" width="250" height="7" fill="#00bfa6" />
      <path d="M280 52h34l22 26v36h-56z" fill="url(#tb)" />
      <path d="M288 60h22l14 18h-36z" fill="#b3e5fc" />
      <rect x="280" y="84" width="56" height="19" fill="url(#ty)" />
      <circle cx="322" cy="94" r="6" fill="#fff59d" stroke="#ffb300" strokeWidth="2" />
      <rect x="296" y="66" width="26" height="6" rx="3" fill="#ffd54f" />
      <circle cx="78" cy="118" r="11" fill="#263238" /><circle cx="78" cy="118" r="5" fill="#90a4ae" />
      <circle cx="150" cy="118" r="11" fill="#263238" /><circle cx="150" cy="118" r="5" fill="#90a4ae" />
      <circle cx="238" cy="118" r="11" fill="#263238" /><circle cx="238" cy="118" r="5" fill="#90a4ae" />
      <circle cx="312" cy="118" r="11" fill="#263238" /><circle cx="312" cy="118" r="5" fill="#90a4ae" />
      <path d="M336 103l16 4-16 4z" fill="#fff9c4" opacity=".85" />
      <text x="52" y="66" fill="#fff" fontSize="11" fontWeight="700" fontFamily="Poppins,sans-serif">RAILBONDHU</text>
    </svg>
  );
}

/* ---------- Mini train marker graphic (for map, drawn on route) ---------- */
export function TrainMarkerSVG() {
  return (
    <svg className="tm-rot" viewBox="0 0 120 80" aria-hidden>
      <defs>
        <linearGradient id="mb" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stopColor="#1e88e5" /><stop offset="1" stopColor="#0a3a66" /></linearGradient>
        <linearGradient id="my" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stopColor="#ffd54f" /><stop offset="1" stopColor="#ffb300" /></linearGradient>
      </defs>
      <ellipse cx="60" cy="70" rx="46" ry="6" fill="rgba(2,20,40,.35)" />
      <rect x="14" y="30" width="72" height="34" rx="9" fill="url(#mb)" />
      <rect x="14" y="30" width="72" height="9" rx="4" fill="#0d47a1" />
      {[22, 36, 50, 64].map(x => <rect key={x} x={x} y="43" width="10" height="9" rx="2" fill="#b3e5fc" />)}
      <rect x="14" y="55" width="72" height="4" fill="#00bfa6" />
      <path d="M86 30h10l10 12v22H86z" fill="url(#mb)" />
      <path d="M90 36h8l6 8H90z" fill="#b3e5fc" />
      <rect x="86" y="48" width="20" height="11" fill="url(#my)" />
      <circle cx="100" cy="54" r="3.5" fill="#fff59d" />
      <circle cx="30" cy="66" r="6" fill="#263238" /><circle cx="58" cy="66" r="6" fill="#263238" /><circle cx="94" cy="66" r="6" fill="#263238" />
      <path d="M106 52l10 2.5-10 2.5z" fill="#fff9c4" />
    </svg>
  );
}

/* ---------- Status chip ---------- */
export function StatusChip({ status, delayMin, t, lang }: { status: TrainStatus; delayMin?: number; t: (k: StrKey) => string; lang: Lang }) {
  if (status === 'ontime') return <span className="chip chip-green">● {t('onTime')}</span>;
  if (status === 'early') return <span className="chip chip-blue">● {t('early')}</span>;
  if (status === 'delayed') return <span className="chip chip-amber"><Clock size={11} /> {t('delayed')} {delayMin ? `+${bnNum(delayMin, lang)} ${lang === 'bn' ? 'মিনিট' : 'min'}` : ''}</span>;
  return <span className="chip chip-grey">● {t('statusUnknown')}</span>;
}

export function DemoTag({ t }: { t: (k: StrKey) => string }) {
  return <span className="demo-tag"><AlertTriangle size={11} /> {t('demoData')}</span>;
}

/* ---------- Train card (shared: Home / Search / Saved / Station) ---------- */
export function TrainCard({ train, lang, t, saved, onToggleSave, onOpen, showSave = true }: {
  train: Train; lang: Lang; t: (k: StrKey) => string; saved?: boolean; onToggleSave?: (tr: Train) => void; onOpen: (tr: Train) => void; showSave?: boolean;
}) {
  const from = stationById(train.fromId), to = stationById(train.toId);
  const name = lang === 'bn' ? train.bn : train.en;
  return (
    <div className="train-card fade-up" role="button" tabIndex={0} onClick={() => onOpen(train)}
      onKeyDown={e => { if (e.key === 'Enter') onOpen(train); }} aria-label={name}>
      <div style={{ display: 'flex', gap: 12 }}>
        <div className="train-thumb"><TrainFront size={34} color="#00d2b8" /></div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ display: 'flex', alignItems: 'flex-start', gap: 8 }}>
            <div style={{ flex: 1, minWidth: 0 }}>
              <div style={{ fontWeight: 700, fontSize: 15, color: 'var(--text)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{name}</div>
              <div style={{ fontSize: 12, color: 'var(--text2)', marginTop: 1 }}>
                {lang === 'bn' ? from.bn : from.en} → {lang === 'bn' ? to.bn : to.en}
                <span style={{ color: 'var(--text3)' }}> · #{bnNum(train.no, lang)}</span>
              </div>
            </div>
            {showSave && onToggleSave && (
              <button className={`saved-btn ${saved ? 'on' : ''}`} aria-label={t('addSaved')} aria-pressed={!!saved}
                onClick={e => { e.stopPropagation(); onToggleSave(train); }}>
                <Bookmark size={18} fill={saved ? 'currentColor' : 'none'} />
              </button>
            )}
          </div>
          <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginTop: 8, flexWrap: 'wrap' }}>
            <span style={{ fontSize: 13, fontWeight: 700, color: 'var(--text)' }}>{bnNum(train.dep, lang)}</span>
            <span style={{ fontSize: 11, color: 'var(--text3)' }}>→ {bnNum(train.arr, lang)} · {bnNum(train.duration, lang)}</span>
            <StatusChip status={train.status} delayMin={train.delayMin} t={t} lang={lang} />
          </div>
        </div>
      </div>
    </div>
  );
}

/* ---------- States ---------- */
export function EmptyState({ icon, title, sub, action }: { icon: React.ReactNode; title: string; sub?: string; action?: React.ReactNode }) {
  return (
    <div className="empty fade-up">
      <div className="eicon">{icon}</div>
      <div style={{ fontSize: 16, fontWeight: 700, color: 'var(--text)' }}>{title}</div>
      {sub && <div style={{ fontSize: 13, marginTop: 5, lineHeight: 1.55 }}>{sub}</div>}
      {action && <div style={{ marginTop: 16 }}>{action}</div>}
    </div>
  );
}
export function ErrorState({ t, onRetry, offline }: { t: (k: StrKey) => string; onRetry: () => void; offline?: boolean }) {
  return (
    <EmptyState icon={offline ? <WifiOff size={32} /> : <AlertTriangle size={32} />}
      title={offline ? t('offline') : t('serviceUnavailable')} sub={offline ? t('offlineSub') : t('noResultsSub')}
      action={<button className="btn-primary" style={{ width: 'auto', padding: '12px 26px' }} onClick={onRetry}>{t('retry')}</button>} />
  );
}
export function SkeletonCards({ n = 3 }: { n?: number }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }} aria-label="Loading">
      {Array.from({ length: n }).map((_, i) => (
        <div key={i} className="card" style={{ padding: 15, display: 'flex', gap: 12 }}>
          <div className="skel" style={{ width: 64, height: 52 }} />
          <div style={{ flex: 1, display: 'flex', flexDirection: 'column', gap: 9 }}>
            <div className="skel" style={{ height: 15, width: '62%' }} />
            <div className="skel" style={{ height: 12, width: '45%' }} />
            <div className="skel" style={{ height: 12, width: '78%' }} />
          </div>
        </div>
      ))}
    </div>
  );
}
export function NoResults({ t }: { t: (k: StrKey) => string }) {
  return <EmptyState icon={<SearchX size={32} />} title={t('noResults')} sub={t('noResultsSub')} />;
}

/* ---------- Station selector ---------- */
export function StationSelect({ label, value, onChange, lang, excludeId }: {
  label: string; value: string; onChange: (id: string) => void; lang: Lang; excludeId?: string;
}) {
  return (
    <label style={{ flex: 1, minWidth: 0, display: 'block' }}>
      <span className="field-label">{label}</span>
      <span className="select-wrap">
        <MapPin size={17} color="#00bfa6" />
        <select value={value} onChange={e => onChange(e.target.value)} aria-label={label}>
          {STATIONS.filter(s => s.id !== excludeId).map(s => (
            <option key={s.id} value={s.id}>{lang === 'bn' ? s.bn : s.en}</option>
          ))}
        </select>
        <ChevronRight size={16} style={{ transform: 'rotate(90deg)' }} />
      </span>
    </label>
  );
}
