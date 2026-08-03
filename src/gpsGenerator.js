"use strict";

/**
 * Simulates a continuous GPS trace.
 *
 * `/gps` and `/gps/stream` use an in-memory random walk so successive calls
 * with the same sessionId continue smoothly (live-stream style).
 *
 * `/gps/batch` is intentionally deterministic: the same (sessionId, count,
 * intervalMs) always yields the identical point list. That keeps JSON vs
 * Protobuf benchmarks apples-to-apples across repeated requests and process
 * restarts (important for serverless cold starts).
 */

const EARTH_RADIUS_M = 6_378_137;
const DEG_PER_M_LAT = 1 / 111_320;

/** Fixed epoch so batch timestamps never depend on wall-clock time. */
const BATCH_BASE_TIMESTAMP_MS = 1_700_000_000_000;

const sessions = new Map();

function nowHighResMs() {
  // Date.now() gives whole ms; hrtime gives sub-ms precision that we fold in.
  const [s, ns] = process.hrtime();
  const hrMs = s * 1_000 + ns / 1_000_000;
  // Anchor to wall-clock by combining with Date.now(); keep fractional ms.
  const base = Date.now();
  return base + (hrMs - Math.floor(hrMs));
}

function clamp(value, min, max) {
  return Math.min(max, Math.max(min, value));
}

function randomBetween(min, max) {
  return min + Math.random() * (max - min);
}

/** Mulberry32 — small, fast, deterministic PRNG from a 32-bit seed. */
function createSeededRandom(seed) {
  let t = seed >>> 0;
  return function seededRandom() {
    t += 0x6d2b79f5;
    let r = Math.imul(t ^ (t >>> 15), 1 | t);
    r ^= r + Math.imul(r ^ (r >>> 7), 61 | r);
    return ((r ^ (r >>> 14)) >>> 0) / 4294967296;
  };
}

function seededBetween(rand, min, max) {
  return min + rand() * (max - min);
}

/** Stable 32-bit hash so the same string always maps to the same seed. */
function hashString(input) {
  let h = 2166136261;
  for (let i = 0; i < input.length; i += 1) {
    h ^= input.charCodeAt(i);
    h = Math.imul(h, 16777619);
  }
  return h >>> 0;
}

function metersToLongitudeDegrees(meters, latitudeDeg) {
  const latRad = (latitudeDeg * Math.PI) / 180;
  const cosLat = Math.max(Math.cos(latRad), 1e-6);
  return meters / (111_320 * cosLat);
}

function createInitialState(sessionId, rand = Math.random, timestampMs = nowHighResMs()) {
  return {
    sessionId,
    // San Francisco-ish default; the exact anchor doesn't matter for a benchmark.
    latitude: 37.7749 + seededBetween(rand, -0.02, 0.02),
    longitude: -122.4194 + seededBetween(rand, -0.02, 0.02),
    altitude: seededBetween(rand, 10, 80),
    speed: seededBetween(rand, 1.5, 12), // m/s — walking to slow driving
    bearing: seededBetween(rand, 0, 360), // degrees
    lastTimestampMs: timestampMs,
  };
}

function advance(state, dtSeconds, rand = Math.random) {
  // Gentle steering: turn a few degrees, drift speed, wander altitude.
  state.bearing = (state.bearing + seededBetween(rand, -8, 8) + 360) % 360;
  state.speed = clamp(state.speed + seededBetween(rand, -0.4, 0.4), 0, 30);
  state.altitude = clamp(state.altitude + seededBetween(rand, -0.5, 0.5), 0, 500);

  const distanceM = state.speed * dtSeconds;
  const bearingRad = (state.bearing * Math.PI) / 180;
  const dNorthM = Math.cos(bearingRad) * distanceM;
  const dEastM = Math.sin(bearingRad) * distanceM;

  state.latitude += dNorthM * DEG_PER_M_LAT;
  state.longitude += metersToLongitudeDegrees(dEastM, state.latitude);
}

function nextPoint(sessionId) {
  let state = sessions.get(sessionId);
  if (!state) {
    state = createInitialState(sessionId);
    sessions.set(sessionId, state);
  }

  const now = nowHighResMs();
  const dtSeconds = Math.max((now - state.lastTimestampMs) / 1000, 0.001);
  advance(state, dtSeconds);
  state.lastTimestampMs = now;

  return {
    latitude: state.latitude,
    longitude: state.longitude,
    altitude: state.altitude,
    accuracy: randomBetween(2.5, 8.0), // meters
    speed: state.speed,
    bearing: state.bearing,
    // Whole ms for the wire format (proto uses int64); fractional part is
    // preserved server-side for realistic dt between successive points.
    timestamp_ms: Math.round(state.lastTimestampMs),
  };
}

/**
 * Returns a fixed GpsTrack point list for the given params.
 * Same sessionId + count + intervalMs → identical points every request.
 * Does not mutate live stream session state.
 */
function nextBatch(sessionId, count, intervalMs = 100) {
  const seed = hashString(`${sessionId}|${count}|${intervalMs}`);
  const rand = createSeededRandom(seed);
  const state = createInitialState(sessionId, rand, BATCH_BASE_TIMESTAMP_MS);

  const points = [];
  for (let i = 0; i < count; i += 1) {
    const simulatedNow = state.lastTimestampMs + intervalMs;
    const dtSeconds = intervalMs / 1000;
    advance(state, dtSeconds, rand);
    state.lastTimestampMs = simulatedNow;

    points.push({
      latitude: state.latitude,
      longitude: state.longitude,
      altitude: state.altitude,
      accuracy: seededBetween(rand, 2.5, 8.0),
      speed: state.speed,
      bearing: state.bearing,
      timestamp_ms: Math.round(simulatedNow),
    });
  }
  return points;
}

function resetSession(sessionId) {
  sessions.delete(sessionId);
}

module.exports = {
  nextPoint,
  nextBatch,
  resetSession,
};
