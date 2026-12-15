pragma Singleton
import QtQuick

// Pruned Hub store stub.
QtObject {
    id: root
    readonly property bool loaded: false
    readonly property bool loading: false
    readonly property string family: "ii"
    readonly property var items: []
    readonly property var sorts: []
    readonly property var kinds: []
    readonly property var extraSources: []
    readonly property bool sharing: false
    readonly property double checkedAt: 0
    readonly property var busy: ({})
    readonly property var choices: ({})
    readonly property var permissionText: ({})
    property string requestedId: ""

    function ensureLoaded() {}
    function refresh(force) {}
    function navigateToItem(id) {}
    function takeRequest() { return "" }
    function find(id) { return null }
    function sorted(list, sort) { return list ?? [] }
    function matches(item, kind, query, installedOnly) { return false }
    function fits(item, fam) { return false }
    function stateOf(item) { return "" }
    function reviewOf(item) { return null }
    function reviewText(item) { return "" }
    function changesOf(item) { return [] }
    function changesTitle(item) { return "" }
    function reachTitle(item) { return "" }
    function reachText(item) { return "" }
    function familyNames(item) { return "" }
    function canUpdate(item) { return false }
    function maybeNotify() {}
    function countText(v) { return String(v ?? "") }
    function sizeText(v) { return String(v ?? "") }
    function installCount(item) { return 0 }
    function votes(item) { return 0 }
    function voteCount(item, k) { return 0 }
    function liked(item) { return -1 }
    function reactionsOf(item) { return [] }
    function mine(id) { return ({ vote: "", reactions: [] }) }
    function canReact(id) { return false }
}
