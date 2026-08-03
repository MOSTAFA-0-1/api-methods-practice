"use strict";

const path = require("path");
const express = require("express");
const cors = require("cors");
const morgan = require("morgan");
const protobuf = require("protobufjs");

const { nextPoint, nextBatch, resetSession } = require("./gpsGenerator");

const PORT = Number(process.env.PORT) || 3000;
const PROTO_PATH = path.join(__dirname, "..", "protos", "gps.proto");
const PROTOBUF_MIME = "application/x-protobuf";

async function loadProtoTypes() {
  const root = await protobuf.load(PROTO_PATH);
  return {
    GpsPoint: root.lookupType("gps.GpsPoint"),
    GpsTrack: root.lookupType("gps.GpsTrack"),
  };
}

/**
 * Decide the wire format the client asked for.
 * Priority: ?format= query > Accept header > default JSON.
 */
function resolveFormat(req) {
  const q = String(req.query.format || "").toLowerCase();
  if (q === "protobuf" || q === "proto" || q === "pb") return "protobuf";
  if (q === "json") return "json";

  const accept = String(req.headers["accept"] || "").toLowerCase();
  if (accept.includes(PROTOBUF_MIME)) return "protobuf";

  return "json";
}

function sendPayload(res, format, jsonPayload, protoType) {
  if (format === "protobuf") {
    const err = protoType.verify(jsonPayload);
    if (err) {
      res.status(500).json({ error: `Protobuf verify failed: ${err}` });
      return;
    }
    const message = protoType.create(jsonPayload);
    const buffer = protoType.encode(message).finish();
    res.setHeader("Content-Type", PROTOBUF_MIME);
    res.setHeader("X-Payload-Format", "protobuf");
    res.setHeader("X-Payload-Bytes", String(buffer.length));
    res.status(200).end(Buffer.from(buffer));
    return;
  }

  const body = JSON.stringify(jsonPayload);
  res.setHeader("Content-Type", "application/json; charset=utf-8");
  res.setHeader("X-Payload-Format", "json");
  res.setHeader("X-Payload-Bytes", String(Buffer.byteLength(body, "utf8")));
  res.status(200).end(body);
}

/**
 * Bind `app` starting at `startPort`, walking upward on EADDRINUSE.
 * Prevents `npm start` from failing when the preferred port is occupied
 * (e.g. leftover node.exe from a prior crash).
 */
function listenWithRetry(app, startPort, maxAttempts = 20) {
  return new Promise((resolve, reject) => {
    const tryPort = (port, attempt) => {
      // Change: Bind to '0.0.0.0' instead of relying on default 'localhost'
      const server = app.listen(port, '0.0.0.0', () => {
        // Get the actual bound address
        const address = server.address();
        console.log(`serialization-backend listening on http://0.0.0.0:${address.port}`);
        console.log(`Local access: http://localhost:${address.port}`);
        console.log(`Network access: http://YOUR_IP:${address.port}`);
        resolve({ server, port: address.port });
      });
      
      server.once("error", (err) => {
        if (err.code === "EADDRINUSE" && attempt < maxAttempts) {
          console.warn(`Port ${port} in use, trying ${port + 1}...`);
          tryPort(port + 1, attempt + 1);
          return;
        }
        reject(err);
      });
    };
    tryPort(startPort, 1);
  });
}

