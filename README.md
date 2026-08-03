# Serialization Backend

Node.js + Express server that simulates a real-time GPS data stream and returns
mock fixes in either **JSON** or **Protocol Buffers**. Designed to feed the
Flutter benchmark app in `../serialization`.

The proto schema (`protos/gps.proto`) is a copy of the one used by the client,
so the two sides stay wire-compatible.

## Install & run

```bash
cd serialization_backend
npm install
npm start          # starts on http://localhost:3000 (or the next free port)
npm run dev        # same, with nodemon
```

`npm start` binds to `PORT` (default `3000`). If that port is already in use, the
server automatically tries the next one (3001, 3002, ...) up to 20 attempts and
logs the port it actually bound to. Set `PORT` to change the starting point:

```powershell
$env:PORT=4000; npm start   # PowerShell (Windows)
```

```bash
PORT=4000 npm start         # bash / zsh (macOS, Linux, WSL)
```

## Format negotiation

Every data endpoint accepts either of these — query wins over header:

| Method  | JSON                          | Protocol Buffers                      |
| ------- | ----------------------------- | ------------------------------------- |
| Query   | `?format=json`                | `?format=protobuf` (or `proto`, `pb`) |
| Header  | `Accept: application/json`    | `Accept: application/x-protobuf`      |

Responses include diagnostic headers:

- `X-Payload-Format` — `json`, `protobuf`, `sse-json`, or `protobuf-stream`
- `X-Payload-Bytes`  — encoded payload size in bytes (useful for benchmarks)

## Endpoints

All data endpoints (`/gps`, `/gps/batch`, `/gps/stream`) support **both JSON
and Protobuf** via the negotiation rules above. `/`, `/health`, and
`/gps/session/:id/reset` are **JSON-only** (they carry no serialized domain
payload). Every non-stream response includes the diagnostic headers
`X-Payload-Format` and `X-Payload-Bytes`.

### `GET /`

Service landing page — self-describes the available endpoints.

**Query params:** none.

**Request**

```bash
curl -s http://localhost:3000/
```

**Response — JSON** (`Content-Type: application/json; charset=utf-8`)

```json
{
  "name": "serialization-backend",
  "description": "Mock real-time GPS stream. Negotiate format with ?format=protobuf|json or Accept header.",
  "endpoints": [
    "GET  /health",
    "GET  /gps?format=json|protobuf&sessionId=...",
    "GET  /gps/batch?count=50&intervalMs=100&sessionId=...&format=json|protobuf",
    "GET  /gps/stream?intervalMs=500&sessionId=...&format=json|protobuf",
    "POST /gps/session/:id/reset"
  ]
}
```

---

### `GET /health`

Liveness probe.

**Query params:** none.

**Request**

```bash
curl -s http://localhost:3000/health
```

**Response — JSON** (`Content-Type: application/json; charset=utf-8`)

```json
{ "status": "ok", "uptime_s": 42.318 }
```

Field types: `status: string`, `uptime_s: number` (seconds since server start).

---

### `GET /gps`

Returns one freshly-generated `GpsPoint`. Successive calls with the same
`sessionId` continue a smooth trace instead of jumping around.

**Query params**

| Name        | Type   | Default     | Description                                                                 |
| ----------- | ------ | ----------- | --------------------------------------------------------------------------- |
| `sessionId` | string | `"default"` | Session key. Same key = continuous trace across requests.                   |
| `format`    | enum   | `json`      | `json`, `protobuf` (aliases: `proto`, `pb`). Query wins over `Accept` header. |

**Request examples**

```bash
curl -s "http://localhost:3000/gps?sessionId=demo"                                   # JSON
curl -s "http://localhost:3000/gps?sessionId=demo&format=protobuf" -o point.pb        # Protobuf via query
curl -s -H "Accept: application/x-protobuf" http://localhost:3000/gps -o point.pb     # Protobuf via header
```

**Response — JSON** (`Content-Type: application/json; charset=utf-8`)

Headers: `X-Payload-Format: json`, `X-Payload-Bytes: <n>`.

```json
{
  "latitude": 37.7754123,
  "longitude": -122.4188731,
  "altitude": 42.17,
  "accuracy": 4.32,
  "speed": 6.81,
  "bearing": 127.4,
  "timestamp_ms": 1753553012457
}
```

**Response — Protobuf** (`Content-Type: application/x-protobuf`)

Headers: `X-Payload-Format: protobuf`, `X-Payload-Bytes: <n>`.

