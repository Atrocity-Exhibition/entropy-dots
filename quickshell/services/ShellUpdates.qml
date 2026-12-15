pragma Singleton
import QtQuick

// Pruned ShellUpdates stub: updates are handled via git in the dotfiles repo.
QtObject {
    id: root
    readonly property bool available: false
    readonly property bool showUpdate: false
    readonly property bool hasUpdate: false
    readonly property bool isUpdating: false
    readonly property bool isChecking: false
    readonly property bool isDismissed: true
    readonly property bool waitingForNetwork: false
    readonly property bool managedExternally: true
    readonly property bool selfUpdateSupported: false
    readonly property bool repoDiverged: false
    readonly property bool isNonMainBranch: false
    readonly property bool overlayOpen: false
    readonly property int commitsAhead: 0
    readonly property int commitsBehind: 0
    readonly property int updateStep: 0
    readonly property int updateTotalSteps: 0
    readonly property string updateStepMessage: ""
    readonly property string lastError: ""
    readonly property string unavailableHint: ""
    readonly property string latestMessage: ""
    readonly property string currentBranch: ""
    readonly property string localVersion: ""
    readonly property string remoteVersion: ""
    readonly property string localCommit: ""
    readonly property string remoteCommit: ""

    function check(force) {}
    function dismiss() {}
    function undismiss() {}
    function openOverlay() {}
    function closeOverlay() {}
    function performUpdate() {}
    function maybeNotifyHub() {}
}
