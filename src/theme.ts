/* ---------- Material UI Theme (RailBondhu brand, glassmorphism) ---------- */
/* Palette inspired by Berry Free + Material Minimal templates:
   primary blue #1877F2, secondary purple #8E33FF, info teal #00B8D9,
   success #22C55E, warning #FFAB00, error #FF5630. Glassmorphism surfaces
   (translucent fill + backdrop blur + hairline border) on cards, sheets,
   dialogs, app bar, bottom nav, drawer, menu, tooltip. */

import { createTheme, type Theme, type ThemeOptions } from '@mui/material/styles';

/* ---------- Palette (Berry/Minimal inspired) ---------- */
const primaryMain = '#1877F2';
const primaryLight = '#73BAFB';
const primaryDark = '#0C44AE';
const secondaryMain = '#8E33FF';
const secondaryLight = '#C684FF';
const secondaryDark = '#5119B7';
const infoMain = '#00B8D9';
const successMain = '#22C55E';
const warningMain = '#FFAB00';
const errorMain = '#FF5630';

const grey50 = '#FCFDFD';
const grey100 = '#F9FAFB';
const grey200 = '#F4F6F8';
const grey300 = '#DFE3E8';
const grey500 = '#919EAB';
const grey600 = '#637381';
const grey700 = '#454F5B';
const grey800 = '#1C252E';
const grey900 = '#141A21';

const darkPaper = '#0a2a4a';
const darkBg = '#04182e';

/* Glassmorphism surface recipe: translucent fill + blur + hairline border */
const glassLight = {
  background: 'rgba(255,255,255,.62)',
  backdropFilter: 'blur(18px) saturate(160%)',
  WebkitBackdropFilter: 'blur(18px) saturate(160%)',
  border: '1px solid rgba(255,255,255,.55)',
  boxShadow: '0 8px 32px rgba(6,42,77,.12)',
};
const glassDark = {
  background: 'rgba(10,42,74,.55)',
  backdropFilter: 'blur(18px) saturate(140%)',
  WebkitBackdropFilter: 'blur(18px) saturate(140%)',
  border: '1px solid rgba(255,255,255,.10)',
  boxShadow: '0 8px 32px rgba(0,0,0,.45)',
};

function glassOverrides(dark: boolean): ThemeOptions['components'] {
  const glass = dark ? glassDark : glassLight;
  return {
    MuiCard: {
      styleOverrides: {
        root: {
          borderRadius: 18,
          ...glass,
        },
      },
    },
    MuiPaper: {
      styleOverrides: {
        root: { backgroundImage: 'none' },
        rounded: { borderRadius: 18 },
      },
    },
    MuiDialog: {
      styleOverrides: {
        paper: { borderRadius: 24, ...glass },
      },
    },
    MuiBottomNavigation: {
      styleOverrides: {
        root: { ...glass, borderRadius: 0 },
      },
    },
    MuiAppBar: {
      styleOverrides: {
        root: { ...glass, boxShadow: 'none', borderBottom: '1px solid rgba(255,255,255,.35)' },
      },
    },
    MuiDrawer: {
      styleOverrides: {
        paper: { ...glass },
      },
    },
    MuiMenu: {
      styleOverrides: {
        paper: { ...glass, borderRadius: 16 },
      },
    },
    MuiSnackbar: {
      styleOverrides: {
        root: { zIndex: 1400 },
      },
    },
    MuiTooltip: {
      styleOverrides: {
        tooltip: { ...glass, borderRadius: 8 },
      },
    },
  };
}

const buttonOverrides = (main: string, light: string, dark: string, contrast: string) => ({
  defaultProps: { disableElevation: true },
  styleOverrides: {
    root: { borderRadius: 14, padding: '12px 20px', boxShadow: 'none', fontWeight: 700, textTransform: 'none' },
    contained: {
      background: `linear-gradient(135deg, ${main}, ${light})`,
      color: contrast,
      boxShadow: `0 8px 20px rgba(${main === '#1877F2' ? '24,119,242' : '142,51,255'}, .35)`,
      '&:hover': { background: `linear-gradient(135deg, ${dark}, ${main})`, boxShadow: `0 12px 28px rgba(${main === '#1877F2' ? '24,119,242' : '142,51,255'}, .45)` },
      '&:active': { transform: 'scale(.985)' },
    },
    containedPrimary: {
      background: `linear-gradient(135deg, ${main}, ${light})`,
      color: contrast,
      boxShadow: `0 8px 20px rgba(${main === '#1877F2' ? '24,119,242' : '142,51,255'}, .35)`,
      '&:hover': { background: `linear-gradient(135deg, ${dark}, ${main})`, boxShadow: `0 12px 28px rgba(${main === '#1877F2' ? '24,119,242' : '142,51,255'}, .45)` },
      '&:active': { transform: 'scale(.985)' },
    },
    outlined: {
      border: '1px solid rgba(0,0,0,.10)',
      color: main,
      '&:hover': { borderColor: main, backgroundColor: 'rgba(0,0,0,.03)' },
      '&:active': { transform: 'scale(.985)' },
    },
    text: {
      color: main,
      '&:hover': { backgroundColor: 'rgba(0,0,0,.04)' },
      '&:active': { transform: 'scale(.985)' },
    },
    /* Premium glass button — translucent with backdrop blur */
    glass: {
      background: 'rgba(255,255,255,.55)',
      backdropFilter: 'blur(12px) saturate(140%)',
      WebkitBackdropFilter: 'blur(12px) saturate(140%)',
      border: '1px solid rgba(255,255,255,.65)',
      color: main,
      boxShadow: '0 4px 16px rgba(0,0,0,.06)',
      '&:hover': { background: 'rgba(255,255,255,.7)', borderColor: main, boxShadow: '0 8px 24px rgba(0,0,0,.10)' },
      '&:active': { transform: 'scale(.985)' },
    },
    /* Premium danger button — red gradient */
    danger: {
      background: `linear-gradient(135deg, ${errorMain}, #e53935)`,
      color: '#ffffff',
      boxShadow: `0 8px 20px rgba(255,86,48,.35)`,
      '&:hover': { background: `linear-gradient(135deg, #e53935, ${errorMain})`, boxShadow: `0 12px 28px rgba(255,86,48,.45)` },
      '&:active': { transform: 'scale(.985)' },
    },
  },
});

