# Feature Inventory: TrainKothai Reference App

## Core Features Observed

### 1. Station Directory
- 80+ Bangladesh Railway stations
- Each station: ID, code, English name, Bengali name, latitude, longitude
- Source: `assets/geo/stations_v1.json`

### 2. Rail Network Map
- 20+ rail lines covering ~3,234 km
- Route polylines encoded in Google polyline format
- Source: `assets/geo/rail_lines_v1.json`
- Network overview: `assets/geo/passport_network.json`

### 3. District Boundaries
- Bangladesh administrative districts (ADM2)
- Source: `assets/geo/districts.json` (geoBoundaries BGD ADM2)

### 4. Offline Location Fallback
- Cell tower database for location when GPS unavailable
- Source: `assets/cell/cell_map.json`

### 5. Train Icons & Visual Assets
- Train class/type icons (ct_, et_, k_, e_ series — 24 variants each)
- Train status indicators
- Source: `assets/train/*.webp`

## Features to Implement in RailBondhu

| Feature | TrainKothai | RailBondhu Status | Priority |
|---------|-------------|-------------------|----------|
| Station directory (en/bn) | Yes | Partial (22 stations in data.ts) | High |
| Rail line route visualization | Yes (polyline) | Partial (Leaflet map exists) | High |
| Live train tracking | Yes | Partial (simulated) | High |
| Train search | Yes | Yes (SearchScreen) | Medium |
| Train details | Yes | Yes (TrainDetailsScreen) | Medium |
| Station details | Yes | Yes (StationScreen) | Medium |
| Saved journeys | Unknown | Yes (SavedScreen) | Medium |
| Settings/themes | Unknown | Yes (SettingsScreen) | Medium |
| Offline cell tower fallback | Yes | No | Low |
| Bengali i18n | Yes | Yes (STR in data.ts) | High |
| Dark/light theme | Unknown | Yes | Medium |

## Data Model Comparison

### TrainKothai Station
```json
{ "id": 1, "c": "DA", "en": "Dhaka", "bn": "ঢাকা", "lat": 23.73518, "lng": 90.42605 }
```

### RailBondhu Station (src/data.ts)
```typescript
{ id: 'dhaka', en: 'Dhaka', bn: 'ঢাকা', code: 'DHA', lat: 23.7279, lng: 90.3938, district: 'Dhaka' }
```

### TrainKothai Rail Line
```json
{ "id": 1, "p": "encoded_polyline", "km": 321.108 }
```

### RailBondhu Route (needed)
- Add `routes` array with polyline-encoded paths between station pairs
- Decode polylines for Leaflet `Polyline` rendering in `src/LiveMap.tsx`

## Recommendations
1. Import TrainKothai's station data (80+ stations) into RailBondhu's Supabase `stations` table
2. Decode rail line polylines and store as route geometries for map rendering
3. Use cell tower data as offline location fallback in LiveMap
4. Cross-reference station codes between both apps for data consistency