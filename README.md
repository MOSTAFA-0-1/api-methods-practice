# GPS Serialization Lab (`serialization_app`)

Flutter benchmark utility that compares **JSON** vs **Protocol Buffers** for a single GPS batch fetch (`GET /gps/batch`). Each data screen loads once on open, shows the track on a map, and reports response time and payload size.

## Project Overview

Mobile clients often trade readability (JSON) for wire efficiency (Protobuf). This app measures that trade-off on real GPS track payloads:

| Screen | Wire format | Decode path |
|--------|-------------|-------------|
| JSON Data | `application/json` | `GpsTrackJsonModel` / `GpsPointJsonModel` |
| Protobuf Data | `application/x-protobuf` | Generated `GpsTrack.fromBuffer(bytes)` |

Default request: `count=500`, `intervalMs=100`, `sessionId=default`, `deviceId=mock-device`.

Backend base URL is configured in `lib/core/network/endpoints.dart`.

## Architecture Flow

Feature-based clean architecture with a single concrete repository (no abstract/`_impl` split):

```
lib/
  core/                          # Shared across features
    network/
      api_handler.dart           # HTTP client, headers, status checks
      endpoints.dart             # Base URL + path strings
    protobuf_generated/          # protoc output (GpsPoint, GpsTrack)
  features/
    home/
      screens/
        splash_screen.dart
        home_screen.dart
    gps_points/
      data/
        models/                  # JSON-only models
        datasources/             # JSON + Protobuf HTTP calls
        repositories/            # GpsRepository (concrete)
      presentation/
        controllers/             # Provider ChangeNotifiers
        screens/
        widgets/
  main.dart
```

**Separation rules**

- `core/` holds only shared HTTP + generated protobuf classes.
- GPS-specific models, networking, repositories, UI, and providers live under `features/gps_points/`.
- Splash / home live under `features/home/`.
- No parsing in UI widgets. JSON and Protobuf never share the same model file.
- Home ↔ data screens use `Navigator.pushReplacement()` so the previous route is disposed (cleaner DevTools memory isolation).

**Data flow**

```
Splash → Home
           ├─ pushReplacement → JsonDataScreen
           │                      JsonScreenProvider.load()
           │                        → GpsRepository.fetchJsonTrack()
           │                          → GpsRemoteDataSource.fetchJsonBatch()
           │                            → ApiHandler → /gps/batch?format=json
           └─ pushReplacement → ProtobufDataScreen
                                  ProtobufScreenProvider.load()
                                    → GpsRepository.fetchProtobufTrack()
                                      → GpsRemoteDataSource.fetchProtobufBatch()
                                        → ApiHandler → /gps/batch?format=protobuf
                                        → GpsTrack.fromBuffer(bodyBytes)
```

Providers wrap request + parse in a `Stopwatch` and expose `responseTimeMs`, `payloadBytes`, and map points.

## Getting Started

```bash
cd serialization_app
flutter pub get
flutter run
```

Profile mode (recommended for benchmarks):

```bash
flutter run --profile
```

### Android cleartext / network

The deployed backend uses HTTPS. OpenStreetMap tiles also use HTTPS. No cleartext config is required for the default URL.

## Protobuf Setup Instructions

Generated files are already committed under `lib/core/protobuf_generated/`. Regenerate them when `protos/gps.proto` changes.

### 1. Install `protoc`

- Windows: [protobuf releases](https://github.com/protocolbuffers/protobuf/releases) or `choco install protoc`
- macOS: `brew install protobuf`
- Linux: `apt install protobuf-compiler` (or equivalent)

Verify: `protoc --version`

### 2. Activate the Dart plugin

```bash
dart pub global activate protoc_plugin
```

Ensure `protoc-gen-dart` is on your `PATH` (usually `$HOME/.pub-cache/bin` or `%LOCALAPPDATA%\Pub\Cache\bin`).

### 3. Regenerate

From `serialization_app/`:

```bash
protoc --dart_out=lib/core/protobuf_generated -Iprotos protos/gps.proto
```

This produces:

- `gps.pb.dart` — `GpsPoint`, `GpsTrack` (use `GpsTrack.fromBuffer`)
- `gps.pbenum.dart`
- `gps.pbjson.dart`

Runtime dependency: `protobuf` (+ `fixnum` for `int64` fields). Dev dependency: `protoc_plugin`.

## Profiling Benchmarks Guide

Goal: isolate CPU and memory per format (JSON screen vs Protobuf screen).

1. Run in **profile** mode: `flutter run --profile`
2. Open **Flutter DevTools** from the IDE or `dart devtools`
3. From Home, open **only one** data screen (JSON or Protobuf)
4. Because navigation uses `pushReplacement`, Home is disposed — the heap should reflect mainly that format’s screen + parsed track
5. In DevTools:
   - **CPU Profiler** — record while the screen opens (covers HTTP + parse + first frame)
   - **Memory** — take a snapshot after load; compare JSON vs Protobuf sessions separately
6. Note on-screen metrics:
   - **Response Time** — `Stopwatch` around repository fetch (network + client parse)
   - **Payload Size** — response body bytes (or `X-Payload-Bytes` when present)
7. Return to Home with the back button (`pushReplacement` again), then open the other format and repeat

Tips:

- Prefer a physical device or release/profile builds over debug for timing.
- Keep `count` consistent (default `500`) when comparing formats.
- Tile loading (OpenStreetMap) adds map network/CPU noise; focus snapshots after the map settles if comparing decode cost alone.

## Key Files

| File | Role |
|------|------|
| `lib/core/network/endpoints.dart` | Base URL + `/gps/batch` |
| `lib/core/network/api_handler.dart` | Shared HTTP client |
| `lib/features/gps_points/data/repositories/gps_repository.dart` | Concrete repository |
| `lib/core/protobuf_generated/gps.pb.dart` | `GpsTrack.fromBuffer` |
| `protos/gps.proto` | Source schema for codegen |

## License

Private project — not published to pub.dev.
