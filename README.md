# Wayra

**Wayra** è una mappa intelligente per Android (e iOS in futuro) costruita con Flutter. Esplora luoghi attorno a te su OpenStreetMap, cerca indirizzi, salva preferiti e ottieni indicazioni stradali.

## Funzionalità

- Mappa interattiva OpenStreetMap con posizione utente
- Caricamento automatico POI nella bounding box visibile (senza selezione categoria obbligatoria)
- Clustering marker, debounce, cache e annullamento richieste
- Ricerca luoghi/indirizzi via Nominatim
- Filtri per categoria
- Preferiti e segnalazioni via Supabase
- Navigazione esterna (Google Maps, Waze, app di sistema)
- Dark mode, italiano, accessibilità
- Offline parziale tramite cache locale

## Requisiti

- Flutter SDK stabile (3.11+)
- Android SDK per build APK
- Account Supabase Free (opzionale per sync cloud)

## Configurazione

1. Clona il repository e installa le dipendenze:

```bash
flutter pub get
```

2. Copia le variabili d'ambiente:

```bash
cp .env.example .env
```

3. Configura `.env`:

| Variabile | Descrizione |
|-----------|-------------|
| `MAP_TILE_URL` | URL template tile OSM |
| `MAP_TILE_URL_DARK` | Tile per tema scuro |
| `OVERPASS_API_URL` | Endpoint Overpass API |
| `NOMINATIM_API_URL` | Endpoint Nominatim |
| `NOMINATIM_USER_AGENT` | User-Agent obbligatorio per Nominatim |
| `SUPABASE_URL` | URL progetto Supabase |
| `SUPABASE_ANON_KEY` | Chiave anon/public Supabase |
| `POI_CACHE_TTL_MINUTES` | TTL cache POI locale |
| `MAP_DEBOUNCE_MS` | Debounce spostamento mappa (ms) |

In alternativa usa `--dart-define`:

```bash
flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJ...
```

4. Supabase: esegui `supabase/schema.sql` nel SQL Editor.

5. Abilita **Anonymous Sign-In** in Supabase Auth se vuoi sync senza registrazione.

## Avvio

```bash
flutter run
```

## Build APK release

```bash
flutter build apk --release
```

L'APK sarà in `build/app/outputs/flutter-apk/app-release.apk`.

Per split per ABI:

```bash
flutter build apk --split-per-abi --release
```

## Architettura

```
lib/
├── app/           # App shell, router
├── core/          # Config, network, widgets, l10n
├── features/      # map, places, search, favorites, profile, reports
├── services/      # location, navigation, cache, supabase
└── theme/         # Design system
```

Clean Architecture semplificata: data → domain → presentation con Riverpod.

## Limiti servizi gratuiti

| Servizio | Limite | Note |
|----------|--------|------|
| Overpass API | ~2 req/s, fair use | Debounce 600ms, cache, cooldown 30s |
| Nominatim | 1 req/s | User-Agent obbligatorio, cache locale |
| OSM Tiles | Fair use | Non usare in produzione ad alto traffico senza tile server dedicato |
| Supabase Free | 500MB DB, 50K MAU | Sufficiente per MVP |

Per produzione: considera tile server proprio (MapTiler free tier, self-hosted), backend proxy per Overpass/Nominatim, Supabase Edge Functions per `place_cache`.

## Test

```bash
flutter test
```

## iOS (futuro)

Il progetto include la piattaforma iOS. Aggiungi in `ios/Runner/Info.plist`:

- `NSLocationWhenInUseUsageDescription`
- `NSLocationAlwaysUsageDescription` (se necessario)

## Licenza

Progetto dimostrativo. OpenStreetMap © contributors, ODbL.
