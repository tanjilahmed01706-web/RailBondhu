/* ---------- Material 3 Icons (colored) ---------- */
/* All icons use @mui/icons-material (Material Design 3).
   Every component accepts size, color, aria-label, and style props so callers
   can render brand-colored icons; decorative icons are aria-hidden by default. */

import React from 'react';
import {
  Home,
  Search,
  Menu,
  Notifications,
  NotificationsActive,
  Settings,
  Star,
  AccessTime,
  DarkMode,
  LightMode,
  Check,
  CheckCircle,
  Email,
  Lock,
  Person,
  PersonOff,
  HowToReg,
  Logout,
  Apartment,
  LocationOn,
  CalendarToday,
  Delete,
  Close,
  Pause,
  PlayArrow,
  Add,
  Remove,
  Shield,
  Security,
  Language,
  Computer,
  HelpOutlined,
  Info,
  VerifiedUser,
  Train,
  DirectionsRailway,
  MyLocation,
  Speed,
  Navigation,
  Schedule,
  Storefront,
  Map,
  Clear,
  ArrowRight,
  SwapHoriz,
  WifiOff,
  ErrorOutlined,
  BookmarkBorder,
  KeyboardArrowRight,
  KeyboardArrowLeft,
  AutoAwesome,
  AccountCircle,
  ExitToApp,
  DeleteForever,
  People,
  History,
  Route,
  Upload,
  Favorite,
  Refresh,
  Visibility,
  VisibilityOff,
  Wifi,
  ViewList,
} from '@mui/icons-material';

type MuiIconProps = { size?: number; color?: string; className?: string; 'aria-label'?: string; style?: React.CSSProperties };

function MuiIcon(Component: React.ComponentType<any>, { size = 24, color, className, 'aria-label': ariaLabel, style }: MuiIconProps) {
  return (
    <Component
      style={{
        color,
        width: size,
        height: size,
        fontSize: size,
        flexShrink: 0,
        ...style,
      }}
      className={className}
      aria-label={ariaLabel}
      aria-hidden={ariaLabel ? undefined : true}
    />
  );
}

/* ---------- RailBondhu domain icons ---------- */

export function IconTrain(p: MuiIconProps) { return MuiIcon(Train, p); }
export function IconTrainTrack(p: MuiIconProps) { return MuiIcon(DirectionsRailway, p); }
export function IconStation(p: MuiIconProps) { return MuiIcon(Storefront, p); }
export function IconPassengers(p: MuiIconProps) { return MuiIcon(People, p); }
export function IconLiveBoard(p: MuiIconProps) { return MuiIcon(ViewList, p); }
export function IconRoute(p: MuiIconProps) { return MuiIcon(Route, p); }
export function IconTravels(p: MuiIconProps) { return MuiIcon(History, p); }
export function IconSpeed(p: MuiIconProps) { return MuiIcon(Speed, p); }
export function IconWifiOff(p: MuiIconProps) { return MuiIcon(WifiOff, p); }
export function IconWifi(p: MuiIconProps) { return MuiIcon(Wifi, p); }
export function IconSwap(p: MuiIconProps) { return MuiIcon(SwapHoriz, p); }
export function IconCalendar(p: MuiIconProps) { return MuiIcon(CalendarToday, p); }
export function IconBell(p: MuiIconProps) { return MuiIcon(Notifications, p); }
export function IconHeart(p: MuiIconProps) { return MuiIcon(Favorite, p); }
export function IconPin(p: MuiIconProps) { return MuiIcon(LocationOn, p); }
export function IconClock(p: MuiIconProps) { return MuiIcon(AccessTime, p); }
export function IconRefresh(p: MuiIconProps) { return MuiIcon(Refresh, p); }
export function IconUpload(p: MuiIconProps) { return MuiIcon(Upload, p); }
export function IconTheme(p: MuiIconProps) { return MuiIcon(DarkMode, p); }

/* ---------- Standard Material 3 replacements ---------- */