Body: raw binary encoding of the `gps.GpsPoint` message (see [Data model](#data-model)). Decoded fields:

| Field          | Proto type | Description                                    |
| -------------- | ---------- | ---------------------------------------------- |
| `latitude`     | `double`   | Degrees north.                                 |
| `longitude`    | `double`   | Degrees east.                                  |
| `altitude`     | `double`   | Meters above sea level.                        |
| `accuracy`     | `double`   | Horizontal accuracy in meters.                 |
| `speed`        | `double`   | Meters per second.                             |
| `bearing`      | `double`   | Degrees clockwise from north (0–360).          |
| `timestamp_ms` | `int64`    | Wall-clock milliseconds since Unix epoch.      |

---

### `GET /gps/batch`

Returns a `GpsTrack` containing N simulated fixes. **Deterministic:** the same
`sessionId` + `count` + `intervalMs` always produce the identical point list
(stable across requests and process restarts), so JSON vs Protobuf benchmarks
compare the same underlying payload.

**Query params**

| Name         | Type   | Default        | Description                                                                                     |
| ------------ | ------ | -------------- | ----------------------------------------------------------------------------------------------- |
| `count`      | int    | `50`           | Number of points to generate. Clamped to `1..5000`.                                             |
| `intervalMs` | int    | `100`          | Simulated cadence between points, in ms. Minimum `1`.                                           |
| `sessionId`  | string | `"default"`    | Seed key for the deterministic track (same key + count + interval → same points).               |
| `deviceId`   | string | `"mock-device"`| Echoed back as `device_id` in the response.                                                     |
| `format`     | enum   | `json`         | `json`, `protobuf` (aliases: `proto`, `pb`).                                                    |

**Request examples**

```bash
curl -s "http://localhost:3000/gps/batch?count=500&intervalMs=100"                    # JSON
curl -s "http://localhost:3000/gps/batch?count=500&format=protobuf" -o track.pb       # Protobuf
```

**Response — JSON** (`Content-Type: application/json; charset=utf-8`)

Headers: `X-Payload-Format: json`, `X-Payload-Bytes: <n>`.

```json
{
  "points": [
    { "latitude": 37.7754, "longitude": -122.4189, "altitude": 42.1, "accuracy": 3.8, "speed": 6.8, "bearing": 127.4, "timestamp_ms": 1753553012457 },
    { "latitude": 37.7755, "longitude": -122.4190, "altitude": 42.3, "accuracy": 4.1, "speed": 6.9, "bearing": 128.1, "timestamp_ms": 1753553012557 }
  ],
  "device_id": "mock-device",
  "session_id": "default"
}
```

**Response — Protobuf** (`Content-Type: application/x-protobuf`)

Headers: `X-Payload-Format: protobuf`, `X-Payload-Bytes: <n>`.

Body: raw binary encoding of the `gps.GpsTrack` message. Decoded fields:

| Field        | Proto type          | Description                                          |
| ------------ | ------------------- | ---------------------------------------------------- |
| `points`     | `repeated GpsPoint` | Ordered list of fixes (same schema as `GET /gps`).   |
| `device_id`  | `string`            | Value of the `deviceId` query param.                 |
| `session_id` | `string`            | Value of the `sessionId` query param.                |

---

### `GET /gps/stream`

Real-time push stream. Emits one fix immediately, then one every `intervalMs`
until the client disconnects. **The response headers differ per format.**

**Query params**

| Name         | Type   | Default     | Description                                                       |
| ------------ | ------ | ----------- | ----------------------------------------------------------------- |
| `intervalMs` | int    | `500`       | Emission cadence, in ms. Minimum `20`.                            |
| `sessionId`  | string | `"default"` | Session key for continuity across the stream.                     |
| `format`     | enum   | `json`      | `json` (Server-Sent Events) or `protobuf` (length-delimited).     |

**Request examples**

```bash
curl -N "http://localhost:3000/gps/stream?intervalMs=250"                             # SSE (JSON)
curl -N "http://localhost:3000/gps/stream?intervalMs=250&format=protobuf" -o stream.bin # Binary (Protobuf)
```

**Response — JSON (Server-Sent Events)**

Headers: `Content-Type: text/event-stream`, `X-Payload-Format: sse-json`,
`Cache-Control: no-cache`, `Connection: keep-alive`.

Each event on the wire looks like:

```
event: gps
data: {"latitude":37.7754,"longitude":-122.4189,"altitude":42.1,"accuracy":3.8,"speed":6.8,"bearing":127.4,"timestamp_ms":1753553012457}

```

The `data:` payload is a single `GpsPoint` (same schema as `GET /gps`).

**Response — Protobuf (length-delimited binary)**

Headers: `Content-Type: application/x-protobuf`, `X-Payload-Format: protobuf-stream`,
`Cache-Control: no-cache`, `Connection: keep-alive`.

Wire format, repeated indefinitely:

```
[ 4-byte big-endian uint32: N ][ N bytes: encoded GpsPoint ]
[ 4-byte big-endian uint32: N ][ N bytes: encoded GpsPoint ]
...
```

Client loop: read 4 bytes → interpret as `N` → read `N` bytes → decode as `gps.GpsPoint` → repeat.

---

### `POST /gps/session/:id/reset`

Drops the cached state for a session so the next fix for that `id` starts from
a fresh anchor.

**Path params**

| Name | Type   | Description                                       |
| ---- | ------ | ------------------------------------------------- |
| `id` | string | The `sessionId` to reset (matches the query param used elsewhere). |

**Request body:** none.

**Request**

```bash
curl -X POST http://localhost:3000/gps/session/default/reset
```

**Response — JSON** (`Content-Type: application/json; charset=utf-8`)

```json
{ "ok": true, "sessionId": "default" }
```

Field types: `ok: boolean`, `sessionId: string` (echoed from the path).

## Data model

Same as `../serialization/protos/gps.proto`:

```proto
message GpsPoint {
  double latitude = 1;
  double longitude = 2;
  double altitude = 3;
  double accuracy = 4;
  double speed = 5;
  double bearing = 6;
  int64  timestamp_ms = 7;
}

message GpsTrack {
  repeated GpsPoint points = 1;
  string device_id = 2;
  string session_id = 3;
}
```

`timestamp_ms` is anchored to wall-clock (`Date.now()`) and uses `process.hrtime`
internally to preserve sub-millisecond spacing between consecutive fixes.
