/* RailBondhu data layer — wired to Supabase.
   Real station data imported from reference APK (TrainKothai v1.6.5).
   Rail line polylines decoded from APK for accurate map routes. */

import { supabase } from './lib/supabase';
import type { Database } from './lib/supabase';
import { STATIONS as APK_STATIONS } from './stations.gen';
import { RAIL_LINES } from './railLines.gen';
import { validateReport, type GpsReport as EngineGpsReport } from './tracking-engine';

export type Lang = 'en' | 'bn';
export type ThemeMode = 'system' | 'light' | 'dark';
export type TrainStatus = 'ontime' | 'delayed' | 'early' | 'unknown';
export type Category = 'Intercity' | 'Express' | 'Mail' | 'Local';

export interface Station { id: string; en: string; bn: string; code: string; lat: number; lng: number; district: string }
export interface Stop { stationId: string; arr: string; dep: string; platform?: string }
export interface Train {
  id: string; no: string; en: string; bn: string; category: Category;
  fromId: string; toId: string; dep: string; arr: string; duration: string;
  status: TrainStatus; delayMin?: number; days: string[]; stops: Stop[];
  live?: { speedKmh: number; nextStationId: string; eta: string; updatedMinAgo: number; confidence: 'operator' | 'passenger' | 'estimated'; progress: number };
}

/* Legacy slug → APK station ID mapping (from stations_v1.json in reference APK) */
export const SLUG_TO_APK: Record<string, string> = {
  dhaka: '1', airport: '2', joydebpur: '5', tangail: '15',
  sirajganj: '278', ishurdi: '54', rajshahi: '59', cumilla: '30',
  chittagong: '39', sylhet: '48', khulna: '91', mymensingh: '10',
  rangpur: '69', dinajpur: '72', narayanganj: '200', brahmanbaria: '26',
  sreemangal: '44', jessore: '301', benapole: '93',
};

/* Real stations from APK, keyed by legacy slug for backward compatibility */
export const STATIONS: Station[] = APK_STATIONS.map(s => ({
  id: s.id,
  en: s.en,
  bn: s.bn,
  code: s.code,
  lat: s.lat,
  lng: s.lng,
  district: '',
}));

/* Resolve a legacy slug to its APK station ID, then look up the real station */
export const stationById = (id: string): Station => {
  const apkId = SLUG_TO_APK[id] ?? id;
  return APK_STATIONS.find(s => s.id === apkId) ?? APK_STATIONS[0];
};

/* Resolve a legacy slug to its APK station ID string */
export const stationIdForSlug = (slug: string): string => SLUG_TO_APK[slug] ?? slug;

/* Rail line polylines decoded from reference APK for accurate map routes */
export { RAIL_LINES, APK_STATIONS };

const S = (stationId: string, arr: string, dep: string, platform?: string): Stop => ({ stationId, arr, dep, platform });

