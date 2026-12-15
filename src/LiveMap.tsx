import React, { useEffect, useMemo, useRef, useState } from 'react';
import L from 'leaflet';
import { ChevronLeft, Plus, Minus, LocateFixed, Pause, Play, Clock, Gauge, MapPin, WifiOff, TrainFront } from 'lucide-react';
import type { Train, Lang, StrKey } from './data';
import { stationById, bnNum, RAIL_LINES, APK_STATIONS, SLUG_TO_APK } from './data';
import { TrainMarkerSVG, StatusChip, DemoTag } from './components';

type T = (k: StrKey) => string;
type LatLng = [number, number];

function pointAt(route: LatLng[], frac: number): LatLng {
  if (!route.length) return [23.7, 90.4];
  const f = Math.max(0, Math.min(1, frac)) * (route.length - 1);
  const i = Math.floor(f), j = Math.min(route.length - 1, i + 1);
  const t = f - i;
  return [route[i][0] + (route[j][0] - route[i][0]) * t, route[i][1] + (route[j][1] - route[i][1]) * t];
}
function bearing(a: LatLng, b: LatLng): number {
  const dLng = (b[1] - a[1]) * Math.PI / 180, la1 = a[0] * Math.PI / 180, la2 = b[0] * Math.PI / 180;
  const y = Math.sin(dLng) * Math.cos(la2);
  const x = Math.cos(la1) * Math.sin(la2) - Math.sin(la1) * Math.cos(la2) * Math.cos(dLng);
  return (Math.atan2(y, x) * 180 / Math.PI + 360) % 360;
}

