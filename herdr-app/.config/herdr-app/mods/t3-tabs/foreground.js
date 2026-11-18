// What a shell is running when herdr-core can't say. The core finds a terminal's foreground program through /proc, and a
// program with file capabilities (Arch's btop: cap_perfmon, cap_dac_read_search) is non-dumpable: its cwd and exe can't be
// read, so the core reports no foreground and the tab reads as the shell. Its name (`ps`'s comm) is still readable, so for
// this machine's live terminals with no foreground, ps asks the terminal's process group. One small exec every POLL_MS, and
// only while such a terminal exists; a second only when one of them isn't at its prompt.
import { exec, terminals, checking } from "herdr";

const POLL_MS = 2000;
// address -> the foreground program's name, for terminals the core reports none for.
let found = new Map();

const blind = () => terminals().filter(k => k.state === "live" && !k.foreground && Number(k.pid) > 0 && !String(k.address).includes("/"));

async function look() {
  const ks = blind();
  if (!ks.length) return new Map();
  const groups = await exec("ps", ["-o", "pid=,tpgid=", "-p", ks.map(k => k.pid).join(",")], { timeout: 2000 });
  const tpgid = new Map(groups.stdout.trim().split("\n").filter(Boolean).map(l => l.trim().split(/\s+/).map(Number)));
  // At its prompt the shell is its terminal's foreground group: nothing to name.
  const busy = ks.filter(k => tpgid.get(Number(k.pid)) > 0 && tpgid.get(Number(k.pid)) !== Number(k.pid));
  if (!busy.length) return new Map();
  const names = await exec("ps", ["-o", "pid=,comm=", "-p", busy.map(k => tpgid.get(Number(k.pid))).join(",")], { timeout: 2000 });
  const comm = new Map(names.stdout.trim().split("\n").filter(Boolean).map(l => { const m = l.trim().match(/^(\d+)\s+(.+)$/); return m ? [Number(m[1]), m[2]] : [0, ""]; }));
  return new Map(busy.map(k => [k.address, comm.get(tpgid.get(Number(k.pid)))]).filter(([, name]) => name));
}

/** Polls for the strip's view, re-rendering it when a name comes or goes. */
export function watchForeground(view, cx) {
  // `herdr-app check` runs init for real: no process polling there.
  if (checking()) return;
  // One loop, so a slow ps never overlaps the next; a reload ends it at its next cx use.
  cx.spawn(async (cx) => {
    for (;;) {
      const next = await look().catch(() => found);
      if (next.size !== found.size || [...next].some(([a, n]) => found.get(a) !== n)) { found = next; cx.notify(); }
      await cx.sleep(POLL_MS);
    }
  });
}

/** The program a shell pane or agent runs, by name, when the core couldn't see it; else null. */
export function foregroundName(x) {
  if (!x?.program?.shell) return null;
  return found.get(x.terminal ?? x.address) ?? null;
}
