/* ---------- RailBondhu icon set (stroke style per reference app) ---------- */
import React from 'react';

type IconProps = { size?: number; color?: string; strokeWidth?: number; className?: string };

function Svg({ size = 24, color = 'currentColor', strokeWidth = 1.8, className, children }: IconProps & { children: React.ReactNode }) {
  return (
    <svg xmlns="http://www.w3.org/2000/svg" width={size} height={size} viewBox="0 0 24 24"
      fill="none" stroke={color} strokeWidth={strokeWidth} strokeLinecap="round" strokeLinejoin="round"
      className={className} aria-hidden focusable="false">
      {children}
    </svg>
  );
}

/* Live board — departure board with rows */
export function IconLiveBoard(p: IconProps) {
  return <Svg {...p}>
    <rect x="2.5" y="3.5" width="19" height="13" rx="2.5" />
    <circle cx="6.5" cy="8" r="1.1" fill="currentColor" stroke="none" />
    <path d="M9.5 8h4.5M17 8h1.5M5.5 12h8.5M17 12h1.5M12 16.5v4M8.5 20.5h7" />
  </Svg>;
}

/* Train front */
export function IconTrain(p: IconProps) {
  return <Svg {...p}>
    <rect x="5" y="3" width="14" height="16" rx="3" />
    <path d="M5 13h14" />
    <circle cx="9" cy="16" r="1" fill="currentColor" stroke="none" />
    <circle cx="15" cy="16" r="1" fill="currentColor" stroke="none" />
    <path d="M8 19l-2 2M16 19l2 2" />
  </Svg>;
}

/* Passengers / crowd */
export function IconPassengers(p: IconProps) {
  return <Svg {...p}>
    <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
    <circle cx="9" cy="7" r="4" />
    <path d="M22 21v-2a4 4 0 0 0-3-3.87" />
    <path d="M16 3.13a4 4 0 0 1 0 7.75" />
  </Svg>;
}

/* Settings gear */
export function IconSettings(p: IconProps) {
  return <Svg {...p}>
    <path d="M10.09 5.16 L10.24 2.77 L13.76 2.77 L13.91 5.16 L16.97 6.93 L19.12 5.86 L20.88 8.91 L18.88 10.23 L18.88 13.77 L20.88 15.09 L19.12 18.14 L16.97 17.07 L13.91 18.84 L13.76 21.23 L10.24 21.23 L10.09 18.84 L7.03 17.07 L4.88 18.14 L3.12 15.09 L5.12 13.77 L5.12 10.23 L3.12 8.91 L4.88 5.86 L7.03 6.93Z" />
    <circle cx="12" cy="12" r="3" />
  </Svg>;
}

/* Shield with check */
export function IconShield(p: IconProps) {
  return <Svg {...p}>
    <path d="M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6l8-3z" />
    <path d="m9 12 2 2 4-4" />
  </Svg>;
}

/* Lock */
export function IconLock(p: IconProps) {
  return <Svg {...p}>
    <rect x="4" y="10" width="16" height="11" rx="2.5" />
    <path d="M8 10V7.5a4 4 0 0 1 8 0V10" />
  </Svg>;
}

/* Route / path */
export function IconRoute(p: IconProps) {
  return <Svg {...p}>
    <circle cx="6" cy="19" r="2.5" />
    <circle cx="18" cy="5" r="2.5" />
    <path d="M8.5 19H15a3.5 3.5 0 0 0 0-7H9a3.5 3.5 0 0 1 0-7h6.5" />
  </Svg>;
}

/* Travel history */
export function IconTravels(p: IconProps) {
  return <Svg {...p}>
    <path d="M3 12a9 9 0 1 0 3-6.7" />
    <path d="M3 4v5h5" />
    <path d="M12 7v5l3.5 2" />
  </Svg>;
}

/* Station building */
export function IconStation(p: IconProps) {
  return <Svg {...p}>
    <path d="M3 21h18" />
    <path d="M5 21V9l7-5 7 5v12" />
    <path d="M9.5 21v-5h5v5" />
    <path d="M9 11h1.5M13.5 11H15" />
  </Svg>;
}

/* Speed gauge */
export function IconSpeed(p: IconProps) {
  return <Svg {...p}>
    <path d="M4 18a9 9 0 1 1 16 0" />
    <path d="M12 14l4-4" />
    <circle cx="12" cy="14" r="1.5" fill="currentColor" stroke="none" />
  </Svg>;
}

/* Offline / wifi off */
export function IconWifiOff(p: IconProps) {
  return <Svg {...p}>
    <path d="M2 2l20 20" />
    <path d="M8.5 16.5a5 5 0 0 1 7 0" />
    <path d="M5 13a10 10 0 0 1 3.5-2.3" />
    <path d="M15.5 10.7A10 10 0 0 1 19 13" />
    <path d="M2 8.8A15 15 0 0 1 7 5.5" />
    <path d="M12 5a15 15 0 0 1 10 3.8" />
    <path d="M12 20h.01" />
  </Svg>;
}

