/**
 * Auto-resume on usage-limit reset.
 *
 * When a run ends because a Claude plan window (5-hour or weekly) or another
 * provider quota ran out, wait until the limit resets and send "continue" so the
 * agent picks the task back up on its own.
 *
 * Reset time, best source first:
 *   1. `anthropic-ratelimit-unified-reset` from a `rejected` provider response
 *      (pi-claude-bridge and the built-in Anthropic provider both send it)
 *   2. `retry-after` on a 429
 *   3. "resets 3pm" / "resets 3:00:00 PM" parsed from the error text
 *   4. otherwise, try again every FALLBACK_WAIT_MS
 *
 * On by default. `/auto-resume` shows status; `/auto-resume off|on|now` toggles,
 * cancels, or resumes right away. Typing anything yourself, pressing Escape
 * during a run, or switching sessions cancels a pending resume.
 */

import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";

const CONTINUE_PROMPT = "Continue where you left off.";
const RESET_BUFFER_MS = 60_000; // windows can lag their advertised reset a little
const FALLBACK_WAIT_MS = 30 * 60_000;
const TICK_MS = 30_000; // wall-clock check, so a suspended laptop resumes on wake
const MAX_CONSECUTIVE_RESUMES = 12; // stops a misread error from looping forever
const STATUS_KEY = "auto-resume";

const LIMIT_PATTERN =
  /quota exceeded|rate.?limit|usage.?limit|hit your limit|out of (extra )?usage|too many requests|\b429\b|insufficient_quota|resets? (at )?\d/i;

export function isUsageLimitError(message: string): boolean {
  return LIMIT_PATTERN.test(message);
}

/** Reset time in ms from provider response headers, or undefined. */
export function resetFromHeaders(status: number, headers: Record<string, string>, now: number): number | undefined {
  const get = (name: string) => headers[name] ?? headers[name.toLowerCase()];
  if (get("anthropic-ratelimit-unified-status") === "rejected") {
    const seconds = Number(get("anthropic-ratelimit-unified-reset"));
    if (Number.isFinite(seconds) && seconds > 0) return seconds * 1000;
  }
  if (status === 429) {
    const retryAfter = get("retry-after");
    const seconds = Number(retryAfter);
    if (Number.isFinite(seconds) && seconds > 0) return now + seconds * 1000;
    const date = retryAfter ? Date.parse(retryAfter) : NaN;
    if (Number.isFinite(date)) return date;
  }
  return undefined;
}

/** Next local occurrence of a "resets 6:30pm" style time in the error text, or undefined. */
export function resetFromMessage(message: string, now: number): number | undefined {
  const match = /resets?\s+(?:at\s+)?(\d{1,2})(?::(\d{2}))?(?::\d{2})?\s*([ap])?\.?m?\b/i.exec(message);
  if (!match) return undefined;
  let hour = Number(match[1]);
  const minute = Number(match[2] ?? 0);
  const meridiem = match[3]?.toLowerCase();
  if (meridiem === "p" && hour < 12) hour += 12;
  if (meridiem === "a" && hour === 12) hour = 0;
  if (hour > 23 || minute > 59) return undefined;
  const reset = new Date(now);
  reset.setHours(hour, minute, 0, 0);
  if (reset.getTime() <= now) reset.setDate(reset.getDate() + 1);
  return reset.getTime();
}

function formatWait(ms: number): string {
  const minutes = Math.max(1, Math.round(ms / 60_000));
  if (minutes < 60) return `${minutes}m`;
  const hours = Math.floor(minutes / 60);
  if (hours < 48) return `${hours}h ${minutes % 60}m`;
  return `${Math.round(hours / 24)}d`;
}

function formatAt(at: number): string {
  const date = new Date(at);
  const time = date.toLocaleTimeString([], { hour: "numeric", minute: "2-digit" });
  return date.toDateString() === new Date().toDateString()
    ? time
    : `${date.toLocaleDateString([], { weekday: "short" })} ${time}`;
}