async function main() {
  const { GpsPoint, GpsTrack } = await loadProtoTypes();

  const app = express();
  app.use(cors({ exposedHeaders: ["X-Payload-Format", "X-Payload-Bytes"] }));
  app.use(morgan("dev"));
  app.use(express.json());

  app.get("/health", (_req, res) => {
    res.json({ status: "ok", uptime_s: process.uptime() });
  });

  /**
   * GET /gps
   * Returns a single freshly-generated GPS fix.
   *
   * Format negotiation:
   *   - Query:  ?format=protobuf | ?format=json
   *   - Header: Accept: application/x-protobuf  or  Accept: application/json
   *
   * Optional query params:
   *   - sessionId: string  (default "default") — sessions keep continuity
   *                        so consecutive calls form a smooth trace.
   */
  app.get("/gps", (req, res) => {
    const sessionId = String(req.query.sessionId || "default");
    const format = resolveFormat(req);
    const point = nextPoint(sessionId);
    sendPayload(res, format, point, GpsPoint);
  });

  /**
   * GET /gps/batch
   * Returns a GpsTrack containing N simulated points.
   * Deterministic: identical query params always yield the same points
   * (stable for JSON vs Protobuf benchmarks across requests/restarts).
   *
   * Query params:
   *   - count:      number of points   (default 50, max 5000)
   *   - intervalMs: simulated interval (default 100)
   *   - sessionId:  string             (default "default")
   *   - deviceId:   string             (default "mock-device")
   *   - format:     protobuf | json
   */
  app.get("/gps/batch", (req, res) => {
    const count = Math.min(Math.max(parseInt(req.query.count, 10) || 50, 1), 5000);
    const intervalMs = Math.max(parseInt(req.query.intervalMs, 10) || 100, 1);
    const sessionId = String(req.query.sessionId || "default");
    const deviceId = String(req.query.deviceId || "mock-device");
    const format = resolveFormat(req);

    const points = nextBatch(sessionId, count, intervalMs);
    const payload = {
      points,
      device_id: deviceId,
      session_id: sessionId,
    };
    sendPayload(res, format, payload, GpsTrack);
  });

  /**
   * GET /gps/stream
   * Real-time push stream.
   *
   * - format=json      → Server-Sent Events (default). Each event is a JSON
   *                      GpsPoint under the `gps` event name.
   * - format=protobuf  → length-delimited binary stream. Each message is
   *                      prefixed with a 4-byte big-endian length, followed
   *                      by the encoded GpsPoint bytes.
   *
   * Query params:
   *   - intervalMs: emission cadence (default 500)
   *   - sessionId:  string           (default "default")
   */
  app.get("/gps/stream", (req, res) => {
    const intervalMs = Math.max(parseInt(req.query.intervalMs, 10) || 500, 20);
    const sessionId = String(req.query.sessionId || "default");
    const format = resolveFormat(req);

    let closed = false;
    req.on("close", () => {
      closed = true;
      clearInterval(timer);
    });

    if (format === "protobuf") {
      res.setHeader("Content-Type", PROTOBUF_MIME);
      res.setHeader("X-Payload-Format", "protobuf-stream");
      res.setHeader("Cache-Control", "no-cache");
      res.setHeader("Connection", "keep-alive");
    } else {
      res.setHeader("Content-Type", "text/event-stream");
      res.setHeader("X-Payload-Format", "sse-json");
      res.setHeader("Cache-Control", "no-cache");
      res.setHeader("Connection", "keep-alive");
      res.flushHeaders?.();
    }

    const emit = () => {
      if (closed) return;
      const point = nextPoint(sessionId);

      if (format === "protobuf") {
        const err = GpsPoint.verify(point);
        if (err) {
          closed = true;
          clearInterval(timer);
          res.end();
          return;
        }
        const body = GpsPoint.encode(GpsPoint.create(point)).finish();
        const lenPrefix = Buffer.alloc(4);
        lenPrefix.writeUInt32BE(body.length, 0);
        res.write(lenPrefix);
        res.write(Buffer.from(body));
      } else {
        res.write(`event: gps\n`);
        res.write(`data: ${JSON.stringify(point)}\n\n`);
      }
    };

    // Emit one immediately so clients don't wait a full tick for first data.
    emit();
    const timer = setInterval(emit, intervalMs);
  });

  /**
   * POST /gps/session/:id/reset
   * Drop the cached state for a session so the next request starts fresh.
   */
  app.post("/gps/session/:id/reset", (req, res) => {
    resetSession(String(req.params.id));
    res.json({ ok: true, sessionId: req.params.id });
  });

  app.get("/", (_req, res) => {
    res.json({
      name: "serialization-backend",
      description:
        "Mock real-time GPS stream. Negotiate format with ?format=protobuf|json or Accept header.",
      endpoints: [
        "GET  /health",
        "GET  /gps?format=json|protobuf&sessionId=...",
        "GET  /gps/batch?count=50&intervalMs=100&sessionId=...&format=json|protobuf",
        "GET  /gps/stream?intervalMs=500&sessionId=...&format=json|protobuf",
        "POST /gps/session/:id/reset",
      ],
    });
  });

  await listenWithRetry(app, PORT);
}

main().catch((err) => {
  console.error("Failed to start server:", err);
  process.exit(1);
});
