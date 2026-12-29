import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

PanelWindow {
    id: root
    anchors.top: true; anchors.left: true; margins.top: 40; margins.left: 120
    implicitWidth: 430; implicitHeight: Math.max(262, 234 + lyricBox.height); color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay; WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    property string accent1: "#89b4fa"; property string accent2: "#f38ba8"
    property string trackTitle: "Loading..."; property string trackArtist: ""; property string playState: "stop"
    property real elapsed: 0; property real duration: 1; property string coverPath: ""
    property string sinkName: "PipeWire"; property string currentLyric: ""
    readonly property string uiFont: "Iosevka Nerd Font Propo"

    function fmtTime(sec) { let s = Math.max(0, Math.floor(sec)); let m = Math.floor(s / 60); let r = s % 60; return (m < 10 ? "0" : "") + m + ":" + (r < 10 ? "0" : "") + r }

    Process {
        id: statusProc
        command: ["/home/xander/.local/bin/media-eq-ctl", "status"]
        stdout: SplitParser {
            onRead: data => {
                try {
                    let d = JSON.parse(data)
                    root.accent1 = d.accent1 || root.accent1; root.accent2 = d.accent2 || root.accent2
                    root.trackTitle = d.title || "No Track Playing"; root.trackArtist = d.artist || ""
                    root.playState = d.state || "stop"; root.elapsed = d.elapsed || 0; root.duration = Math.max(1, d.duration || 1)
                    root.coverPath = d.cover || ""; root.sinkName = d.sink || "PipeWire"; root.currentLyric = d.lyric || ""
                } catch (e) {}
            }
        }
    }
    Process { id: actionProc }
    function runCmd(args) { actionProc.command = args; actionProc.running = true }
    Timer { interval: 400; running: true; repeat: true; triggeredOnStart: true; onTriggered: statusProc.running = true }

    Rectangle {
        id: card
        width: parent.width; height: parent.height
        y: -14; opacity: 0
        color: "#730d0d0d"; border.color: root.accent2; border.width: 1; focus: true
        Keys.onEscapePressed: Qt.quit()

        Component.onCompleted: { enterAnim.start() }
        ParallelAnimation {
            id: enterAnim
            NumberAnimation { target: card; property: "y"; from: -14; to: 0; duration: 220; easing.type: Easing.OutCubic }
            NumberAnimation { target: card; property: "opacity"; from: 0; to: 1; duration: 200; easing.type: Easing.OutQuad }
        }

        Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; height: 2; color: root.accent2 }

        ColumnLayout {
            anchors.fill: parent; anchors.margins: 12; spacing: 8
            RowLayout {
                Layout.fillWidth: true
                Text { text: "✦  mpd --now-playing"; color: root.accent1; font.family: root.uiFont; font.pixelSize: 12; font.bold: true }
                Item { Layout.fillWidth: true }
                Text {
                    text: "[ESC]"; color: root.accent2; font.family: root.uiFont; font.pixelSize: 11
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() }
                }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.fillHeight: true; color: "#4d0d0d0d"; border.color: Qt.rgba(1, 1, 1, 0.14); border.width: 1
                RowLayout {
                    anchors.fill: parent; anchors.margins: 10; spacing: 12
                    Rectangle {
                        width: 116; height: 116; color: "#59090909"; border.color: root.accent2; border.width: 1; clip: true
                        Image {
                            id: coverImg
                            anchors.fill: parent; anchors.margins: 2; cache: false
                            source: root.coverPath !== "" ? "file://" + root.coverPath : ""
                            fillMode: Image.PreserveAspectCrop; visible: root.coverPath !== ""
                            onSourceChanged: { opacity = 0; coverFade.start() }
                            NumberAnimation { id: coverFade; target: coverImg; property: "opacity"; from: 0; to: 1; duration: 220 }
                        }
                        Text { anchors.centerIn: parent; visible: root.coverPath === ""; text: "╔═════╗\n║ ◉ ♪ ║\n╚═════╝"; color: root.accent1; font.family: root.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignHCenter }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true; Layout.fillHeight: true; spacing: 4
                        Text { Layout.fillWidth: true; text: root.trackTitle; color: "#eff2fa"; font.family: root.uiFont; font.pixelSize: 14; font.bold: true; elide: Text.ElideRight }
                        Text { Layout.fillWidth: true; text: "BY " + root.trackArtist; color: root.accent1; font.family: root.uiFont; font.pixelSize: 12; elide: Text.ElideRight }
                        Rectangle {
                            Layout.fillWidth: true; height: 20; color: "#660d0d0d"; border.color: Qt.rgba(1, 1, 1, 0.12); border.width: 1
                            Text { anchors.verticalCenter: parent.verticalCenter; anchors.left: parent.left; anchors.leftMargin: 6; anchors.right: parent.right; anchors.rightMargin: 6; text: "OUT :: " + root.sinkName; color: "#cdd6f4"; font.family: root.uiFont; font.pixelSize: 11; elide: Text.ElideRight }
                        }
                        Item {
                            Layout.fillWidth: true; height: 14
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 3; color: "#33ffffff"
                                Rectangle {
                                    width: Math.min(parent.width, parent.width * (root.elapsed / root.duration)); height: parent.height; color: root.accent1
                                    Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutQuad } }
                                }
                            }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: mouse => { root.runCmd(["mpc", "seek", Math.max(0, Math.min(100, Math.round((mouse.x / width) * 100))) + "%"]) } }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: root.fmtTime(root.elapsed); color: "#bac2de"; font.family: root.uiFont; font.pixelSize: 11 }
                            Item { Layout.fillWidth: true }
                            Text { text: root.fmtTime(root.duration); color: "#bac2de"; font.family: root.uiFont; font.pixelSize: 11 }
                        }
                        RowLayout {
                            Layout.alignment: Qt.AlignHCenter; spacing: 14
                            Rectangle {
                                width: 42; height: 24; color: prevMa.containsMouse ? root.accent2 : "#660d0d0d"; border.color: root.accent2; border.width: 1
                                Behavior on color { ColorAnimation { duration: 140 } }
                                Text { anchors.centerIn: parent; text: "|◀"; color: prevMa.containsMouse ? "#0d0d0d" : root.accent1; font.family: root.uiFont; font.pixelSize: 12 }
                                MouseArea { id: prevMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.runCmd(["mpc", "prev"]) }
                            }
                            Rectangle {
                                width: 52; height: 24; color: root.accent1; scale: playMa.pressed ? 0.93 : 1.0
                                Behavior on scale { NumberAnimation { duration: 100 } }
                                Text { anchors.centerIn: parent; text: root.playState === "play" ? "❚❚" : "▶"; color: "#0d0d0d"; font.family: root.uiFont; font.pixelSize: 13; font.bold: true }
                                MouseArea { id: playMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.runCmd(["mpc", "toggle"]) }
                            }
                            Rectangle {
                                width: 42; height: 24; color: nextMa.containsMouse ? root.accent2 : "#660d0d0d"; border.color: root.accent2; border.width: 1
                                Behavior on color { ColorAnimation { duration: 140 } }
                                Text { anchors.centerIn: parent; text: "▶|"; color: nextMa.containsMouse ? "#0d0d0d" : root.accent1; font.family: root.uiFont; font.pixelSize: 12 }
                                MouseArea { id: nextMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.runCmd(["mpc", "next"]) }
                            }
                        }
                    }
                }
            }

            Rectangle {
                id: lyricBox
                Layout.fillWidth: true; height: Math.max(38, lyricTxt.implicitHeight + 12); color: "#4d0d0d0d"; border.color: Qt.rgba(1, 1, 1, 0.14); border.width: 1
                Text {
                    id: lyricTxt
                    anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                    verticalAlignment: Text.AlignVCenter; horizontalAlignment: Text.AlignHCenter
                    text: root.currentLyric !== "" ? root.currentLyric : "♪  [ no synced .lrc ]"
                    color: root.currentLyric !== "" ? root.accent1 : "#7f849c"
                    font.family: root.uiFont; font.pixelSize: 12; font.bold: root.currentLyric !== ""
                    wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight
                    onTextChanged: { opacity = 0.25; lyrFade.start() }
                    NumberAnimation { id: lyrFade; target: lyricTxt; property: "opacity"; from: 0.25; to: 1.0; duration: 180 }
                }
            }
        }
    }
}
