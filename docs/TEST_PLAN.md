# Test Plan: RailBondhu

## Testing Layers

| Layer | Status | Description |
|-------|--------|-------------|
| Unit tests | Not implemented | Domain logic, calculations |
| API/DB integration | Not implemented | Supabase query tests |
| Migration tests | Not implemented | Schema migration validation |
| Component tests | Not implemented | React component rendering |
| E2E tests | Not implemented | Key passenger journeys |
| Permission tests | Not implemented | Location, notification states |
| GPS validation | Not implemented | Route matching, report validation |
| Real-time tests | Not implemented | Reconnect, stale data |
| Admin permission tests | Not implemented | Role-based access |
| Offline tests | Not implemented | Poor network behavior |
| Performance tests | Not implemented | Map rendering, endpoint latency |
| Security tests | Not implemented | Auth, authorization, input validation |

## Essential Test Scenarios

| # | Scenario | Status | Result |
|---|----------|--------|--------|
| 1 | Search a train by name and number | Not executed | — |
| 2 | Search a station in Bangla and English | Not executed | — |
| 3 | Open a train's complete route | Not executed | — |
| 4 | View a train when live reports exist | Not executed | — |
| 5 | View a train when no live reports exist | Not executed | — |
| 6 | See a stale tracking state | Not executed | — |
| 7 | Grant and deny location permission | Not executed | — |
| 8 | Start and stop voluntary tracking | Not executed | — |
| 9 | Lose and regain network connectivity | Not executed | — |
| 10 | Receive duplicate/inaccurate/delayed/suspicious GPS reports | Not executed | — |
| 11 | Reconnect to real-time channel | Not executed | — |
| 12 | Verify passenger cannot see another's raw location | Not executed | — |
| 13 | Verify admin permissions for each role | Not executed | — |
| 14 | Import, validate, publish, roll back timetable data | Not executed | — |

## Test Environment

- Browser: Chrome (desktop), Android WebView (mobile)
- Supabase: Remote project `wphpwrmonefzixozpppq`
- No test database configured
- No CI/CD pipeline

## Known Limitations

1. No test framework installed (no Jest, Vitest, Playwright, Cypress)
2. No test database
3. No E2E test setup
4. No test data fixtures