export const lightTheme: Theme = createTheme({
  palette: {
    mode: 'light',
    primary: { main: primaryMain, light: primaryLight, dark: primaryDark, contrastText: '#ffffff' },
    secondary: { main: secondaryMain, light: secondaryLight, dark: secondaryDark, contrastText: '#ffffff' },
    info: { main: infoMain, contrastText: '#ffffff' },
    success: { main: successMain, contrastText: '#ffffff' },
    warning: { main: warningMain, contrastText: '#1C252E' },
    error: { main: errorMain, contrastText: '#ffffff' },
    background: { default: grey100, paper: '#ffffff' },
    text: { primary: grey800, secondary: grey600, disabled: grey500 },
    divider: grey200,
    grey: {
      50: grey50, 100: grey100, 200: grey200, 300: grey300,
      500: grey500, 600: grey600, 700: grey700, 800: grey800, 900: grey900,
    },
  },
  shape: { borderRadius: 14 },
  typography: {
    fontFamily: "'PlusJakartaSans','NotoSansBengali',system-ui,sans-serif",
    h1: { fontWeight: 800, fontSize: '2.125rem' },
    h2: { fontWeight: 800, fontSize: '1.5rem' },
    h3: { fontWeight: 700, fontSize: '1.25rem' },
    h4: { fontWeight: 700, fontSize: '1rem' },
    h5: { fontWeight: 600, fontSize: '0.875rem' },
    h6: { fontWeight: 500, fontSize: '0.75rem' },
    button: { textTransform: 'none', fontWeight: 700 },
    body1: { fontSize: '0.875rem', lineHeight: '1.334em' },
    body2: { fontSize: '0.875rem', lineHeight: '1.5em' },
  },
  components: {
    ...glassOverrides(false),
    MuiButton: buttonOverrides(primaryMain, primaryLight, primaryDark, '#ffffff'),
    MuiChip: { styleOverrides: { root: { fontWeight: 700, borderRadius: 999, backdropFilter: 'blur(8px)' } } },
    MuiTextField: { defaultProps: { size: 'small' } },
    MuiOutlinedInput: {
      styleOverrides: {
        root: { borderRadius: 12, background: 'rgba(255,255,255,.55)', backdropFilter: 'blur(10px)' },
        notchedOutline: { borderColor: 'rgba(0,0,0,.12)' },
      },
    },
    MuiTab: { styleOverrides: { root: { textTransform: 'none', fontWeight: 700 } } },
  },
});

export const darkTheme: Theme = createTheme({
  palette: {
    mode: 'dark',
    primary: { main: primaryLight, light: primaryLight, dark: primaryMain, contrastText: darkBg },
    secondary: { main: secondaryLight, light: secondaryLight, dark: secondaryMain, contrastText: darkBg },
    info: { main: '#61F3F3', contrastText: darkBg },
    success: { main: '#77ED8B', contrastText: darkBg },
    warning: { main: '#FFD666', contrastText: darkBg },
    error: { main: '#FFAC82', contrastText: darkBg },
    background: { default: darkBg, paper: darkPaper },
    text: { primary: '#eaf4ff', secondary: '#a9c4de', disabled: '#6f8dab' },
    divider: 'rgba(255,255,255,.10)',
    grey: {
      50: grey900, 100: grey800, 200: grey700, 300: grey600,
      500: grey500, 600: '#C4CDD5', 700: grey300, 800: grey200, 900: grey100,
    },
  },
  shape: { borderRadius: 14 },
  typography: {
    fontFamily: "'PlusJakartaSans','NotoSansBengali',system-ui,sans-serif",
    h1: { fontWeight: 800, fontSize: '2.125rem' },
    h2: { fontWeight: 800, fontSize: '1.5rem' },
    h3: { fontWeight: 700, fontSize: '1.25rem' },
    h4: { fontWeight: 700, fontSize: '1rem' },
    h5: { fontWeight: 600, fontSize: '0.875rem' },
    h6: { fontWeight: 500, fontSize: '0.75rem' },
    button: { textTransform: 'none', fontWeight: 700 },
    body1: { fontSize: '0.875rem', lineHeight: '1.334em' },
    body2: { fontSize: '0.875rem', lineHeight: '1.5em' },
  },
  components: {
    ...glassOverrides(true),
    MuiButton: buttonOverrides(primaryLight, primaryMain, primaryDark, darkBg),
    MuiChip: { styleOverrides: { root: { fontWeight: 700, borderRadius: 999, backdropFilter: 'blur(8px)' } } },
    MuiTextField: { defaultProps: { size: 'small' } },
    MuiOutlinedInput: {
      styleOverrides: {
        root: { borderRadius: 12, background: 'rgba(10,42,74,.55)', backdropFilter: 'blur(10px)' },
        notchedOutline: { borderColor: 'rgba(255,255,255,.12)' },
      },
    },
    MuiTab: { styleOverrides: { root: { textTransform: 'none', fontWeight: 700 } } },
  },
});
