# Reference App Research: TrainKothai (বাংলাদেশ রেল ট্রেইন ট্র্যাকার)

## Source
- **App**: TrainKothai - BD Train Tracker v1.6.5
- **Package**: `com.theflutterway.trainkothai`
- **XAPK**: `TrainKothai+-+BD+Train+Tracker_1.6.5_APKPure (1).xapk`
- **SHA256**: `6d7e8799ef77d4e0d64695d6956c105606e4f2468fe4df607c8917e5bf94bbb9`
- **Framework**: Flutter (Shorebird, app_id: `195e07b7-4155-462e-b2a3-72704b095e4a`)
- **Analysis method**: REA static analysis on extracted APK (no native `.so` libraries — Dart code in `classes.dex`)

## Extracted Data Assets

### Stations (`assets/geo/stations_v1.json`)
- Version: 1
- Format: `{ id, c (code), en, bn, lat, lng }`
- Sample stations:
  - id=1, code=DA, en=Dhaka, bn=ঢাকা, lat=23.73518, lng=90.42605
  - id=2, code=DAZ, en=Dhaka Airport, bn=বিমানবন্দর, lat=23.8519, lng=90.40813
  - id=3, code=DNC, en=Dhaka Cantonment, bn=ঢাকা ক্যান্টনমেন্ট, lat=23.81733, lng=90.4111
  - id=5, code=JBP, en=Joydebpur Jn, bn=জয়দেবপুর জং, lat=23.99825, lng=90.42078
  - id=10, code=MYN, en=Mymensingh Jn, bn=ময়মনসিংহ জং, lat=24.75359, lng=90.41044
  - id=27, code=AKG, en=Akhaura, bn=আখাউড়া, lat=23.86921, lng=91.20566
  - id=40, code=CTG, en=Chittagong, bn=চট্টগ্রাম, lat=21.42943, lng=92.01409
  - id=75, code=RAJ, en=Rajshahi, bn=রাজশাহী, lat=26.04076, lng=88.42663
  - id=77, code=KHL, en=Khulna, bn=খুলনা, lat=26.32659, lng=88.53575

### Rail Lines (`assets/geo/rail_lines_v1.json`)
- Version: 2
- Format: `{ id, p (encoded polyline), km (distance) }`
- 20+ rail lines with encoded polylines (Google polyline format)
- Line 1: Dhaka → Chittagong corridor, 321.1 km
- Line 2: Dhaka → Sylhet corridor, 468.2 km
- Line 3: Dhaka → Rajshahi corridor, 295.5 km
- Line 4: Dhaka → Khulna corridor, 377.9 km
- Line 5-20: Additional inter-district routes
- Total network: ~3,234 km (from passport_network.json)

### Districts (`assets/geo/districts.json`)
- Source: geoBoundaries BGD ADM2 (Bangladesh Bureau of Statistics, OCHA ROAP)
- License: CC BY 3.0 IGO
- Bbox: [88.00863, 20.74651, 92.68026, 26.63326]
- Simplified district boundaries for Bangladesh

### Cell Tower Map (`assets/cell/cell_map.json`)
- Version: 20261028
- Format: `[mcc, mnc, cell_id, lat_e7, lng_e7, ...]`
- Used for offline location fallback when GPS unavailable

### Passport Network (`assets/geo/passport_network.json`)
- Version: 1
- rail_lines_version: 2
- network_km: 3234.0
- Station coordinate map: `{ station_id: [lat, lng] }`

### Assets
- `assets/train/train.webp` — Train icon
- `assets/train/ct_*.webp` through `et_*.webp` — Train class/type icons (24 each)
- `assets/train/k_*.webp` through `e_*.webp` — Additional train status icons
- `assets/icons/`, `assets/logo/`, `assets/fonts/` — UI assets

## Key Architectural Observations for RailBondhu

1. **Station data model**: id + code + en/bn names + lat/lng — matches RailBondhu's `Station` interface
2. **Rail line encoding**: Google polyline format for route visualization — directly applicable to Leaflet map in RailBondhu
3. **Network scale**: ~3,234 km total, 20+ rail lines, 80+ stations
4. **Flutter/Shorebird**: Cross-platform framework — RailBondhu uses React + Vite for web
5. **No native libraries**: Pure Dart/Flutter — no JNI or native code to reverse-engineer
6. **Cell tower fallback**: Offline location via cell tower database — useful for RailBondhu offline mode

## Relevance to RailBondhu
- Station names/codes/coordinates can be cross-referenced with RailBondhu's `STATIONS` in `src/data.ts`
- Rail line polylines can be decoded for Leaflet route rendering in `src/LiveMap.tsx`
- Bengali station names match RailBondhu's i18n (en/bn) structure
- Network topology (3,234 km, 20 lines) informs the scale of live position tracking needed