pragma Singleton
import QtQuick

// Pruned Japanese OCR dictionary stub.
QtObject {
    id: root
    readonly property bool busy: false
    readonly property bool deckBusy: false
    readonly property bool jitendexInstalled: false
    readonly property bool ankiAvailable: false
    readonly property int dictionaryCount: 0
    readonly property string ankiState: ""
    readonly property string ankiConnectionStatus: ""
    readonly property string status: ""
    readonly property string studyDeckStatus: ""

    function lookupText(text, screenName, x, y, w, h) {}
    function installRecommended() {}
    function refresh() {}
    function checkAnki() {}
    function launchAnki() {}
    function importArchive(path) {}
    function downloadStudyDeck(id) {}
}
