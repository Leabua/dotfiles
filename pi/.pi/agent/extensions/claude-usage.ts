/**
 * Claude plan usage for the Herdr sidebar.
 *
 * Herdr's usage bar reads ~/.cache/claude-usage/usage.json, which Claude Code's
 * statusline (~/.claude/scripts/usage-statusline.sh) writes. Pi on
 * pi-claude-bridge never draws that statusline, so without this the file goes
 * stale and the bar sits on "reset" once the old window passes. The bridge (and
 * the built-in Anthropic provider) report the plan windows as
 * `anthropic-ratelimit-unified-*` headers; this saves them in the same shape.
 */

import { mkdir, rename, writeFile } from "node:fs/promises";
import { homedir } from "node:os";
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const DIR = `${homedir()}/.cache/claude-usage`;
const WINDOWS = { five_hour: "5h", seven_day: "7d" } as const;

type Window = { used_percentage: number; resets_at: number };

/** The plan windows in the statusline's shape, or undefined when the response carries none. */
export function windowsFromHeaders(headers: Record<string, string>): Record<string, Window> | undefined {
  const get = (name: string) => headers[name] ?? headers[name.toLowerCase()];
  const out: Record<string, Window> = {};
  for (const [name, abbr] of Object.entries(WINDOWS)) {
    const utilization = Number(get(`anthropic-ratelimit-unified-${abbr}-utilization`));
    const reset = Number(get(`anthropic-ratelimit-unified-${abbr}-reset`));
    if (!Number.isFinite(utilization) || !(reset > 0)) continue;
    // Utilization is a fraction; Claude Code's statusline rounds it to a tenth of a percent.
    out[name] = { used_percentage: Math.min(Math.round(utilization * 1000) / 10, 100), resets_at: reset };
  }
  return out.five_hour ? out : undefined;
}

export default function (pi: ExtensionAPI) {
  pi.on("after_provider_response", async (event) => {
    const rate_limits = windowsFromHeaders(event.headers);
    if (!rate_limits) return;
    try {
      await mkdir(DIR, { recursive: true });
      // Write then rename, so Herdr never reads a half-written file.
      const tmp = `${DIR}/usage.json.${process.pid}.tmp`;
      await writeFile(tmp, JSON.stringify({ rate_limits, at: Date.now() / 1000 }));
      await rename(tmp, `${DIR}/usage.json`);
    } catch {
      /* the bar just keeps its last reading */
    }
  });
}
