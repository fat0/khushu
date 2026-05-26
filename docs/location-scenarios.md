# Location & Prayer Times — Behavior Scenarios

## Sources

| Source | Needs | Produces |
|--------|-------|----------|
| GPS (`Geolocator`) | Location permission + hardware | lat/lng + city name |
| City search (`LocationService.searchCity`) | Internet (geocoding API) | lat/lng + city name |
| Bundled cities (future) | Nothing — local JSON | lat/lng + city name |
| Manual lat/lng (future) | Nothing — user input | lat/lng |
| AlAdhan API | Internet + lat/lng | Prayer times + hijri date |
| `adhan-dart` (offline calc) | lat/lng only | Prayer times (no hijri) |
| Hive cache | Nothing | Cached prayer times |

---

## Scenarios

### A — First launch, internet + GPS works

1. System location permission dialog → user **allows**
2. GPS gets lat/lng → saved to `UserSettings`
3. **AlAdhan API** fetches prayer times + hijri date
4. Cached in Hive
5. Displayed

> GPS succeeded → no city dialog shown.

---

### B — First launch, internet + GPS fails (e.g., indoors)

1. System location permission dialog → user **allows**
2. GPS fails (timeout/no fix)
3. **Location dialog** shown with:
   - **[Enable GPS]** button → retries permission + GPS
   - City search field → user types city name (needs internet)
4. User picks city OR GPS succeeds → lat/lng saved
5. Continue from A3

---

### C — First launch, internet + permission denied

1. System location permission dialog → user **denies**
2. Check cached location: **none** (fresh install)
3. **Location dialog** shown (same as B3)
4. User must use city search (GPS won't work without permission)

---

### D — Subsequent launch, cache valid, permission granted

1. Permission already granted → no dialog
2. Cached location exists → skip permission request
3. **Hive cache** has today's times for this location → return immediately
4. If cache was offline-sourced: background-try API to upgrade
5. Displayed (sub-100ms)

---

### E — Subsequent launch, cache valid, permission denied

1. No permission check needed (already denied)
2. Cached location exists → silently use it
3. **Hive cache** hit → return immediately
4. AlAdhan API skipped (no permission for GPS, but cached lat/lng still valid)
5. Displayed

> App works fully offline with cached times.

---

### F — Subsequent launch, cache stale (different day/location)

1. Cached times don't match today or current location
2. **AlAdhan API** fetches fresh times
3. If API fails → **adhan-dart** calculates offline
4. New result cached

---

### G — Mid-session: internet lost

1. Connectivity listener fires
2. Current state is API-sourced → recalculate via **adhan-dart**
3. Cache updated
4. UI updates silently

---

### H — Mid-session: internet regained

1. Connectivity listener fires
2. Current state is offline-sourced → re-fetch from **AlAdhan API**
3. Cache updated
4. UI updates silently

---

### I — Airplane: fresh install, no internet, has coordinates from flight map

1. System location permission dialog → user **allows** (or denies — GPS won't work without cellular anyway)
2. GPS may or may not work (some planes have enough GPS signal)
3. If GPS works → lat/lng saved → **adhan-dart** calculates locally (no API) → cached
4. If GPS fails → **no way to input coordinates** (city search needs internet)
5. **Solution:** Bundled city database OR manual lat/lng entry

---

### J — Airplane: returning user, cached location from before flight

1. Permission already granted/denied
2. Cached lat/lng + today's prayer times in Hive → return immediately (Scenario D)
3. Connectivity listener: offline → no action
4. App works perfectly

---

## Questions to resolve

- **A3 vs A4:** Should API fetch come before or after cache check on first launch?
  - Cache check on first launch always misses → wasted step. But on subsequent launches, cache-first means instant load.
  - **Option 1 (current):** Check cache always. On miss → API → offline.
  - **Option 2:** Skip cache on fresh install (tracked by `onboardingComplete` flag). On subsequent → cache-first.
- **E2:** Silent use of cached location when permission denied — good for offline, but user might not realize why location isn't updating.
- **I4:** Is bundled city database the right solution, or is manual lat/lng entry enough?
