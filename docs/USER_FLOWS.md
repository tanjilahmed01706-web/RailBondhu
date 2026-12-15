# User Flows: RailBondhu

## 1. Onboarding Flow
1. User opens app → SplashScreen (3s)
2. OnboardingScreen: language selection (en/bn), theme preference, notifications
3. User completes onboarding → HomeScreen

## 2. Home Screen Flow
1. HomeScreen displays popular routes and nearby trains
2. User taps a route card → SearchScreen with pre-filled origin/destination
3. User taps "Live Map" → LiveMap with train markers
4. User taps "Saved" → SavedScreen with bookmarked journeys

## 3. Train Search Flow
1. SearchScreen: enter origin station, destination station, date
2. Results: list of matching trains with status, departure/arrival times
3. User taps a train → TrainDetailsScreen
4. TrainDetailsScreen: full route, stops, live position, seat availability

## 4. Train Details Flow
1. TrainDetailsScreen shows:
   - Train number, name (en/bn), category
   - Origin → destination with times
   - Intermediate stops with platforms
   - Live position (speed, next station, ETA, confidence)
   - Delay status
2. User taps "Save Journey" → saved to SavedScreen
3. User taps "Share" → share train info

## 5. Station Screen Flow
1. StationScreen: station name (en/bn), code, district
2. List of trains departing/arriving at this station
3. User taps a train → TrainDetailsScreen

## 6. Live Map Flow
1. LiveMap: Leaflet map with Bangladesh rail network
2. Train markers with heading rotation
3. User taps a marker → bottom sheet with live status
4. User taps "Recenter" → center on user location
5. User taps "Zoom" → adjust map zoom

## 7. Saved Journeys Flow
1. SavedScreen: list of user's saved trains/routes
2. User taps a saved journey → TrainDetailsScreen or SearchScreen
3. User toggles alert → enable/disable notifications
4. User swipes to delete → remove from saved

## 8. Settings Flow
1. SettingsScreen: theme (system/light/dark), language (en/bn), notifications
2. User changes theme → immediate UI update
3. User changes language → all text switches to en/bn

## 9. Admin Flow (Stage 4)
1. Admin logs in → AdminDashboard
2. View all trains, stations, live positions
3. Edit train status, delay minutes
4. Audit log: view all admin actions
5. CRUD operations on stations, trains, stops

## 10. Splash → Navigation Flow
```
SplashScreen → OnboardingScreen → HomeScreen
                                    ↓
                              SearchScreen ↔ TrainDetailsScreen
                                    ↓
                              StationScreen ↔ SavedScreen
                                    ↓
                              SettingsScreen ↔ LiveMap
```

## Navigation State (src/main.tsx)
- `splash` → `onboarding` → `home` → `search` → `details` → `station` → `saved` → `settings` → `map`
- Toast system for notifications
- localStorage persistence for theme, language, saved journeys