export const TRAINS: Train[] = [
  {
    id: 't726', no: '726', en: 'Sonar Bangla Express', bn: 'সোনার বাংলা এক্সপ্রেস', category: 'Intercity',
    fromId: 'dhaka', toId: 'chittagong', dep: '07:00 AM', arr: '12:30 PM', duration: '5h 30m', status: 'ontime',
    days: ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    stops: [S('dhaka', '—', '07:00 AM', '1'), S('airport', '07:22 AM', '07:24 AM'), S('narayanganj', '07:48 AM', '07:50 AM'), S('cumilla', '10:42 AM', '10:45 AM'), S('brahmanbaria', '11:35 AM', '11:37 AM'), S('chittagong', '12:30 PM', '—', '2')],
    live: { speedKmh: 68, nextStationId: 'cumilla', eta: '10:42 AM', updatedMinAgo: 1, confidence: 'operator', progress: 0.62 },
  },
  {
    id: 't709', no: '709', en: 'Meghna Express', bn: 'মেঘনা এক্সপ্রেস', category: 'Intercity',
    fromId: 'dhaka', toId: 'chittagong', dep: '09:20 AM', arr: '03:10 PM', duration: '5h 50m', status: 'delayed', delayMin: 10,
    days: ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    stops: [S('dhaka', '—', '09:20 AM', '3'), S('airport', '09:42 AM', '09:44 AM'), S('cumilla', '12:05 PM', '12:08 PM'), S('chittagong', '03:10 PM', '—', '1')],
  },
  {
    id: 't753', no: '753', en: 'Padma Express', bn: 'পদ্মা এক্সপ্রেস', category: 'Intercity',
    fromId: 'dhaka', toId: 'rajshahi', dep: '10:00 AM', arr: '04:35 PM', duration: '6h 35m', status: 'ontime',
    days: ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    stops: [S('dhaka', '—', '10:00 AM', '2'), S('joydebpur', '10:45 AM', '10:47 AM'), S('tangail', '11:50 AM', '11:52 AM'), S('sirajganj', '01:05 PM', '01:07 PM'), S('ishurdi', '02:20 PM', '02:22 PM'), S('rajshahi', '04:35 PM', '—', '1')],
    live: { speedKmh: 74, nextStationId: 'ishurdi', eta: '02:20 PM', updatedMinAgo: 3, confidence: 'estimated', progress: 0.55 },
  },
  {
    id: 't771', no: '771', en: 'Mohanagar Express', bn: 'মহানগর এক্সপ্রেস', category: 'Intercity',
    fromId: 'dhaka', toId: 'chittagong', dep: '10:20 AM', arr: '04:05 PM', duration: '5h 45m', status: 'ontime',
    days: ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    stops: [S('dhaka', '—', '10:20 AM', '4'), S('cumilla', '01:15 PM', '01:18 PM'), S('chittagong', '04:05 PM', '—', '2')],
  },
  {
    id: 't717', no: '717', en: 'Jayantika Express', bn: 'জয়ন্তিকা এক্সপ্রেস', category: 'Intercity',
    fromId: 'dhaka', toId: 'sylhet', dep: '11:15 AM', arr: '05:40 PM', duration: '6h 25m', status: 'ontime',
    days: ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    stops: [S('dhaka', '—', '11:15 AM', '5'), S('brahmanbaria', '01:50 PM', '01:52 PM'), S('sreemangal', '03:40 PM', '03:42 PM'), S('sylhet', '05:40 PM', '—', '1')],
  },
  {
    id: 't725', no: '725', en: 'Sundarban Express', bn: 'সুন্দরবন এক্সপ্রেস', category: 'Intercity',
    fromId: 'dhaka', toId: 'khulna', dep: '08:15 AM', arr: '02:50 PM', duration: '6h 35m', status: 'delayed', delayMin: 25,
    days: ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    stops: [S('dhaka', '—', '08:15 AM', '6'), S('joydebpur', '09:00 AM', '09:02 AM'), S('jessore', '01:10 PM', '01:12 PM'), S('khulna', '02:50 PM', '—', '1')],
  },
  {
    id: 't761', no: '761', en: 'Benapole Express', bn: 'বেনাপোল এক্সপ্রেস', category: 'Intercity',
    fromId: 'dhaka', toId: 'benapole', dep: '01:30 PM', arr: '06:45 PM', duration: '5h 15m', status: 'ontime',
    days: ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    stops: [S('dhaka', '—', '01:30 PM', '2'), S('joydebpur', '02:15 PM', '02:17 PM'), S('jessore', '05:30 PM', '05:32 PM'), S('benapole', '06:45 PM', '—', '1')],
  },
  {
    id: 't707', no: '707', en: 'Tista Express', bn: 'তিস্তা এক্সপ্রেস', category: 'Intercity',
    fromId: 'dhaka', toId: 'rangpur', dep: '05:00 PM', arr: '11:30 PM', duration: '6h 30m', status: 'unknown',
    days: ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    stops: [S('dhaka', '—', '05:00 PM', '3'), S('joydebpur', '05:45 PM', '05:47 PM'), S('tangail', '06:50 PM', '06:52 PM'), S('sirajganj', '08:05 PM', '08:07 PM'), S('rangpur', '11:30 PM', '—', '1')],
  },
  {
    id: 't729', no: '729', en: 'Mohanagar Godhuli', bn: 'মহানগর গোধূলি', category: 'Intercity',
    fromId: 'chittagong', toId: 'dhaka', dep: '03:00 PM', arr: '08:45 PM', duration: '5h 45m', status: 'ontime',
    days: ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    stops: [S('chittagong', '—', '03:00 PM', '1'), S('cumilla', '05:40 PM', '05:43 PM'), S('dhaka', '08:45 PM', '—', '2')],
  },
  {
    id: 't733', no: '733', en: 'Parabat Express', bn: 'পারাবত এক্সপ্রেস', category: 'Intercity',
    fromId: 'dhaka', toId: 'sylhet', dep: '06:30 AM', arr: '12:55 PM', duration: '6h 25m', status: 'ontime',
    days: ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    stops: [S('dhaka', '—', '06:30 AM', '1'), S('brahmanbaria', '09:05 AM', '09:07 AM'), S('sreemangal', '10:55 AM', '10:57 AM'), S('sylhet', '12:55 PM', '—', '2')],
  },
  {
    id: 't751', no: '751', en: 'Lalmoni Express', bn: 'লালমনি এক্সপ্রেস', category: 'Intercity',
    fromId: 'dhaka', toId: 'rangpur', dep: '09:45 PM', arr: '04:15 AM', duration: '6h 30m', status: 'ontime',
    days: ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    stops: [S('dhaka', '—', '09:45 PM', '4'), S('joydebpur', '10:30 PM', '10:32 PM'), S('tangail', '11:35 PM', '11:37 PM'), S('rangpur', '04:15 AM', '—', '1')],
  },
  {
    id: 't715', no: '715', en: 'Kapotaksha Express', bn: 'কপোতাক্ষ এক্সপ্রেস', category: 'Mail',
    fromId: 'khulna', toId: 'dhaka', dep: '07:30 AM', arr: '02:05 PM', duration: '6h 35m', status: 'unknown',
    days: ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    stops: [S('khulna', '—', '07:30 AM', '1'), S('jessore', '08:35 AM', '08:37 AM'), S('dhaka', '02:05 PM', '—', '3')],
  },
];

export const POPULAR_ROUTES: [string, string][] = [
  ['dhaka', 'rajshahi'], ['dhaka', 'chittagong'], ['dhaka', 'sylhet'], ['dhaka', 'khulna'],
];