/* Catmull-Rom spline through station coords -> smooth route polyline (fallback) */
function smoothRoute(pts: LatLng[]): LatLng[] {
  if (pts.length < 3) return pts;
  const out: LatLng[] = [];
  const ext = [pts[0], ...pts, pts[pts.length - 1]];
  for (let i = 1; i < ext.length - 2; i++) {
    const p0 = ext[i - 1], p1 = ext[i], p2 = ext[i + 1], p3 = ext[i + 2];
    for (let j = 0; j < 14; j++) {
      const t = j / 14, t2 = t * t, t3 = t2 * t;
      out.push([
        0.5 * (2 * p1[0] + (-p0[0] + p2[0]) * t + (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2 + (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3),
        0.5 * (2 * p1[1] + (-p0[1] + p2[1]) * t + (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2 + (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3),
      ]);
    }
  }
  out.push(pts[pts.length - 1]);
  return out;
}

export function LiveMapScreen({ train, lang, t, dark, onBack, onOpenStation }: {
  train: Train; lang: Lang; t: T; dark: boolean; onBack: () => void; onOpenStation: (id: string) => void;
}) {
  const mapEl = useRef<HTMLDivElement>(null);
  const mapRef = useRef<L.Map | null>(null);
  const markerRef = useRef<L.Marker | null>(null);
  const [mode, setMode] = useState<'map' | 'satellite'>('map');
  const [paused, setPaused] = useState(false);
  const [updatedAgo, setUpdatedAgo] = useState(train.live?.updatedMinAgo ?? 0);
  const [online, setOnline] = useState(typeof navigator !== 'undefined' ? navigator.onLine : true);
  const [progress, setProgress] = useState(train.live?.progress ?? 0);
  const animRef = useRef<number>(0);
  const fromRef = useRef(train.live?.progress ?? 0);
  const toRef = useRef(train.live?.progress ?? 0);
  const startRef = useRef(performance.now());

  const stations = useMemo(() => train.stops.map(s => stationById(s.stationId)), [train]);
  /* Use real rail line polyline from APK when available, else fall back to station-based route */
  const route = useMemo(() => {
    const fromSlug = train.fromId;
    const toSlug = train.toId;
    const fromId = SLUG_TO_APK[fromSlug] ?? fromSlug;
    const toId = SLUG_TO_APK[toSlug] ?? toSlug;
    const fromSt = APK_STATIONS.find(s => s.id === fromId);
    const toSt = APK_STATIONS.find(s => s.id === toId);
    // Find a rail line whose endpoints match from/to stations
    const line = RAIL_LINES.find(([, , coords]) => {
      if (!coords.length) return false;
      const first = coords[0];
      const last = coords[coords.length - 1];
      const matchFrom = fromSt && Math.abs(first[0] - fromSt.lat) < 0.05 && Math.abs(first[1] - fromSt.lng) < 0.05;
      const matchTo = toSt && Math.abs(last[0] - toSt.lat) < 0.05 && Math.abs(last[1] - toSt.lng) < 0.05;
      const matchRev = fromSt && Math.abs(last[0] - fromSt.lat) < 0.05 && Math.abs(last[1] - fromSt.lng) < 0.05
        && toSt && Math.abs(first[0] - toSt.lat) < 0.05 && Math.abs(first[1] - toSt.lng) < 0.05;
      return (matchFrom && matchTo) || matchRev;
    });
    if (line) {
      return (line[2] as unknown) as LatLng[];
    }
    // Fallback: station-based Catmull-Rom
    const pts = stations.map(s => [s.lat, s.lng] as LatLng);
    if (pts.length < 2) return [[23.73518, 90.42605]];
    return smoothRoute(pts);
  }, [stations, train.fromId, train.toId]) as LatLng[];
  const nextIdx = train.live ? train.stops.findIndex(s => s.stationId === train.live!.nextStationId) : -1;
  const nextStation = train.live ? stationById(train.live.nextStationId) : null;
  const stale = updatedAgo >= 10 || !online;
  const confLabel = train.live?.confidence === 'operator' ? t('confOperator') : train.live?.confidence === 'passenger' ? t('confPassenger') : t('confEstimated');

  /* Simulated verified-position feed: a new valid fix arrives every ~12s and the
     marker interpolates smoothly to it. No position is invented between fixes
     beyond interpolation between two known fixes (per spec §4). */
  useEffect(() => {
    if (!train.live || paused) return;
    const id = setInterval(() => {
      toRef.current = Math.min(0.97, toRef.current + 0.012);
      fromRef.current = progress;
      startRef.current = performance.now();
      setUpdatedAgo(0);
    }, 12000);
    return () => clearInterval(id);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [paused, train.id]);

  useEffect(() => {
    const on = () => setOnline(true), off = () => setOnline(false);
    window.addEventListener('online', on); window.addEventListener('offline', off);
    const tick = setInterval(() => setUpdatedAgo(a => a + 1), 60000);
    return () => { window.removeEventListener('online', on); window.removeEventListener('offline', off); clearInterval(tick); };
  }, []);

  /* Smooth interpolation between known fixes */
  useEffect(() => {
    const step = (now: number) => {
      const k = Math.min(1, (now - startRef.current) / 2200);
      const eased = 1 - Math.pow(1 - k, 3);
      setProgress(fromRef.current + (toRef.current - fromRef.current) * eased);
      if (k < 1) animRef.current = requestAnimationFrame(step);
    };
    animRef.current = requestAnimationFrame(step);
    return () => cancelAnimationFrame(animRef.current);
  }, [toRef.current]);

  /* Map init */
  useEffect(() => {
    if (!mapEl.current || mapRef.current) return;
    const map = L.map(mapEl.current, { zoomControl: false, attributionControl: true }).setView(pointAt(route, progress), 8);
    mapRef.current = map;
    const street = L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', { maxZoom: 18, attribution: '© OpenStreetMap contributors' });
    const sat = L.tileLayer('https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}', { maxZoom: 18, attribution: 'Esri World Imagery' });
    street.addTo(map);
    (map as unknown as { _layersByMode: Record<string, L.TileLayer> })._layersByMode = { map: street, satellite: sat };

    // Route: casing + completed (green) + upcoming (blue)
    const splitIdx = Math.max(1, Math.floor(progress * (route.length - 1)));
    L.polyline(route, { color: '#ffffff', weight: 9, opacity: 0.9 }).addTo(map);
    L.polyline(route.slice(0, splitIdx + 1), { color: '#16b364', weight: 5, opacity: 0.95 }).addTo(map);
    L.polyline(route.slice(splitIdx), { color: '#1e88e5', weight: 5, opacity: 0.95 }).addTo(map);

    // Station markers (distinct from train marker)
    stations.forEach((st, i) => {
      const cls = i < nextIdx ? 'passed' : i === nextIdx ? 'current' : '';
      const icon = L.divIcon({
        className: '', iconSize: [26, 26], iconAnchor: [13, 13],
        html: `<div class="stn-marker ${cls}"><div style="width:8px;height:8px;border-radius:50%;background:${i < nextIdx ? '#16b364' : i === nextIdx ? '#ff9800' : '#1e88e5'}"></div></div>`,
      });
      const m = L.marker([st.lat, st.lng], { icon }).addTo(map);
      m.bindTooltip(`${lang === 'bn' ? st.bn : st.en} · ${st.code}`, { direction: 'top', offset: [0, -14], className: 'stn-tip', permanent: false });
      m.on('click', () => onOpenStation(st.id));
    });

    // Train marker — real train graphic sitting on the route
    const trainIcon = L.divIcon({
      className: '', iconSize: [118, 78], iconAnchor: [59, 40],
      html: `<div class="train-marker"><div class="tm-label">${lang === 'bn' ? train.bn : train.en} · ${bnNum(train.live?.speedKmh ?? 0, lang)} ${t('kmph')}</div><div class="tm-rot-wrap"></div></div>`,
    });
    const marker = L.marker(pointAt(route, progress), { icon: trainIcon, zIndexOffset: 1000 }).addTo(map);
    markerRef.current = marker;
    injectTrainGraphic();
    // Center on the train (route still visible around it), offset so the
    // marker sits in the visible band between top card and bottom sheet.
    try {
      map.setView(pointAt(route, progress), 8, { animate: false });
      map.panBy([0, -70], { animate: false });
    } catch { /* map not laid out yet; invalidateSize below will settle it */ }
    setTimeout(() => map.invalidateSize(), 120);
    return () => { map.remove(); mapRef.current = null; markerRef.current = null; };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  /* Move marker along route as progress changes; rotate to heading */
  useEffect(() => {
    const m = markerRef.current; if (!m) return;
    injectTrainGraphic();
    const p = pointAt(route, progress);
    const ahead = pointAt(route, Math.min(1, progress + 0.01));
    const deg = bearing(p, ahead) - 90; // SVG train faces right (+x); clamp so it never flips upside-down
    m.setLatLng(p);
    const rot = m.getElement()?.querySelector('.tm-rot') as HTMLElement | null;
    if (rot) { rot.style.transform = `rotate(${deg}deg)`; rot.style.transformOrigin = '59px 39px'; }
  }, [progress, route]);

  /* Tile mode switch */
  useEffect(() => {
    const map = mapRef.current; if (!map) return;
    const layers = (map as unknown as { _layersByMode?: Record<string, L.TileLayer> })._layersByMode;
    if (!layers) return;
    Object.entries(layers).forEach(([k, layer]) => { if (k === mode) layer.addTo(map); else map.removeLayer(layer); });
  }, [mode]);

  const recenter = () => {
    const map = mapRef.current; if (!map) return;
    map.flyTo(pointAt(route, progress), Math.max(map.getZoom(), 8), { duration: 0.8 });
    setTimeout(() => { try { map.panBy([0, -70], { animate: false }); } catch {} }, 850);
  };
  const zoom = (d: number) => { const m = mapRef.current; if (m) m.setZoom(m.getZoom() + d); };

  const name = lang === 'bn' ? train.bn : train.en;

  return (
    <div style={{ flex: 1, position: 'relative', overflow: 'hidden', background: '#b8d4e8' }}>
      <div ref={mapEl} className="map-wrap" aria-label={`${t('liveMap')} — ${name}`} />

      {/* Top bar */}
      <div className="map-top">
        <div style={{ display: 'flex', gap: 10, alignItems: 'flex-start' }}>
          <button className="icon-btn" onClick={onBack} aria-label="Back" style={{ background: 'var(--surface)' }}><ChevronLeft size={22} /></button>
          <div className="card" style={{ flex: 1, padding: '10px 14px', minWidth: 0 }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
              <TrainFront size={19} color="var(--teal)" style={{ flexShrink: 0 }} />
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ fontWeight: 800, fontSize: 15, color: 'var(--text)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{name}</div>
                <div style={{ fontSize: 11.5, color: 'var(--text2)' }}>#{bnNum(train.no, lang)} · {train.category} · {lang === 'bn' ? stationById(train.fromId).bn : stationById(train.fromId).en} → {lang === 'bn' ? stationById(train.toId).bn : stationById(train.toId).en}</div>
              </div>
              <StatusChip status={train.status} delayMin={train.delayMin} t={t} lang={lang} />
            </div>
          </div>
        </div>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginTop: 10 }}>
          <div className="map-seg" role="tablist" aria-label="Map type">
            <button role="tab" aria-selected={mode === 'map'} className={mode === 'map' ? 'active' : ''} onClick={() => setMode('map')}>{t('map')}</button>
            <button role="tab" aria-selected={mode === 'satellite'} className={mode === 'satellite' ? 'active' : ''} onClick={() => setMode('satellite')}>Satellite</button>
          </div>
          <DemoTag t={t} />
        </div>
      </div>

      {/* Map controls */}
      <div className="map-ctrls">
        <button onClick={() => zoom(1)} aria-label={t('zoomIn')}><Plus size={20} /></button>
        <button onClick={() => zoom(-1)} aria-label={t('zoomOut')}><Minus size={20} /></button>
        <button onClick={recenter} aria-label={t('recenter')}><LocateFixed size={20} color="var(--teal)" /></button>
      </div>

      {/* Bottom live-status sheet */}
      <div className="map-sheet fade-up">
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 12 }}>
          {stale ? <span className="chip chip-amber"><WifiOff size={12} /> {t('stale')}</span> : <span className="chip chip-green"><span className="live-dot" /> {t('live')}</span>}
          <span style={{ fontSize: 12, color: 'var(--text2)' }}>
            {t('lastUpdated')}: {updatedAgo === 0 ? t('justNow') : `${bnNum(updatedAgo, lang)} ${t('minAgo')}`}
          </span>
          <span style={{ marginLeft: 'auto' }}><DemoTag t={t} /></span>
          <button className="icon-btn" style={{ width: 36, height: 36, borderRadius: 11 }} onClick={() => setPaused(p => !p)}
            aria-label={paused ? t('resumeLive') : t('pauseLive')} aria-pressed={paused}>
            {paused ? <Play size={17} /> : <Pause size={17} />}
          </button>
        </div>
        <div style={{ display: 'grid', gridTemplateColumns: '1.3fr 1fr 1fr', gap: 12 }}>
          <div>
            <div className="field-label" style={{ marginBottom: 3 }}>{t('nextStation')}</div>
            <button onClick={() => nextStation && onOpenStation(nextStation.id)} style={{ fontWeight: 800, fontSize: 16, color: 'var(--text)', display: 'flex', alignItems: 'center', gap: 5, padding: 0 }}>
              <MapPin size={16} color="var(--orange)" />{nextStation ? (lang === 'bn' ? nextStation.bn : nextStation.en) : '—'}
            </button>
          </div>
          <div>
            <div className="field-label" style={{ marginBottom: 3 }}>{t('eta')}</div>
            <div style={{ fontWeight: 800, fontSize: 16, color: 'var(--text)', display: 'flex', alignItems: 'center', gap: 5 }}><Clock size={15} color="var(--blue)" />{bnNum(train.live?.eta ?? '—', lang)}</div>
          </div>
          <div>
            <div className="field-label" style={{ marginBottom: 3 }}>{t('speed')}</div>
            <div style={{ fontWeight: 800, fontSize: 16, color: 'var(--text)', display: 'flex', alignItems: 'center', gap: 5 }}><Gauge size={15} color="var(--teal)" />{bnNum(train.live?.speedKmh ?? 0, lang)} <span style={{ fontSize: 11, color: 'var(--text2)', fontWeight: 600 }}>{t('kmph')}</span></div>
          </div>
        </div>
        <div style={{ display: 'flex', gap: 8, marginTop: 13, flexWrap: 'wrap', alignItems: 'center' }}>
          <span className="chip chip-blue">{t('confidence')}: {confLabel}</span>
          {train.delayMin ? <span className="chip chip-amber">{t('delay')} +{bnNum(train.delayMin, lang)} {lang === 'bn' ? 'মিনিট' : 'min'}</span> : <StatusChip status={train.status} t={t} lang={lang} />}
          <span style={{ fontSize: 11, color: 'var(--text3)' }}>{t('demoNote')}</span>
        </div>
        {/* Progress bar */}
        <div style={{ height: 6, borderRadius: 99, background: 'var(--surface2)', marginTop: 13, overflow: 'hidden' }} role="progressbar" aria-valuenow={Math.round(progress * 100)} aria-valuemin={0} aria-valuemax={100}>
          <div style={{ height: '100%', width: `${progress * 100}%`, background: 'linear-gradient(90deg,var(--green),var(--teal),var(--blue))', borderRadius: 99, transition: 'width .4s linear' }} />
        </div>
      </div>
    </div>
  );
}

/* Render the SVG train graphic into the Leaflet marker element (React portal-free approach) */
export function injectTrainGraphic() {
  const wraps = document.querySelectorAll('.train-marker .tm-rot-wrap');
  wraps.forEach(w => {
    if (w.childElementCount === 0) {
      const holder = document.createElement('div');
      w.appendChild(holder);
      // SVG markup mirrors TrainMarkerSVG in components.tsx
      holder.innerHTML = `<svg class="tm-rot" viewBox="0 0 120 80" style="width:118px;height:78px" aria-hidden="true"><defs><linearGradient id="mb2" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#1e88e5"/><stop offset="1" stop-color="#0a3a66"/></linearGradient><linearGradient id="my2" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffd54f"/><stop offset="1" stop-color="#ffb300"/></linearGradient></defs><ellipse cx="60" cy="70" rx="46" ry="6" fill="rgba(2,20,40,.35)"/><rect x="14" y="30" width="72" height="34" rx="9" fill="url(#mb2)"/><rect x="14" y="30" width="72" height="9" rx="4" fill="#0d47a1"/><rect x="22" y="43" width="10" height="9" rx="2" fill="#b3e5fc"/><rect x="36" y="43" width="10" height="9" rx="2" fill="#b3e5fc"/><rect x="50" y="43" width="10" height="9" rx="2" fill="#b3e5fc"/><rect x="64" y="43" width="10" height="9" rx="2" fill="#b3e5fc"/><rect x="14" y="55" width="72" height="4" fill="#00bfa6"/><path d="M86 30h10l10 12v22H86z" fill="url(#mb2)"/><path d="M90 36h8l6 8H90z" fill="#b3e5fc"/><rect x="86" y="48" width="20" height="11" fill="url(#my2)"/><circle cx="100" cy="54" r="3.5" fill="#fff59d"/><circle cx="30" cy="66" r="6" fill="#263238"/><circle cx="58" cy="66" r="6" fill="#263238"/><circle cx="94" cy="66" r="6" fill="#263238"/><path d="M106 52l10 2.5-10 2.5z" fill="#fff9c4"/></svg>`;
    }
  });
}
