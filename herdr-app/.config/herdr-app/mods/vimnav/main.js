// vimnav: vim-tmux-navigator for Herdr — nvim splits count as panes.
// keys.json binds alt-h/j/k/l to "vimnav.left|down|up|right".
// If the focused pane runs nvim, ask it over RPC to move one split
// (~/.config/nvim/lua/config/herdr.lua answers 1 = moved, 0 = at the edge).
// At the edge, or on any failure/timeout, Herdr moves pane focus instead.
// No keys are typed into nvim, so its mode doesn't matter.
// It has to be shown somewhere to get commands: layouts/mine.json gives it a
// 1px block beside the tab bar.
import { View, div } from "gpui-kit";
import { nextCommand, panes, run, exec, home } from "herdr";

const VIMDIR = { left: "h", down: "j", up: "k", right: "l" };
const VIM = /^(g?view|n?vim?x?)(diff)?$/i;

function isVim(pane) {
  const name = pane.program?.key ?? "";
  return VIM.test(name) || /\bn?vim\b/i.test(pane.program?.name ?? "");
}

// true only when nvim confirms it moved to another split.
async function nvimMoved(terminal, dir, cx) {
  if (terminal.includes("/")) return false; // another machine: no local socket
  const sock = `${home()}/.cache/herdr-nvim/${terminal}.sock`;
  const ask = exec("/usr/bin/nvim", ["--server", sock, "--remote-expr", `v:lua.HerdrNav('${VIMDIR[dir]}')`], { timeout: 500 })
    .then((r) => r.code === 0 && r.stdout.trim() === "1")
    .catch(() => false);
  const timeout = new Promise((resolve) => cx.timer.after(500, () => resolve(false)));
  return Promise.race([ask, timeout]);
}

export default class VimNav extends View {
  init(_props, cx) {
    cx.spawn(async (cx) => {
      for (;;) {
        const dir = await nextCommand();
        if (!VIMDIR[dir]) continue;
        try {
          const p = panes().find((p) => p.focused);
          if (p?.terminal && isVim(p) && (await nvimMoved(p.terminal, dir, cx))) continue;
          run("pane.go", { direction: dir });
        } catch (_e) {
          try { run("pane.go", { direction: dir }); } catch (_e2) {}
        }
      }
    });
  }

  render(_cx) {
    return div().size_full();
  }
}