/* Supabase-backed fetch functions with demo data fallback. */
export async function fetchTrains(fromId: string, toId: string, category?: string, signal?: AbortSignal): Promise<Train[]> {
  try {
    const from = stationById(fromId);
    const to = stationById(toId);
    let query = supabase
      .from('trains_with_stops')
      .select('*')
      .ilike('from_station_en', `%${from.en}%`)
      .ilike('to_station_en', `%${to.en}%`);
    if (category && category !== 'All') query = query.eq('category', category);
    const { data, error } = await query;
    if (error) throw error;
    return (data ?? []).map(row => ({
      id: row.train_id,
      no: row.train_no,
      en: row.name_en,
      bn: row.name_bn,
      category: row.category as Category,
      fromId, toId,
      dep: row.departure_time,
      arr: row.arrival_time,
      duration: '',
      status: row.status as TrainStatus,
      delayMin: row.delay_minutes ?? undefined,
      days: ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      stops: [],
      live: row.speed_kmh != null ? {
        speedKmh: row.speed_kmh,
        nextStationId: '',
        eta: row.eta ?? '',
        updatedMinAgo: 0,
        confidence: (row.confidence as 'operator' | 'passenger' | 'estimated') ?? 'estimated',
        progress: 0,
      } : undefined,
    }));
  } catch (err) {
    // Fallback to demo data when Supabase is unavailable
    return new Promise((resolve) => {
      setTimeout(() => {
        if (signal?.aborted) return;
        let list = TRAINS.filter(tr => tr.fromId === fromId && tr.toId === toId);
        if (category && category !== 'All') list = list.filter(tr => tr.category === category);
        resolve(list);
      }, 100);
    });
  }
}

export async function fetchStationTrains(stationId: string): Promise<Train[]> {
  try {
    const st = stationById(stationId);
    const { data, error } = await supabase
      .from('trains_with_stops')
      .select('*')
      .or(`from_station_en.ilike.%${st.en}%,to_station_en.ilike.%${st.en}%`);
    if (error) throw error;
    return (data ?? []).map(row => ({
      id: row.train_id,
      no: row.train_no,
      en: row.name_en,
      bn: row.name_bn,
      category: row.category as Category,
      fromId: stationId, toId: stationId,
      dep: row.departure_time,
      arr: row.arrival_time,
      duration: '',
      status: row.status as TrainStatus,
      delayMin: row.delay_minutes ?? undefined,
      days: ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      stops: [],
      live: row.speed_kmh != null ? {
        speedKmh: row.speed_kmh,
        nextStationId: '',
        eta: row.eta ?? '',
        updatedMinAgo: 0,
        confidence: (row.confidence as 'operator' | 'passenger' | 'estimated') ?? 'estimated',
        progress: 0,
      } : undefined,
    }));
  } catch (err) {
    return new Promise(res => setTimeout(() => res(TRAINS.filter(tr => tr.stops.some(s => s.stationId === stationId))), 100));
  }
}

/* ---------- Crowdsourced GPS reporting (§7) ----------
 *
 * Voluntary, opt-in passenger location reports. Submissions are validated
 * server-side (see tracking-engine.validateReport) before being accepted.
 * Reports carry a pseudonymous session id — no persistent individual
 * passenger trail is published to other users.
 */

export interface SubmitReportInput {
  sessionId: string;
  trainId?: string | null;
  lat: number;
  lng: number;
  accuracyMeters?: number | null;
  speedKmh?: number | null;
  headingDeg?: number | null;
  deviceTs: number; // epoch seconds
}

/** Submit a validated GPS report for an active tracking session. */
export async function submitGpsReport(input: SubmitReportInput): Promise<{ ok: boolean; error?: string }> {
  // Client-side pre-validation (fast failure before network).
  const pre = validateReport({
    lat: input.lat,
    lng: input.lng,
    speedKmh: input.speedKmh ?? null,
    accuracyMeters: input.accuracyMeters ?? null,
    deviceTs: input.deviceTs,
    receivedTs: Math.floor(Date.now() / 1000),
  });
  if (!pre.ok) {
    return { ok: false, error: `rejected: ${pre.reason}` };
  }

  const { data, error } = await supabase
    .from('gps_reports')
    .insert([
      {
        session_id: input.sessionId,
        train_id: input.trainId ?? null,
        lat: input.lat,
        lng: input.lng,
        accuracy_meters: input.accuracyMeters ?? null,
        speed_kmh: input.speedKmh ?? null,
        heading_deg: input.headingDeg ?? null,
        device_ts: new Date(input.deviceTs * 1000).toISOString(),
        source: 'passenger',
        validation_status: 'pending',
      },
    ])
    .select()
    .single();

  if (error) return { ok: false, error: error.message };
  return { ok: true };
}

/** Start an opt-in tracking session. Returns the session id or null. */
export async function startTrackingSession(trainId?: string | null, routeKey?: string | null): Promise<{ ok: boolean; sessionId?: string; error?: string }> {
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) {
    return { ok: false, error: 'not-authenticated' };
  }
  const expiresAt = new Date(Date.now() + 24 * 60 * 60 * 1000).toISOString(); // 24h default
  const { data, error } = await supabase
    .from('tracking_sessions')
    .insert([{ user_id: user.id, train_id: trainId ?? null, route_key: routeKey ?? null, status: 'active', expires_at: expiresAt }])
    .select('id')
    .single();
  if (error) return { ok: false, error: error.message };
  return { ok: true, sessionId: data.id };
}

