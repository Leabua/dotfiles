/**
 * Hide the editor cursor while this terminal pane is not focused.
 *
 * With several pi agents side by side (Herdr panes, terminal splits), every pane
 * draws its own reverse-video cursor, so you see one cursor per agent. This turns
 * on terminal focus reporting (DECSET 1004) and drops the cursor from the editor
 * while the pane is unfocused, so only the agent you are typing into shows one.
 *
 * Focus events are read straight from stdin because fullscreen mode consumes
 * them before extension input listeners run. In regular mode they would also
 * reach the editor, so they are swallowed there.
 */

import { CustomEditor, type ExtensionAPI } from "@earendil-works/pi-coding-agent";

const FOCUS_IN = "\x1b[I";
const FOCUS_OUT = "\x1b[O";
const ENABLE_FOCUS_REPORTING = "\x1b[?1004h";
const DISABLE_FOCUS_REPORTING = "\x1b[?1004l";

// pi-tui render markers: the hardware cursor position and the fake (reverse video) cursor cell.
const CURSOR_MARKERS = /\x1b_pi:(?:c|fc|\/fc)\x07/g;

/** Focus state after a chunk of raw input, or undefined when the chunk has no focus event. */
export function focusFromInput(data: string): boolean | undefined {
  const lastIn = data.lastIndexOf(FOCUS_IN);
  const lastOut = data.lastIndexOf(FOCUS_OUT);
  if (lastIn === -1 && lastOut === -1) return undefined;
  return lastIn > lastOut;
}

/** Editor lines with the cursor removed; the cell under it renders as plain text. */
export function withoutCursor(lines: string[]): string[] {
  return lines.map((line) => line.replace(CURSOR_MARKERS, ""));
}

export default function (pi: ExtensionAPI) {
  let focused = true;
  let requestRender: (() => void) | undefined;
  let stopListening: (() => void) | undefined;

  pi.on("session_start", (_event, ctx) => {
    if (!ctx.hasUI) return;

    const onStdin = (chunk: string | Buffer) => {
      const next = focusFromInput(chunk.toString());
      if (next === undefined || next === focused) return;
      focused = next;
      requestRender?.();
    };
    process.stdin.on("data", onStdin);
    const unsubscribe = ctx.ui.onTerminalInput((data) =>
      data === FOCUS_IN || data === FOCUS_OUT ? { consume: true } : undefined,
    );
    stopListening = () => {
      process.stdin.off("data", onStdin);
      unsubscribe();
    };
    process.stdout.write(ENABLE_FOCUS_REPORTING);

    // Wrap whatever editor is configured, so this composes with other editor extensions.
    const previous = ctx.ui.getEditorComponent();
    ctx.ui.setEditorComponent((tui, theme, keybindings) => {
      const editor = previous?.(tui, theme, keybindings) ?? new CustomEditor(tui, theme, keybindings, { embedWorkingStatus: true });
      const render = editor.render.bind(editor);
      editor.render = (width) => (focused ? render(width) : withoutCursor(render(width)));
      requestRender = () => tui.requestRender();
      return editor;
    });
  });

  pi.on("session_shutdown", () => {
    if (!stopListening) return;
    stopListening();
    stopListening = undefined;
    requestRender = undefined;
    focused = true;
    process.stdout.write(DISABLE_FOCUS_REPORTING);
  });
}