/* Wifi on */
export function IconWifi(p: IconProps) {
  return <Svg {...p}>
    <path d="M2 8.8a15 15 0 0 1 20 0" />
    <path d="M5 13a10 10 0 0 1 14 0" />
    <path d="M8.5 16.5a5 5 0 0 1 7 0" />
    <path d="M12 20h.01" />
  </Svg>;
}

/* Swap stations */
export function IconSwap(p: IconProps) {
  return <Svg {...p}>
    <path d="M7 4L3 8l4 4" />
    <path d="M3 8h13a4 4 0 0 1 0 8h-1" />
    <path d="M17 20l4-4-4-4" />
  </Svg>;
}

/* Calendar */
export function IconCalendar(p: IconProps) {
  return <Svg {...p}>
    <rect x="3" y="5" width="18" height="16" rx="2.5" />
    <path d="M3 10h18M8 3v4M16 3v4" />
  </Svg>;
}

/* Bell */
export function IconBell(p: IconProps) {
  return <Svg {...p}>
    <path d="M18 8a6 6 0 1 0-12 0c0 7-3 9-3 9h18s-3-2-3-9" />
    <path d="M13.7 21a2 2 0 0 1-3.4 0" />
  </Svg>;
}

/* Heart / favourite */
export function IconHeart(p: IconProps) {
  return <Svg {...p}>
    <path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1-1.1a5.5 5.5 0 0 0-7.8 7.8l1.1 1L12 21l7.7-7.6 1.1-1a5.5 5.5 0 0 0 0-7.8z" />
  </Svg>;
}

/* Map pin */
export function IconPin(p: IconProps) {
  return <Svg {...p}>
    <path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0z" />
    <circle cx="12" cy="10" r="3" />
  </Svg>;
}

/* Clock */
export function IconClock(p: IconProps) {
  return <Svg {...p}>
    <circle cx="12" cy="12" r="9" />
    <path d="M12 7v5l3.5 2" />
  </Svg>;
}

/* Refresh */
export function IconRefresh(p: IconProps) {
  return <Svg {...p}>
    <path d="M21 12a9 9 0 1 1-2.6-6.4" />
    <path d="M21 3v6h-6" />
  </Svg>;
}

/* Upload */
export function IconUpload(p: IconProps) {
  return <Svg {...p}>
    <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" />
    <path d="M17 8l-5-5-5 5" />
    <path d="M12 3v13" />
  </Svg>;
}

/* Theme (half circle) */
export function IconTheme(p: IconProps) {
  return <Svg {...p}>
    <circle cx="12" cy="12" r="9" />
    <path d="M12 3a9 9 0 0 0 0 18z" fill="currentColor" stroke="none" />
  </Svg>;
}

/* System / device */
export function IconSystem(p: IconProps) {
  return <Svg {...p}>
    <rect x="2" y="4" width="20" height="13" rx="2" />
    <path d="M8 21h8M12 17v4" />
  </Svg>;
}

/* Info */
export function IconInfo(p: IconProps) {
  return <Svg {...p}>
    <circle cx="12" cy="12" r="9" />
    <path d="M12 16v-5M12 8h.01" />
  </Svg>;
}

/* Check */
export function IconCheck(p: IconProps) {
  return <Svg {...p}>
    <path d="M20 6L9 17l-5-5" />
  </Svg>;
}

/* Close */
export function IconClose(p: IconProps) {
  return <Svg {...p}>
    <path d="M18 6L6 18M6 6l12 12" />
  </Svg>;
}

/* Plus */
export function IconPlus(p: IconProps) {
  return <Svg {...p}>
    <path d="M12 5v14M5 12h14" />
  </Svg>;
}

/* Search */
export function IconSearch(p: IconProps) {
  return <Svg {...p}>
    <circle cx="11" cy="11" r="7" />
    <path d="M20 20l-3.5-3.5" />
  </Svg>;
}

/* Mail */
export function IconMail(p: IconProps) {
  return <Svg {...p}>
    <rect x="2.5" y="5" width="19" height="14" rx="2.5" />
    <path d="M3 7l9 6 9-6" />
  </Svg>;
}

/* User */
export function IconUser(p: IconProps) {
  return <Svg {...p}>
    <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2" />
    <circle cx="12" cy="7" r="4" />
  </Svg>;
}

/* Card / ticket */
export function IconCard(p: IconProps) {
  return <Svg {...p}>
    <rect x="2.5" y="5" width="19" height="14" rx="2.5" />
    <path d="M2.5 10h19M6 15h4" />
  </Svg>;
}

/* Bolt (fast) */
export function IconBolt(p: IconProps) {
  return <Svg {...p}>
    <path d="M13 2L4.5 13.5H11l-1 8.5 8.5-11.5H12l1-8.5z" />
  </Svg>;
}