export function IconHome(p: MuiIconProps) { return MuiIcon(Home, p); }
export function IconSearch(p: MuiIconProps) { return MuiIcon(Search, p); }
export function IconSearch2(p: MuiIconProps) { return MuiIcon(Search, p); }
export function IconMenu(p: MuiIconProps) { return MuiIcon(Menu, p); }
export function IconBellRing(p: MuiIconProps) { return MuiIcon(NotificationsActive, p); }
export function IconSettings(p: MuiIconProps) { return MuiIcon(Settings, p); }
export function IconSettings2(p: MuiIconProps) { return MuiIcon(Settings, p); }
export function IconStar(p: MuiIconProps) { return MuiIcon(Star, p); }
export function IconMoon(p: MuiIconProps) { return MuiIcon(DarkMode, p); }
export function IconSun(p: MuiIconProps) { return MuiIcon(LightMode, p); }
export function IconCheck(p: MuiIconProps) { return MuiIcon(Check, p); }
export function IconCheckCircle(p: MuiIconProps) { return MuiIcon(CheckCircle, p); }
export function IconMail(p: MuiIconProps) { return MuiIcon(Email, p); }
export function IconLock(p: MuiIconProps) { return MuiIcon(Lock, p); }
export function IconUser(p: MuiIconProps) { return MuiIcon(Person, p); }
export function IconUserX(p: MuiIconProps) { return MuiIcon(PersonOff, p); }
export function IconUserCheck(p: MuiIconProps) { return MuiIcon(HowToReg, p); }
export function IconLogout(p: MuiIconProps) { return MuiIcon(Logout, p); }
export function IconLogout2(p: MuiIconProps) { return MuiIcon(Logout, p); }
export function IconBuilding(p: MuiIconProps) { return MuiIcon(Apartment, p); }
export function IconBuilding2(p: MuiIconProps) { return MuiIcon(Apartment, p); }
export function IconMapPin(p: MuiIconProps) { return MuiIcon(LocationOn, p); }
export function IconCalendar2(p: MuiIconProps) { return MuiIcon(CalendarToday, p); }
export function IconTrash(p: MuiIconProps) { return MuiIcon(Delete, p); }
export function IconTrash2(p: MuiIconProps) { return MuiIcon(Delete, p); }
export function IconTrashForever(p: MuiIconProps) { return MuiIcon(DeleteForever, p); }
export function IconX(p: MuiIconProps) { return MuiIcon(Close, p); }
export function IconX2(p: MuiIconProps) { return MuiIcon(Close, p); }
export function IconPause(p: MuiIconProps) { return MuiIcon(Pause, p); }
export function IconPause2(p: MuiIconProps) { return MuiIcon(Pause, p); }
export function IconPlay(p: MuiIconProps) { return MuiIcon(PlayArrow, p); }
export function IconPlay2(p: MuiIconProps) { return MuiIcon(PlayArrow, p); }
export function IconPlus(p: MuiIconProps) { return MuiIcon(Add, p); }
export function IconPlus2(p: MuiIconProps) { return MuiIcon(Add, p); }
export function IconMinus(p: MuiIconProps) { return MuiIcon(Remove, p); }
export function IconMinus2(p: MuiIconProps) { return MuiIcon(Remove, p); }
export function IconShield(p: MuiIconProps) { return MuiIcon(Shield, p); }
export function IconShield2(p: MuiIconProps) { return MuiIcon(Shield, p); }
export function IconShieldCheck(p: MuiIconProps) { return MuiIcon(Security, p); }
export function IconGlobe(p: MuiIconProps) { return MuiIcon(Language, p); }
export function IconMonitor(p: MuiIconProps) { return MuiIcon(Computer, p); }
export function IconMonitor2(p: MuiIconProps) { return MuiIcon(Computer, p); }
export function IconCircleHelp(p: MuiIconProps) { return MuiIcon(HelpOutlined, p); }
export function IconInfo(p: MuiIconProps) { return MuiIcon(Info, p); }
export function IconInfo2(p: MuiIconProps) { return MuiIcon(Info, p); }
export function IconBadgeCheck(p: MuiIconProps) { return MuiIcon(VerifiedUser, p); }
export function IconLocateFixed(p: MuiIconProps) { return MuiIcon(MyLocation, p); }
export function IconGauge(p: MuiIconProps) { return MuiIcon(Speed, p); }
export function IconNavigation(p: MuiIconProps) { return MuiIcon(Navigation, p); }
export function IconCalendarClock(p: MuiIconProps) { return MuiIcon(Schedule, p); }
export function IconMapIcon(p: MuiIconProps) { return MuiIcon(Map, p); }
export function IconSearchX(p: MuiIconProps) { return MuiIcon(Clear, p); }
export function IconArrowRight(p: MuiIconProps) { return MuiIcon(ArrowRight, p); }
export function IconArrowRight2(p: MuiIconProps) { return MuiIcon(ArrowRight, p); }
export function IconArrowLeftRight(p: MuiIconProps) { return MuiIcon(SwapHoriz, p); }
export function IconAlertTriangle(p: MuiIconProps) { return MuiIcon(ErrorOutlined, p); }
export function IconAlertCircle(p: MuiIconProps) { return MuiIcon(ErrorOutlined, p); }
export function IconBookmark(p: MuiIconProps) { return MuiIcon(BookmarkBorder, p); }
export function IconChevronRight(p: MuiIconProps) { return MuiIcon(KeyboardArrowRight, p); }
export function IconChevronLeft(p: MuiIconProps) { return MuiIcon(KeyboardArrowLeft, p); }
export function IconSparkles(p: MuiIconProps) { return MuiIcon(AutoAwesome, p); }
export function IconUserCircle(p: MuiIconProps) { return MuiIcon(AccountCircle, p); }
export function IconLogoutAlt(p: MuiIconProps) { return MuiIcon(ExitToApp, p); }
export function IconEye(p: MuiIconProps) { return MuiIcon(Visibility, p); }
export function IconEyeOff(p: MuiIconProps) { return MuiIcon(VisibilityOff, p); }
