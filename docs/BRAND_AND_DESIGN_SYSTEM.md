# Brand and Design System: RailBondhu

## Brand Identity

- **Product:** RailBondhu
- **Bangla name:** রেলবন্ধু
- **Tagline:** Your Train. Your Journey. Live.
- **Pronunciation:** Rail-Bon-dhu (রেল-বন্ধু)

## Visual Direction: "Modern Railway Intelligence"

Premium, calm, trustworthy, contemporary. Map-led when tracking, information-rich but scannable. Locally relevant with excellent Bangla typography.

## Color Tokens

### Light Theme

| Token | Value | Usage |
|-------|-------|-------|
| `--bg` | `#ffffff` | Page background |
| `--surface` | `#f8fafc` | Card surfaces |
| `--text` | `#0f172a` | Primary text |
| `--text2` | `#475569` | Secondary text |
| `--text3` | `#94a3b8` | Muted text |
| `--navy` | `#0a3a66` | Primary brand |
| `--teal` | `#00bfa6` | Accent / active |
| `--blue` | `#2196f3` | Information |
| `--green` | `#16b364` | Success / on-time |
| `--amber` | `#ffb300` | Warning / delay |
| `--red` | `#e53935` | Error / critical |
| `--border` | `#e2e8f0` | Borders |
| `--shadow-lg` | `0 20px 40px rgba(0,0,0,0.1)` | Elevated shadows |

### Dark Theme

| Token | Value | Usage |
|-------|-------|-------|
| `--bg` | `#062a4d` | Deep navy background |
| `--surface` | `#0a3a66` | Card surfaces |
| `--text` | `#ffffff` | Primary text |
| `--text2` | `#bcd6ee` | Secondary text |
| `--text3` | `#6f8dab` | Muted text |
| `--navy` | `#0a3a66` | Primary brand |
| `--teal` | `#00d2b8` | Accent / active |
| `--blue` | `#4da6ff` | Information |
| `--green` | `#2ecc71` | Success / on-time |
| `--amber` | `#ffb300` | Warning / delay |
| `--red` | `#ff5252` | Error / critical |
| `--border` | `#1e4a7a` | Borders |
| `--shadow-lg` | `0 20px 40px rgba(0,0,0,0.4)` | Elevated shadows |

## Typography

| Token | Family | Weight | Size | Usage |
|-------|--------|--------|------|-------|
| `--font-heading` | Poppins | 700–800 | 17–34px | Page titles, headings |
| `--font-body` | Inter | 400–600 | 12–16px | Body text, metadata |
| `--font-bn` | Noto Sans Bengali | 400–700 | 12–26px | Bengali text |

## Spacing Scale

| Token | Value | Usage |
|-------|-------|-------|
| `--space-1` | 4px | Tight spacing |
| `--space-2` | 8px | Component padding |
| `--space-3` | 12px | Section gaps |
| `--space-4` | 16px | Card padding |
| `--space-5` | 20px | Section padding |
| `--space-6` | 26px | Major section gaps |

## Border Radius

| Token | Value | Usage |
|-------|-------|-------|
| `--radius-sm` | 8px | Small elements |
| `--radius-md` | 16px | Cards |
| `--radius-lg` | 22px | Large cards |
| `--radius-full` | 9999px | Pills, avatars |

## Elevation / Shadows

| Token | Value | Usage |
|-------|-------|-------|
| `--shadow-sm` | `0 2px 8px rgba(0,0,0,0.08)` | Buttons, chips |
| `--shadow-md` | `0 8px 24px rgba(0,0,0,0.1)` | Cards |
| `--shadow-lg` | `0 20px 40px rgba(0,0,0,0.1)` | Hero sections, modals |

## Motion

| Token | Value | Usage |
|-------|-------|-------|
| `--duration-fast` | 150ms | Button presses, toggles |
| `--duration-base` | 250ms | Screen transitions |
| `--duration-slow` | 400ms | Modal open/close |
| `--ease-standard` | `cubic-bezier(0.4, 0, 0.2, 1)` | Standard easing |

## Touch Targets

- Minimum: 44px × 44px
- Recommended: 48px × 48px

## Icon Family

- **lucide-react** — consistent stroke weight, outlined style
- No emoji used as production icons

## Component States

Every component has: default, hover, active, disabled, loading, success, error

## Reduced Motion

Respects `prefers-reduced-motion` — disables non-essential animations.

## Known Limitations

1. Design tokens are CSS variables in `src/index.css` — not exported to a design tool
2. No Figma/Sketch design file exists
3. Component variants not documented in Storybook
4. No automated visual regression testing