/** Stop an active tracking session. */
export async function stopTrackingSession(sessionId: string): Promise<{ ok: boolean; error?: string }> {
  const { error } = await supabase
    .from('tracking_sessions')
    .update({ status: 'stopped', stopped_at: new Date().toISOString() })
    .eq('id', sessionId);
  if (error) return { ok: false, error: error.message };
  return { ok: true };
}

/* ---------- i18n ---------- */
export const STR = {
  en: {
    tagline: 'Your Train. Your Journey. Live.', goodMorning: 'Good Morning!', planJourney: 'Plan your journey',
    searchPlaceholder: 'Search train, station…', liveMap: 'Live Map', trains: 'Trains', stations: 'Stations', timetable: 'Timetable',
    popularTrains: 'Popular Trains', popularRoutes: 'Popular Routes', liveTrains: 'Live Trains', seeAll: 'See All',
    from: 'From', to: 'To', date: 'Date', searchTrains: 'Search Trains', home: 'Home', map: 'Map', saved: 'Saved', settings: 'Settings',
    onTime: 'On Time', delayed: 'Delayed', early: 'Early', statusUnknown: 'Status unknown',
    next: 'Next', skip: 'Skip', trackLive: 'Track Live', viewOnMap: 'View on Map',
    nextStation: 'Next Station', eta: 'ETA', speed: 'Speed', lastUpdated: 'Updated', live: 'Live',
    schedule: 'Schedule', route: 'Route', about: 'About', arrivals: 'Arrivals', departures: 'Departures', info: 'Info',
    upcomingTrains: 'Upcoming Trains', noResults: 'No trains found', noResultsSub: 'Try a different route or date.',
    retry: 'Retry', loading: 'Loading…', offline: 'You are offline', offlineSub: 'Showing saved information. Live updates are paused.',
    demoData: 'Demo data — not live', stale: 'Stale', confidence: 'Data source',
    confOperator: 'Operator-provided', confPassenger: 'Passenger-reported', confEstimated: 'Estimated',
    savedJourneys: 'Saved Journeys', savedTrains: 'Saved Trains', recentSearches: 'Recent Searches', clearAll: 'Clear All',
    trackAlerts: 'Track Alerts', removeSaved: 'Remove', addSaved: 'Save journey', emptySaved: 'No saved journeys yet',
    emptySavedSub: 'Tap the bookmark on any train to save it here.', language: 'Language', theme: 'Theme',
    notifications: 'Notifications', locationAccess: 'Location Access', privacy: 'Privacy & Security', help: 'Help & Support',
    aboutApp: 'About RailBondhu', logout: 'Log Out', alwaysAllow: 'Always Allow', denied: 'Denied', notAsked: 'Not asked',
    light: 'Light', dark: 'Dark', system: 'System', bangla: 'বাংলা', english: 'English',
    trainNo: 'Train No', category: 'Category', direction: 'Direction', up: 'Up', down: 'Down',
    operatingDays: 'Operating days', platform: 'Platform', scheduled: 'Scheduled', estimated: 'Estimated', actual: 'Actual',
    delay: 'Delay', passed: 'Passed', current: 'Current', upcoming: 'Upcoming',
    searchTitle: 'Search Trains', filters: 'Filters', reset: 'Reset', all: 'All',
    sameStation: 'From and To stations cannot be the same.', pickStations: 'Please select both stations.',
    stationInfo: 'Station Information', code: 'Code', location: 'Location', facilities: 'Facilities',
    noStationTrains: 'No trains scheduled here right now.', serviceUnavailable: 'Service unavailable',
    zoomIn: 'Zoom in', zoomOut: 'Zoom out', recenter: 'Recenter on train', pauseLive: 'Pause live updates', resumeLive: 'Resume live updates',
    trackingUnavailable: 'Live tracking is not available for this train yet.', trackingUnavailableSub: 'We will show the button here as soon as a verified position feed is connected.',
    onboard1T: 'Track Trains in Real-Time', onboard1B: 'Get live location, schedule and ETA of Bangladesh trains.',
    onboard2T: 'Plan Every Journey', onboard2B: 'Search routes, check timetables and save your favourite trains.',
    onboard3T: 'Stay Updated, Travel Smart', onboard3B: 'Smart alerts for delays and arrivals — in Bangla and English.',
    getStarted: 'Get Started', notificationsOn: 'On', notificationsOff: 'Off',
    confirmClear: 'Clear all saved journeys?', confirmClearSub: 'This removes every saved train and recent search. This cannot be undone.',
    cancel: 'Cancel', clear: 'Clear', savedToast: 'Journey saved', removedToast: 'Removed from Saved',
    routeToStation: 'Route to station', demoNote: 'Sample timetable for design preview. Not verified railway data.',
    kmph: 'km/h', minAgo: 'min ago', justNow: 'just now', guestUser: 'RailBondhu User', guestSub: 'guest@railbondhu.app',
    searchTrainsHint: 'Search by train name or number', noMatch: 'No trains match your search.',
    passedStation: 'Passed', enRoute: 'En route', notStarted: 'Not started',
    admin: 'Admin', dashboard: 'Dashboard', audit: 'Audit Log',
    signin: 'Sign In', signup: 'Sign Up', signInFailed: 'Sign in failed',
    /* Auth screens */
    welcome: 'Welcome', welcomeBn: 'স্বাগতম', journeyStarts: 'Your Journey Starts Here',
    journeyStartsBn: 'আপনার যাত্রা শুরু হচ্ছে', discoverTrains: 'Discover trains, explore routes and stay connected throughout your journey.',
    discoverTrainsBn: 'ট্রেন খুঁজুন, রুট অন্বেষণ করুন এবং আপনার যাত্রার সময় সংযুক্ত থাকুন।',
    continueGoogle: 'Continue with Google', signIn: 'Sign In', createAccount: 'Create Account',
    continueGuest: 'Continue as Guest', terms: 'Terms',
    welcomeBack: 'Welcome Back!', signInSubtitle: 'Sign in to continue your journey.',
    email: 'Email', password: 'Password', showPassword: 'Show', hidePassword: 'Hide',
    rememberMe: 'Remember Me', forgotPassword: 'Forgot Password?', signInButton: 'Sign In',
    orContinueWith: 'OR CONTINUE WITH', continueWithGoogle: 'Continue with Google',
    noAccount: "Don't have an account?", createAccountLink: 'Create Account',
    haveAccount: 'Already have an account?', signInLink: 'Sign In',
    fullName: 'Full Name', emailAddress: 'Email Address', phoneNumber: 'Phone Number',
    confirmPassword: 'Confirm Password', createAccountButton: 'Create Account',
    passwordStrength: 'Password strength', weak: 'Weak', fair: 'Fair', good: 'Good', strong: 'Strong',
    passwordsMustMatch: 'Passwords must match', termsConsent: 'I agree to the Terms and Privacy Policy',
    googleAuth: 'Google Authentication', googleSignIn: 'Sign in with Google',
    forgotPasswordTitle: 'Forgot Password?', forgotPasswordSub: 'Enter your email and we will send you a reset link.',
    sendResetLink: 'Send Reset Link', backToLogin: 'Back to Login',
    verifyEmail: 'Verify Your Email', verifyEmailSub: 'A verification link has been sent to',
    resendVerification: 'Resend Verification Email', changeEmail: 'Change Email',
    userProfile: 'User Profile', editProfile: 'Edit Profile', myTravelActivity: 'My Travel Activity',
    savedRoutes: 'Saved Routes', activeJourney: 'Active Journey', journeyAlerts: 'Journey Alerts',
    quickActions: 'Quick actions', accountInformation: 'Account information',
    emailReadOnly: 'Email (read-only)', phoneVerification: 'Phone verification',
    preferredLanguage: 'Preferred language', optionalPreferences: 'Optional preferences',
    saveChanges: 'Save Changes', removePhoto: 'Remove photo', uploadProgress: 'Uploading…',
    accountSecurity: 'Account Security', changePassword: 'Change Password',
    verifiedEmail: 'Verified Email', verifiedPhone: 'Verified Phone', activeSessions: 'Active Sessions',
    privacySecurity: 'Privacy & Security', signOut: 'Sign Out', deleteAccount: 'Delete Account',
    currentPassword: 'Current Password', newPassword: 'New Password', confirmNewPassword: 'Confirm New Password',
    updatePassword: 'Update Password', deleteAccountTitle: 'Delete Account',
    deleteAccountSub: 'This will permanently delete your account and all associated data. This cannot be undone.',
    confirmDelete: 'Confirm Delete', settingsTitle: 'Settings',
    themeSystem: 'System', themeLight: 'Light', themeDark: 'Dark',
    notificationsLabel: 'Notifications', locationPermission: 'Location permission',
    helpSupport: 'Help & Support', aboutRailBondhu: 'About RailBondhu',
    logoutConfirm: 'Are you sure you want to sign out?', logoutConfirmSub: 'Your account and saved data will remain intact.',
    invalidCredentials: 'Invalid email or password.', emailRequired: 'Email is required.',
    invalidEmail: 'Please enter a valid email address.', passwordRequired: 'Password is required.',
    passwordTooShort: 'Password must be at least 6 characters.', networkError: 'Network error. Please try again.',
    rateLimit: 'Too many attempts. Please try again later.', expiredSession: 'Your session has expired. Please sign in again.',
    accountCreatedSuccess: 'Account created successfully. Please verify your email.',
    emailSent: 'Reset link sent. Please check your email.', emailVerified: 'Email verified successfully.',
    profileUpdated: 'Profile updated successfully.', avatarUploaded: 'Profile photo updated.',
    passwordUpdated: 'Password updated successfully.', accountDeleted: 'Account deleted successfully.',
    emailLabel: 'Email', accountCreated: 'Account created', savedStations: 'Saved Stations',
    name: 'Name', phoneLabel: 'Phone', editProfileTitle: 'Edit Profile',
    loggedOutTitle: 'Logged Out', loggedOutSub: 'You have been successfully signed out.', backToHome: 'Back to Home',
    verified: 'Verified', myJourneys: 'My Journeys', appearance: 'Appearance',
  },
  bn: {
    tagline: 'আপনার ট্রেন। আপনার যাত্রা। লাইভ।', goodMorning: 'সুপ্রভাত!', planJourney: 'আপনার যাত্রা পরিকল্পনা করুন',
    searchPlaceholder: 'ট্রেন, স্টেশন খুঁজুন…', liveMap: 'লাইভ ম্যাপ', trains: 'ট্রেন', stations: 'স্টেশন', timetable: 'সময়সূচি',
    popularTrains: 'জনপ্রিয় ট্রেন', popularRoutes: 'জনপ্রিয় রুট', liveTrains: 'লাইভ ট্রেন', seeAll: 'সব দেখুন',
    from: 'থেকে', to: 'যেখানে', date: 'তারিখ', searchTrains: 'ট্রেন খুঁজুন', home: 'হোম', map: 'ম্যাপ', saved: 'সংরক্ষিত', settings: 'সেটিংস',
    onTime: 'সময়মতো', delayed: 'বিলম্বিত', early: 'আগে', statusUnknown: 'অজানা অবস্থা',
    next: 'পরবর্তী', skip: 'এড়িয়ে যান', trackLive: 'লাইভ ট্র্যাক করুন', viewOnMap: 'ম্যাপে দেখুন',
    nextStation: 'পরবর্তী স্টেশন', eta: 'আনুমানিক পৌঁছানো', speed: 'গতি', lastUpdated: 'আপডেট', live: 'লাইভ',
    schedule: 'সময়সূচি', route: 'রুট', about: 'সম্পর্কে', arrivals: 'আগমন', departures: 'ছাড়া', info: 'তথ্য',
    upcomingTrains: 'আসন্ন ট্রেন', noResults: 'কোনো ট্রেন পাওয়া যায়নি', noResultsSub: 'অন্য রুট বা তারিখ চেষ্টা করুন।',
    retry: 'আবার চেষ্টা করুন', loading: 'লোড হচ্ছে…', offline: 'আপনি অফলাইনে আছেন', offlineSub: 'সংরক্ষিত তথ্য দেখানো হচ্ছে। লাইভ আপডেট বন্ধ।',
    demoData: 'ডেমো ডেটা — লাইভ নয়', stale: 'পুরনো', confidence: 'তথ্যের উৎস',
    confOperator: 'অপারেটর প্রদত্ত', confPassenger: 'যাত্রী রিপোর্ট', confEstimated: 'আনুমানিক',
    savedJourneys: 'সংরক্ষিত যাত্রা', savedTrains: 'সংরক্ষিত ট্রেন', recentSearches: 'সাম্প্রতিক অনুসন্ধান', clearAll: 'সব মুছুন',
    trackAlerts: 'অ্যালার্ট চালু করুন', removeSaved: 'সরান', addSaved: 'যাত্রা সংরক্ষণ করুন', emptySaved: 'এখনো কোনো যাত্রা সংরক্ষিত নেই',
    emptySavedSub: 'যেকোনো ট্রেনে বুকমার্কে ট্যাপ করে এখানে সংরক্ষণ করুন।', language: 'ভাষা', theme: 'থিম',
    notifications: 'বিজ্ঞপ্তি', locationAccess: 'অবস্থান অনুমতি', privacy: 'গোপনীয়তা ও নিরাপত্তা', help: 'সাহায্য ও সহায়তা',
    aboutApp: 'রেলবন্ধু সম্পর্কে', logout: 'লগ আউট', alwaysAllow: 'সবসময় অনুমোদিত', denied: 'প্রত্যাখ্যাত', notAsked: 'জিজ্ঞাসা করা হয়নি',
    light: 'লাইট', dark: 'ডার্ক', system: 'সিস্টেম', bangla: 'বাংলা', english: 'English',
    trainNo: 'ট্রেন নং', category: 'ধরন', direction: 'দিক', up: 'আপ', down: 'ডাউন',
    operatingDays: 'চলাচলের দিন', platform: 'প্ল্যাটফর্ম', scheduled: 'নির্ধারিত', estimated: 'আনুমানিক', actual: 'প্রকৃত',
    delay: 'বিলম্ব', passed: 'অতিক্রান্ত', current: 'বর্তমান', upcoming: 'আসন্ন',
    searchTitle: 'ট্রেন খুঁজুন', filters: 'ফিল্টার', reset: 'রিসেট', all: 'সব',
    sameStation: 'থেকে ও যেখানে স্টেশন এক হতে পারে না।', pickStations: 'অনুগ্রহ করে দুটি স্টেশনই নির্বাচন করুন।',
    stationInfo: 'স্টেশনের তথ্য', code: 'কোড', location: 'অবস্থান', facilities: 'সুবিধা',
    noStationTrains: 'এখন এখানে কোনো ট্রেন নির্ধারিত নেই।', serviceUnavailable: 'সেবা অনুপলব্ধ',
    zoomIn: 'জুম ইন', zoomOut: 'জুম আউট', recenter: 'ট্রেনে ফিরুন', pauseLive: 'লাইভ বন্ধ করুন', resumeLive: 'লাইভ চালু করুন',
    trackingUnavailable: 'এই ট্রেনের লাইভ ট্র্যাকিং এখনো উপলব্ধ নয়।', trackingUnavailableSub: 'যাচাইকৃত অবস্থান ফিড সংযুক্ত হলেই এখানে বোতামটি দেখানো হবে।',
    onboard1T: 'রিয়েল-টাইমে ট্রেন ট্র্যাক করুন', onboard1B: 'বাংলাদেশের ট্রেনের লাইভ অবস্থান, সময়সূচি ও ETA পান।',
    onboard2T: 'প্রতিটি যাত্রা পরিকল্পনা করুন', onboard2B: 'রুট খুঁজুন, সময়সূচি দেখুন এবং প্রিয় ট্রেন সংরক্ষণ করুন।',
    onboard3T: 'আপডেট থাকুন, স্মার্ট ভ্রমণ করুন', onboard3B: 'বিলম্ব ও আগমনের স্মার্ট অ্যালার্ট — বাংলায় ও ইংরেজিতে।',
    getStarted: 'শুরু করুন', notificationsOn: 'চালু', notificationsOff: 'বন্ধ',
    confirmClear: 'সব সংরক্ষিত যাত্রা মুছে ফেলবেন?', confirmClearSub: 'এটি সব সংরক্ষিত ট্রেন ও সাম্প্রতিক অনুসন্ধান সরিয়ে দেবে। এটি পূর্বাবস্থায় ফেরানো যাবে না।',
    cancel: 'বাতিল', clear: 'মুছুন', savedToast: 'যাত্রা সংরক্ষিত হয়েছে', removedToast: 'সংরক্ষিত থেকে সরানো হয়েছে',
    routeToStation: 'স্টেশনে রুট', demoNote: 'নকশা প্রিভিউয়ের জন্য নমুনা সময়সূচি। যাচাইকৃত রেলওয়ে ডেটা নয়।',
    kmph: 'কিমি/ঘণ্টা', minAgo: 'মিনিট আগে', justNow: 'এইমাত্র', guestUser: 'রেলবন্ধু ব্যবহারকারী', guestSub: 'guest@railbondhu.app',
    searchTrainsHint: 'ট্রেনের নাম বা নম্বর দিয়ে খুঁজুন', noMatch: 'আপনার অনুসন্ধানের সাথে কোনো ট্রেন মিলছে না।',
    passedStation: 'অতিক্রান্ত', enRoute: 'চলমান', notStarted: 'শুরু হয়নি',
    admin: 'অ্যাডমিন', dashboard: 'ড্যাশবোর্ড', audit: 'অডিট লগ',
    signin: 'সাইন ইন', signup: 'সাইন আপ', signInFailed: 'সাইন ইন ব্যর্থ হয়েছে',
    /* Auth screens */
    welcome: 'স্বাগতম', welcomeBn: 'স্বাগতম', journeyStarts: 'আপনার যাত্রা শুরু হচ্ছে',
    journeyStartsBn: 'আপনার যাত্রা শুরু হচ্ছে', discoverTrains: 'ট্রেন খুঁজুন, রুট অন্বেষণ করুন এবং আপনার যাত্রার সময় সংযুক্ত থাকুন।',
    discoverTrainsBn: 'ট্রেন খুঁজুন, রুট অন্বেষণ করুন এবং আপনার যাত্রার সময় সংযুক্ত থাকুন।',
    continueGoogle: 'গুগল দিয়ে চালু করুন', signIn: 'সাইন ইন', createAccount: 'অ্যাকাউন্ট তৈরি করুন',
    continueGuest: 'অতিথি হিসাবে চালু করুন', terms: 'শর্তাবলী',
    welcomeBack: 'ফিরে আসার জন্য স্বাগতম!', signInSubtitle: 'আপনার যাত্রা চালু করতে সাইন ইন করুন।',
    email: 'ইমেইল', password: 'পাসওয়ার্ড', showPassword: 'দেখান', hidePassword: 'লুকান',
    rememberMe: 'আমাকে মনে রাখুন', forgotPassword: 'পাসওয়ার্ড ভুলে গেছেন?', signInButton: 'সাইন ইন',
    orContinueWith: 'অথবা চালু করুন', continueWithGoogle: 'গুগল দিয়ে চালু করুন',
    noAccount: 'অ্যাকাউন্ট নেই?', createAccountLink: 'অ্যাকাউন্ট তৈরি করুন',
    haveAccount: 'পূর্বে অ্যাকাউন্ট আছে?', signInLink: 'সাইন ইন করুন',
    fullName: 'পুরো নাম', emailAddress: 'ইমেইল ঠিকানা', phoneNumber: 'ফোন নম্বর',
    confirmPassword: 'পাসওয়ার্ড নিশ্চিত করুন', createAccountButton: 'অ্যাকাউন্ট তৈরি করুন',
    passwordStrength: 'পাসওয়ার্ডের শক্তি', weak: 'দুর্বল', fair: 'মাঝারি', good: 'ভালো', strong: 'শক্তিশালী',
    passwordsMustMatch: 'পাসওয়ার্ড মিলছে না', termsConsent: 'আমি শর্তাবলী ও গোপনীয়তা নীতিতে সম্মত',
    googleAuth: 'গুগল প্রমাণীকরণ', googleSignIn: 'গুগল দিয়ে সাইন ইন করুন',
    forgotPasswordTitle: 'পাসওয়ার্ড ভুলে গেছেন?', forgotPasswordSub: 'আপনার ইমেইল দিন, আমরা একটি রিসেট লিঙ্ক পাঠাব।',
    sendResetLink: 'রিসেট লিঙ্ক পাঠান', backToLogin: 'লগইন স্ক্রিনে ফিরে যান',
    verifyEmail: 'আপনার ইমেইল যাচাই করুন', verifyEmailSub: 'একটি যাচাইকরণ লিঙ্ক পাঠানো হয়েছে',
    resendVerification: 'যাচাইকরণ ইমেইল আবার পাঠান', changeEmail: 'ইমেইল পরিবর্তন করুন',
    userProfile: 'ব্যবহারকারী প্রোফাইল', editProfile: 'প্রোফাইল সম্পাদনা করুন', myTravelActivity: 'আমার ভ্রমণ কার্যক্রম',
    savedRoutes: 'সংরক্ষিত রুট', activeJourney: 'সক্রিয় যাত্রা', journeyAlerts: 'যাত্রার অ্যালার্ট',
    quickActions: 'দ্রুত কাজ', accountInformation: 'অ্যাকাউন্ট তথ্য',
    emailReadOnly: 'ইমেইল (শুধুমাত্র পাঠযোগ্য)', phoneVerification: 'ফোন যাচাইকরণ',
    preferredLanguage: 'পছন্দের ভাষা', optionalPreferences: 'ঐচ্ছিক পছন্দ',
    saveChanges: 'পরিবর্তন সংরক্ষণ করুন', removePhoto: 'ছবি সরান', uploadProgress: 'আপলোড হচ্ছে…',
    accountSecurity: 'অ্যাকাউন্ট নিরাপত্তা', changePassword: 'পাসওয়ার্ড পরিবর্তন করুন',
    verifiedEmail: 'যাচাইকৃত ইমেইল', verifiedPhone: 'যাচাইকৃত ফোন', activeSessions: 'সক্রিয় সেশন',
    privacySecurity: 'গোপনীয়তা ও নিরাপত্তা', deleteAccount: 'অ্যাকাউন্ট মুছুন',
    currentPassword: 'বর্তমান পাসওয়ার্ড', newPassword: 'নতুন পাসওয়ার্ড', confirmNewPassword: 'নতুন পাসওয়ার্ড নিশ্চিত করুন',
    updatePassword: 'পাসওয়ার্ড আপডেট করুন', deleteAccountTitle: 'অ্যাকাউন্ট মুছুন',
    deleteAccountSub: 'এটি আপনার অ্যাকাউন্ট এবং সব সংশ্লিষ্ট ডেটা স্থায়ীভাবে মুছে ফেলবে। এটি পূর্বাবস্থায় ফেরানো যাবে না।',
    confirmDelete: 'মুছে ফেলার নিশ্চিত করুন', settingsTitle: 'সেটিংস',
    themeSystem: 'সিস্টেম', themeLight: 'লাইট', themeDark: 'ডার্ক',
    notificationsLabel: 'বিজ্ঞপ্তি', locationPermission: 'অবস্থান অনুমতি',
    helpSupport: 'সাহায্য ও সহায়তা', aboutRailBondhu: 'রেলবন্ধু সম্পর্কে',
    logoutConfirm: 'আপনি কি সাইন আউট করতে চান?', logoutConfirmSub: 'আপনার অ্যাকাউন্ট এবং সংরক্ষিত ডেটা অক্ষুণ্ন থাকবে।',
    invalidCredentials: 'অবৈধ ইমেইল বা পাসওয়ার্ড।', emailRequired: 'ইমেইল প্রয়োজন।',
    invalidEmail: 'অনুগ্রহ করে একটি বৈধ ইমেইল ঠিকানা দিন।', passwordRequired: 'পাসওয়ার্ড প্রয়োজন।',
    passwordTooShort: 'পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে।', networkError: 'নেটওয়ার্ক ত্রুটি। অনুগ্রহ করে আবার চেষ্টা করুন।',
    rateLimit: 'অতিরিক্ত চেষ্টা। পরে আবার চেষ্টা করুন।', expiredSession: 'আপনার সেশন মেয়াদ শেষ হয়েছে। অনুগ্রহ করে সাইন ইন করুন।',
    accountCreatedSuccess: 'অ্যাকাউন্ট সফলভাবে তৈরি করা হয়েছে। অনুগ্রহ করে আপনার ইমেইল যাচাই করুন।',
    emailSent: 'রিসেট লিঙ্ক পাঠানো হয়েছে। অনুগ্রহ করে আপনার ইমেইল দেখুন।', emailVerified: 'ইমেইল সফলভাবে যাচাই করা হয়েছে।',
    profileUpdated: 'প্রোফাইল সফলভাবে আপডেট করা হয়েছে।', avatarUploaded: 'প্রোফাইল ছবি আপডেট করা হয়েছে।',
    passwordUpdated: 'পাসওয়ার্ড সফলভাবে আপডেট করা হয়েছে।', accountDeleted: 'অ্যাকাউন্ট সফলভাবে মুছে ফেলা হয়েছে।',
    signOut: 'সাইন আউট', emailLabel: 'ইমেইল', accountCreated: 'অ্যাকাউন্ট তৈরি করা হয়েছে',
    savedStations: 'সংরক্ষিত স্টেশন', name: 'নাম', phoneLabel: 'ফোন', editProfileTitle: 'প্রোফাইল সম্পাদনা করুন',
    loggedOutTitle: 'সাইন আউট হয়েছে', loggedOutSub: 'আপনি সফলভাবে সাইন আউট করেছেন।', backToHome: 'হোমে ফিরে যান',
    verified: 'যাচাইকৃত', myJourneys: 'আমার যাত্রা', appearance: 'চেহারা',
  },
} as const;
export type StrKey = keyof typeof STR.en;
export const bnNum = (s: string | number, lang: Lang) => {
  const str = String(s);
  if (lang === 'en') return str;
  return str.replace(/\d/g, d => '০১২৩৪৫৬৭৮৯'[Number(d)]);
};
export const fmtDate = (d: Date, lang: Lang) =>
  d.toLocaleDateString(lang === 'bn' ? 'bn-BD' : 'en-GB', { weekday: 'short', day: 'numeric', month: 'short', year: 'numeric' });
export const toISODate = (d: Date) => `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