export default function (pi: ExtensionAPI) {
  let enabled = true;
  let headerReset: number | undefined; // latest reset advertised by a rejected response
  let limitError: string | undefined; // set while the last assistant message failed on a limit
  let resumeAt: number | undefined;
  let consecutive = 0;
  let timer: ReturnType<typeof setInterval> | undefined;
  let lastCtx: ExtensionContext | undefined;

  const cancel = () => {
    if (timer) clearInterval(timer);
    timer = undefined;
    resumeAt = undefined;
    lastCtx?.ui.setStatus(STATUS_KEY, undefined);
  };

  const showStatus = (ctx: ExtensionContext) => {
    if (resumeAt === undefined) return;
    ctx.ui.setStatus(STATUS_KEY, `⏸ resumes ${formatAt(resumeAt)} (in ${formatWait(resumeAt - Date.now())})`);
  };

  const resume = (ctx: ExtensionContext) => {
    cancel();
    if (!ctx.isIdle()) return; // something else already started a run
    consecutive++;
    ctx.ui.notify("Usage limit reset - resuming.", "info");
    pi.sendUserMessage(CONTINUE_PROMPT);
  };

  const schedule = (ctx: ExtensionContext, error: string) => {
    cancel();
    const now = Date.now();
    const known = [headerReset, resetFromMessage(error, now)].find((at) => at !== undefined && at > now);
    resumeAt = known !== undefined ? known + RESET_BUFFER_MS : now + FALLBACK_WAIT_MS;
    lastCtx = ctx;
    timer = setInterval(() => {
      if (resumeAt !== undefined && Date.now() >= resumeAt) resume(ctx);
      else showStatus(ctx);
    }, TICK_MS);
    showStatus(ctx);
    ctx.ui.notify(
      known !== undefined
        ? `Usage limit hit. Auto-resuming at ${formatAt(resumeAt)}. /auto-resume off to cancel.`
        : `Usage limit hit, reset time unknown. Retrying in ${formatWait(FALLBACK_WAIT_MS)}. /auto-resume off to cancel.`,
      "warning",
    );
  };

  pi.on("after_provider_response", (event) => {
    const at = resetFromHeaders(event.status, event.headers, Date.now());
    if (at !== undefined) headerReset = at;
  });

  pi.on("message_end", (event) => {
    const message = event.message;
    if (message.role !== "assistant") return;
    if (message.stopReason === "error" && message.errorMessage && isUsageLimitError(message.errorMessage)) {
      limitError = message.errorMessage;
    } else if (message.stopReason !== "error" && message.stopReason !== "aborted") {
      limitError = undefined;
      headerReset = undefined;
      consecutive = 0;
    }
  });

  pi.on("agent_settled", (event, ctx) => {
    const error = limitError;
    limitError = undefined;
    if (event.aborted || !error || !enabled || !ctx.hasUI) return;
    if (consecutive >= MAX_CONSECUTIVE_RESUMES) {
      ctx.ui.notify(`Auto-resume gave up after ${consecutive} attempts. Send a message to continue.`, "error");
      consecutive = 0;
      return;
    }
    schedule(ctx, error);
  });

  // You typed something yourself: you have taken over.
  pi.on("input", (event) => {
    if (event.source !== "extension" && resumeAt !== undefined) cancel();
    if (event.source !== "extension") consecutive = 0;
  });

  pi.on("session_shutdown", () => cancel());

  pi.registerCommand("auto-resume", {
    description: "Auto-resume after usage-limit resets: status | on | off | now",
    getArgumentCompletions: (prefix) =>
      ["status", "on", "off", "now"].filter((v) => v.startsWith(prefix)).map((value) => ({ value, label: value })),
    handler: async (args, ctx) => {
      const arg = args.trim().toLowerCase();
      if (arg === "on") {
        enabled = true;
        ctx.ui.notify("Auto-resume on.", "info");
      } else if (arg === "off") {
        const hadPending = resumeAt !== undefined;
        enabled = false;
        cancel();
        ctx.ui.notify(hadPending ? "Auto-resume off, pending resume cancelled." : "Auto-resume off.", "info");
      } else if (arg === "now") {
        if (resumeAt !== undefined) resume(ctx);
        else ctx.ui.notify("Nothing pending to resume.", "info");
      } else {
        const pending = resumeAt !== undefined ? `, resuming ${formatAt(resumeAt)}` : ", nothing pending";
        ctx.ui.notify(`Auto-resume ${enabled ? "on" : "off"}${pending}.`, "info");
      }
    },
  });
}
