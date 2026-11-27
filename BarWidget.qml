import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

Rectangle {
    id: root
    property QtObject bar: null
    property string moduleName: "io.github.kjubas.radio-medved"
    property var settings: ({})

    implicitWidth: 28
    implicitHeight: 24
    radius: 8

    property bool isPlaying: false
    property bool popupOpen: false
    property int volume: 80
    property string trackTitle: "Radio Medved"
    property string trackArtist: "Прямой эфир"
    property string coverUrl: ""
    readonly property string streamUrl: "https://air.radiomedved.ru/rm320_main"
    readonly property string apiUrl: "https://radiomedved.ru/api/now-playing"
    readonly property string siteUrl: "https://radiomedved.ru/"
    readonly property string localBearIcon: Qt.resolvedUrl("bear.png").toString()
    readonly property string ipcSocket: "/tmp/radiomedved.sock"

    color: root.popupOpen || root.isPlaying ? Qt.rgba(166/255, 227/255, 161/255, 0.18) : "transparent"
    border.width: root.isPlaying ? 1 : 0
    border.color: "#a6e3a1"

    Behavior on color { ColorAnimation { duration: 150 } }

    function close() { root.popupOpen = false; }

    function applyVolume(val) {
        var clamped = Math.max(0, Math.min(100, Math.round(val)));
        root.volume = clamped;
        if (root.isPlaying) {
            volProc.command = ["bash", "-c", "echo '{ \"command\": [\"set_property\", \"volume\", " + clamped + "] }' | socat - " + root.ipcSocket + " >/dev/null 2>&1"];
            volProc.running = false;
            volProc.running = true;
        }
    }

    function fetchNowPlaying() {
        var xhr = new XMLHttpRequest();
        xhr.open("GET", root.apiUrl + "?t=" + Date.now());
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE && xhr.status === 200) {
                try {
                    var data = JSON.parse(xhr.responseText);
                    if (data.title) root.trackTitle = data.title;
                    if (data.artist) root.trackArtist = data.artist;
                    if (data.cover) root.coverUrl = data.cover;
                } catch (e) {}
            }
        };
        xhr.send();
    }

    Component.onCompleted: fetchNowPlaying()
    Component.onDestruction: radioProc.running = false

    Timer { interval: 10000; running: root.popupOpen || root.isPlaying; repeat: true; onTriggered: root.fetchNowPlaying() }
    Process { id: volProc }
    Process {
        id: radioProc
        command: ["mpv", "--no-video", "--force-window=no", "--no-ytdl", "--cache=yes", "--cache-secs=2", "--network-timeout=5", "--volume=" + root.volume, "--input-ipc-server=" + root.ipcSocket, root.streamUrl]
        onExited: (code) => { if (root.isPlaying) restartTimer.start(); }
    }
    Timer { id: restartTimer; interval: 800; repeat: false; onTriggered: { if (root.isPlaying) { radioProc.running = false; radioProc.running = true; } } }
    Process { id: webProc; command: ["xdg-open", root.siteUrl] }

    Image { id: bearImg; anchors.centerIn: parent; width: 18; height: 18; source: root.localBearIcon; fillMode: Image.PreserveAspectFit; smooth: true; visible: status === Image.Ready }
    Text { anchors.centerIn: parent; text: "🐻"; font.pixelSize: 15; visible: bearImg.status !== Image.Ready }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true
        onEntered: if (!root.isPlaying && !root.popupOpen) root.color = Qt.rgba(255, 255, 255, 0.08)
        onExited: if (!root.isPlaying && !root.popupOpen) root.color = "transparent"
        onWheel: (wheel) => root.applyVolume(root.volume + (wheel.angleDelta.y > 0 ? 5 : -5))
        onClicked: (mouse) => {
            if (mouse.button === Qt.LeftButton) { root.popupOpen = !root.popupOpen; if (root.popupOpen) root.fetchNowPlaying(); }
            else if (mouse.button === Qt.RightButton) { webProc.running = false; webProc.running = true; }
        }
    }
    PopupCard {
        id: popup
        anchorItem: root
        bar: root.bar
        owner: root
        open: root.popupOpen
        contentWidth: 270
        contentHeight: 270
        padding: 14

        Column {
            anchors.fill: parent
            spacing: 7

            Rectangle {
                width: 104; height: 104; radius: 10; color: "#11111b"; border.width: 1; border.color: "#313244"
                anchors.horizontalCenter: parent.horizontalCenter; clip: true
                Image { id: coverImg; anchors.fill: parent; source: root.coverUrl; fillMode: Image.PreserveAspectCrop; smooth: true; visible: status === Image.Ready }
                Image { anchors.centerIn: parent; width: 52; height: 52; source: root.localBearIcon; fillMode: Image.PreserveAspectFit; visible: coverImg.status !== Image.Ready }
            }

            Text { width: parent.width; text: root.trackTitle; color: Commons.Color.foreground; font.pixelSize: 13; font.bold: true; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight }
            Text { width: parent.width; text: root.trackArtist; color: Commons.Color.foreground; opacity: 0.72; font.pixelSize: 11; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight }

            Row {
                width: parent.width; height: 32; spacing: 8

                Rectangle {
                    id: playBtn
                    width: 44; height: 32; radius: 8
                    color: btnArea.containsMouse ? "#45475a" : "#313244"
                    border.width: 1; border.color: root.isPlaying ? "#a6e3a1" : "#45475a"
                    Text { anchors.centerIn: parent; text: root.isPlaying ? "■" : "▶"; color: root.isPlaying ? "#a6e3a1" : "#cdd6f4"; font.pixelSize: 14 }
                    MouseArea {
                        id: btnArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.isPlaying = !root.isPlaying; restartTimer.stop(); radioProc.running = false;
                            if (root.isPlaying) { radioProc.running = true; root.fetchNowPlaying(); }
                        }
                    }
                }

                Rectangle {
                    width: parent.width - playBtn.width - 8; height: 32; radius: 8
                    color: "#313244"; border.width: 1; border.color: volArea.containsMouse || volArea.pressed ? "#a6e3a1" : "#45475a"

                    Rectangle {
                        id: sliderTrack
                        anchors.verticalCenter: parent.verticalCenter; anchors.left: parent.left; anchors.right: volLabel.left
                        anchors.leftMargin: 10; anchors.rightMargin: 8; height: 6; radius: 3; color: "#1e1e2e"
                        Rectangle { width: parent.width * (root.volume / 100); height: parent.height; radius: 3; color: root.isPlaying ? "#a6e3a1" : "#89b4fa" }
                        Rectangle { width: 12; height: 12; radius: 6; anchors.verticalCenter: parent.verticalCenter; x: Math.max(0, Math.min(parent.width - width, parent.width * (root.volume / 100) - width / 2)); color: "#cdd6f4" }
                    }

                    Text { id: volLabel; anchors.verticalCenter: parent.verticalCenter; anchors.right: parent.right; anchors.rightMargin: 8; width: 30; horizontalAlignment: Text.AlignRight; text: root.volume + "%"; color: "#cdd6f4"; font.pixelSize: 10; font.bold: true }

                    MouseArea {
                        id: volArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        function updateFromMouse(mx) { var pos = mapToItem(sliderTrack, mx, 0); root.applyVolume((pos.x / sliderTrack.width) * 100); }
                        onPressed: (m) => updateFromMouse(m.x)
                        onPositionChanged: (m) => { if (pressed) updateFromMouse(m.x); }
                        onWheel: (w) => root.applyVolume(root.volume + (w.angleDelta.y > 0 ? 5 : -5))
                    }
                }
            }

            Text {
                width: parent.width; text: "Спасибо https://radiomedved.ru/"; color: Commons.Color.foreground; opacity: 0.55; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { webProc.running = false; webProc.running = true; } }
            }
        }
    }
}
