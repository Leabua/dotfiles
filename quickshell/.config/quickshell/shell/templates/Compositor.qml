pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// The only place that knows which compositor is running. Everything else asks for the focused screen or a
// screen's workspaces and gets the same shape back from niri and Hyprland
Singleton {
    id: root

    // the desktop name wins: NIRI_SOCKET gets imported into the systemd user environment, so it can outlive niri
    readonly property string desktop: Quickshell.env("XDG_CURRENT_DESKTOP") || ""
    readonly property bool isHyprland: desktop !== "" ? /hyprland/i.test(desktop) : !!Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE")
    readonly property bool isNiri: !isHyprland && !!Quickshell.env("NIRI_SOCKET")

    readonly property string focusedOutput: isHyprland ? (Hyprland.focusedMonitor?.name ?? "") : niriFocusedOutput
    // keyboard-opened menus and toasts follow the focused output
    readonly property var focusedScreen: Quickshell.screens.find(s => s.name === focusedOutput) ?? Quickshell.screens[0] ?? null

    // [{ index, active, urgent, occupied, output }] in display order
    function workspacesOn(output: string): var {
        return isHyprland ? hyprlandWorkspaces() : niriWorkspaces.filter(w => w.output === output).sort((a, b) => a.idx - b.idx).map(w => ({
                    index: w.idx,
                    active: w.is_active,
                    urgent: !!w.is_urgent,
                    // niri keeps one empty workspace below the last used one; an occupied one has a focused window
                    occupied: w.active_window_id !== null && w.active_window_id !== undefined,
                    output: w.output
                }));
    }

    function focusWorkspace(output: string, index: int): void {
        if (isHyprland)
            Hyprland.dispatch("hl.dsp.focus({ workspace = " + index + " })");
        else
            Quickshell.execDetached(["sh", "-c", 'niri msg action focus-monitor "$1" && niri msg action focus-workspace "$2"', "niri-workspace", output, String(index)]);
    }

    // ------- Hyprland: five standing workspaces shared by every monitor, more when they exist -------
    function hyprlandWorkspaces(): var {
        const live = Hyprland.workspaces.values.filter(w => w.id > 0);
        const count = Math.max(5, ...live.map(w => w.id));
        return Array.from({ length: count }, (_, i) => {
            const ws = live.find(w => w.id === i + 1);
            return {
                index: i + 1,
                active: Hyprland.focusedWorkspace?.id === i + 1,
                urgent: ws?.urgent ?? false,
                occupied: ws !== undefined,
                output: ws?.monitor?.name ?? ""
            };
        });
    }

    // ------- niri: one event stream for the whole shell -------
    property var niriWorkspaces: []
    readonly property string niriFocusedOutput: niriWorkspaces.find(w => w.is_focused)?.output ?? ""

    Process {
        running: root.isNiri
        command: ["niri", "msg", "--json", "event-stream"]
        stdout: SplitParser {
            onRead: data => {
                let event;
                try {
                    event = JSON.parse(data);
                } catch (e) {
                    return;
                }
                if (event.WorkspacesChanged) {
                    root.niriWorkspaces = event.WorkspacesChanged.workspaces;
                } else if (event.WorkspaceActivated) {
                    const { id, focused } = event.WorkspaceActivated;
                    const output = root.niriWorkspaces.find(w => w.id === id)?.output;
                    root.niriWorkspaces = root.niriWorkspaces.map(w => Object.assign({}, w, {
                            is_active: w.id === id || (w.output === output ? false : w.is_active),
                            is_focused: focused ? w.id === id : w.is_focused
                        }));
                } else if (event.WorkspaceActiveWindowChanged) {
                    const change = event.WorkspaceActiveWindowChanged;
                    root.niriWorkspaces = root.niriWorkspaces.map(w => w.id === change.workspace_id ? Object.assign({}, w, {
                            active_window_id: change.active_window_id
                        }) : w);
                } else if (event.WorkspaceUrgencyChanged) {
                    const change = event.WorkspaceUrgencyChanged;
                    root.niriWorkspaces = root.niriWorkspaces.map(w => w.id === change.id ? Object.assign({}, w, {
                            is_urgent: change.urgent
                        }) : w);
                }
            }
        }
    }
}
