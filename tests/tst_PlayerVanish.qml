import QtQuick
import QtTest
import "../contents/ui/activities" as Act
import "../contents/ui/shell" as Shell

// A player that vanishes can leave hasPlayer stale for one evaluation while player is already null.
Item {
    id: testRoot
    width: 400
    height: 300

    QtObject {
        id: media
        property bool hasPlayer: true
        property var player: ({ "track": "t", "artist": "a", "key": "k", "canGoNext": true, "canGoPrevious": true, "canPlay": true })
        property string kind: "music"
        property string placeholderKind: "music"
        property string artUrl: ""
        property bool isPlaying: false
        property var disc: QtObject { function advance(k, s, t) {} function angleFor(k) { return 0; } }
        property real length: 0
        property real position: 0
    }
    QtObject {
        id: fakeApp
        property var media: media
        property bool notchShape: true
        property bool panelHidden: false
        property bool reduceMotion: true
        property real popupRadius: 8
        property var activities: QtObject { function progressValueFor(k) { return 0; } function progressToFor(k) { return 1; } }
        function raisePlayer() {}
    }

    Act.MusicExpanded { id: music; app: fakeApp; width: 300; height: 200 }
    Shell.MediaVisual { id: visual; app: fakeApp; width: 40; height: 40 }

    TestCase {
        name: "PlayerVanish"
        when: windowShown

        function test_vanish_keeps_views_alive() {
            failOnWarning(/TypeError|Unable to assign/);
            compare(music.hasPlayer, true);
            media.player = null; // hasPlayer is still true here
            media.hasPlayer = false;
            compare(visual.trackKey, "");
        }
    }
}
