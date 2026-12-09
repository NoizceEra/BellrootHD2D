"use strict";
// Process-local operational counters. No player names, tokens, invites or IPs are
// ever recorded here; the /metrics route exposes only aggregate numbers.
const { monitorEventLoopDelay } = require("node:perf_hooks");

function createMetrics() {
  const startedAt = Date.now();
  const counters = Object.create(null);
  const reasons = Object.create(null);   // counter name -> { reason: count }
  const loopDelay = monitorEventLoopDelay({ resolution: 20 });
  loopDelay.enable();
  const TICK_BUDGET_MS = 25;             // a quarter of the 100 ms simulation tick
  const recent = new Float64Array(512);  // ring buffer of recent tick durations
  let recentCount = 0, tickTotalMs = 0, tickMaxMs = 0, ticks = 0, overBudget = 0;
  return {
    inc(name, by = 1) { counters[name] = (counters[name] || 0) + by; },
    reason(name, why) {
      const bucket = reasons[name] || (reasons[name] = Object.create(null));
      const key = String(why).slice(0, 40).replace(/[^a-z0-9_]/gi, "_");
      bucket[key] = (bucket[key] || 0) + 1;
    },
    tick(ms) {
      ticks++; tickTotalMs += ms; if (ms > tickMaxMs) tickMaxMs = ms;
      if (ms > TICK_BUDGET_MS) overBudget++;
      recent[recentCount++ % recent.length] = ms;
    },
    snapshot(extra = {}) {
      const n = Math.min(recentCount, recent.length);
      const sorted = Array.from(recent.subarray(0, n)).sort((a, b) => a - b);
      const q = p => (n ? +sorted[Math.min(n - 1, Math.floor(n * p))].toFixed(3) : 0);
      const mem = process.memoryUsage();
      return {
        uptime_s: Math.round((Date.now() - startedAt) / 1000),
        ...extra,
        tick: {
          count: ticks, avg_ms: ticks ? +(tickTotalMs / ticks).toFixed(3) : 0,
          p50_ms: q(0.5), p95_ms: q(0.95), p99_ms: q(0.99), max_ms: +tickMaxMs.toFixed(3),
          over_budget: overBudget, budget_ms: TICK_BUDGET_MS
        },
        event_loop_delay_ms: {
          p50: +(loopDelay.percentile(50) / 1e6).toFixed(3),
          p99: +(loopDelay.percentile(99) / 1e6).toFixed(3),
          max: +(loopDelay.max / 1e6).toFixed(3)
        },
        counters: { ...counters },
        reasons: Object.fromEntries(Object.entries(reasons).map(([k, v]) => [k, { ...v }])),
        memory_mb: { rss: +(mem.rss / 1048576).toFixed(1), heap_used: +(mem.heapUsed / 1048576).toFixed(1) }
      };
    },
    prometheus(extra = {}) {
      const s = this.snapshot(extra);
      const lines = [];
      const put = (name, value, help) => { if (help) lines.push(`# HELP ${name} ${help}`); lines.push(`${name} ${value}`); };
      put("bellroot_uptime_seconds", s.uptime_s, "Process uptime");
      put("bellroot_draining", s.draining ? 1 : 0);
      for (const [k, v] of Object.entries(s.connections || {})) put(`bellroot_connections_${k}`, v);
      for (const [k, v] of Object.entries(s.players || {})) put(`bellroot_players_${k}`, v);
      put("bellroot_rooms", s.rooms ?? 0);
      put("bellroot_tick_p95_ms", s.tick.p95_ms, "Simulation tick duration");
      put("bellroot_tick_max_ms", s.tick.max_ms);
      put("bellroot_tick_over_budget_total", s.tick.over_budget);
      put("bellroot_event_loop_delay_p99_ms", s.event_loop_delay_ms.p99);
      for (const [k, v] of Object.entries(s.counters)) put(`bellroot_${k}_total`, v);
      put("bellroot_memory_rss_mb", s.memory_mb.rss);
      if(s.world){
        put("bellroot_world_players",s.world.players);
        put("bellroot_world_capacity",s.world.maxTotal);
        put("bellroot_world_pending_position_writes",s.world.pending_position_writes||0);
        for(const [k,v]of Object.entries(s.world.transport||{}))put("bellroot_world_"+k+"_total",v);
        for(const [k,v]of Object.entries(s.world.ops||{}))put("bellroot_world_"+k+(k==="session_reports"?"":"_total"),v);
      }
      return lines.join("\n") + "\n";
    },
    stop() { loopDelay.disable(); }
  };
}
module.exports = { createMetrics };
