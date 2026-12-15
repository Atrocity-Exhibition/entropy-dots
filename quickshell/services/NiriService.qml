pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string socketPath: Quickshell.env("NIRI_SOCKET") || ""
    property bool connected: false
    property var workspaces: []
    property var windows: []
    property var outputs: ({})
    property var activeWindow: null
    property var focusedWorkspace: null
    property string currentOutput: ""
    property bool inOverview: false
    property var keyboardLayouts: []
    property int currentKeyboardLayoutIndex: 0

    Socket {
        id: eventSocket
        path: root.socketPath
        connected: root.socketPath.length > 0

        onConnectionStateChanged: {
            root.connected = eventSocket.connected
            if (eventSocket.connected) {
                eventSocket.write('"EventStream"\n')
                eventSocket.flush()
                outputsProc.exec(["niri", "msg", "-j", "outputs"])
            }
        }

        parser: SplitParser {
            onRead: line => root._handleLine(line)
        }
    }

    Process {
        id: outputsProc
        property string _buf: ""
        stdout: SplitParser { onRead: line => outputsProc._buf += line + "\n" }
        onExited: code => {
            if (code === 0 && outputsProc._buf.length > 0) {
                try { root.outputs = JSON.parse(outputsProc._buf) } catch (e) {}
            }
            outputsProc._buf = ""
        }
    }

    Process {
        id: actionProc
    }

    function _handleLine(line: string): void {
        if (!line || line.length === 0) return
        let ev
        try { ev = JSON.parse(line) } catch (e) { return }

        if (ev.WorkspacesChanged) {
            root.workspaces = (ev.WorkspacesChanged.workspaces ?? []).slice().sort((a, b) => a.idx - b.idx)
            root._syncFocus()
        } else if (ev.WorkspaceActivated) {
            const id = ev.WorkspaceActivated.id
            const focused = ev.WorkspaceActivated.focused ?? false
            const target = root.workspaces.find(ws => ws.id === id)
            const targetOutput = target?.output ?? ""
            root.workspaces = root.workspaces.map(ws => {
                const sameOutput = !targetOutput || !ws.output || ws.output === targetOutput
                return Object.assign({}, ws, {
                    is_active: sameOutput ? (ws.id === id) : ws.is_active,
                    is_focused: focused ? (ws.id === id) : ws.is_focused
                })
            })
            root._syncFocus()
        } else if (ev.WorkspaceActiveWindowChanged) {
            const id = ev.WorkspaceActiveWindowChanged.workspace_id
            const winId = ev.WorkspaceActiveWindowChanged.active_window_id ?? null
            root.workspaces = root.workspaces.map(ws =>
                ws.id === id ? Object.assign({}, ws, { active_window_id: winId }) : ws
            )
        } else if (ev.WindowsChanged) {
            root.windows = ev.WindowsChanged.windows ?? []
            root._syncActiveWindow()
        } else if (ev.WindowOpenedOrChanged) {
            const w = ev.WindowOpenedOrChanged.window
            if (w) {
                const next = root.windows.filter(item => item.id !== w.id)
                next.push(w)
                root.windows = next
                if (w.is_focused) root.activeWindow = w
            }
        } else if (ev.WindowClosed) {
            const id = ev.WindowClosed.id
            root.windows = root.windows.filter(w => w.id !== id)
            if (root.activeWindow?.id === id) root.activeWindow = null
        } else if (ev.WindowFocusChanged) {
            const id = ev.WindowFocusChanged.id
            root.windows = root.windows.map(w => Object.assign({}, w, { is_focused: w.id === id }))
            root._syncActiveWindow()
        } else if (ev.OverviewOpenedOrClosed) {
            root.inOverview = ev.OverviewOpenedOrClosed.is_open ?? false
        } else if (ev.KeyboardLayoutsChanged) {
            const kb = ev.KeyboardLayoutsChanged.keyboard_layouts
            root.keyboardLayouts = kb?.names ?? []
            root.currentKeyboardLayoutIndex = kb?.current_idx ?? 0
        } else if (ev.KeyboardLayoutSwitched) {
            root.currentKeyboardLayoutIndex = ev.KeyboardLayoutSwitched.idx ?? 0
        }
    }

    function _syncFocus(): void {
        const ws = root.workspaces.find(w => w.is_focused) ?? null
        root.focusedWorkspace = ws
        if (ws?.output) root.currentOutput = ws.output
    }

    function _syncActiveWindow(): void {
        root.activeWindow = root.windows.find(w => w.is_focused) ?? null
    }

    function action(args: var): void {
        actionProc.exec(["niri", "msg", "action"].concat(args))
    }

    function focusWorkspace(idx: int, outputName = ""): void {
        if (outputName && outputName !== root.currentOutput) {
            Quickshell.execDetached(["sh", "-c", "niri msg action focus-monitor \"$1\" && niri msg action focus-workspace \"$2\"", "sh", outputName, String(idx)])
            return
        }
        action(["focus-workspace", String(idx)])
    }

    function focusWindow(id: int): void {
        action(["focus-window", "--id", String(id)])
    }

    function toggleOverview(): void {
        action(["toggle-overview"])
    }
}
