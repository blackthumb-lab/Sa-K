import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

PanelWindow {
    id: root
    anchors.top: true; anchors.left: true; margins.top: 42; margins.left: 16
    implicitWidth: 460; implicitHeight: 495; color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay; WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    property string accent1: "#89b4fa"; property string accent2: "#f38ba8"
    property string trackTitle: "Loading..."; property string trackArtist: ""; property string playState: "stop"
    property real elapsed: 0; property real duration: 1; property string coverPath: ""
    property string sinkName: "PipeWire"; property string activePreset: "Flat"
    property var gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    readonly property var bands: ["31", "63", "125", "250", "500", "1k", "2k", "4k", "8k", "16k"]
    readonly property var presets: ["Flat", "Bass", "Treble", "Vocal", "Pop", "Rock", "Jazz", "Classic"]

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
                    root.coverPath = d.cover || ""; root.sinkName = d.sink || "PipeWire"; root.activePreset = d.preset || "Flat"
                    if (d.gains && d.gains.length === 10) { root.gains = d.gains; eqCanvas.requestPaint() }
                } catch (e) {}
            }
        }
    }
    Process { id: actionProc }
    function runCmd(args) { actionProc.command = args; actionProc.running = true }
    Timer { interval: 450; running: true; repeat: true; triggeredOnStart: true; onTriggered: statusProc.running = true }

    Rectangle {
        anchors.fill: parent; color: "#ee0d0d0d"; border.color: root.accent2; border.width: 1; focus: true
        Keys.onEscapePressed: Qt.quit()
        Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; height: 2; color: root.accent1 }
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 14; spacing: 12
            RowLayout {
                Layout.fillWidth: true
                Text { text: "$ mpd --eq-cockpit"; color: root.accent1; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 12; font.bold: true }
                Item { Layout.fillWidth: true }
                Text { text: "[ESC / X]"; color: root.accent2; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11; MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Qt.quit() } }
            }
            Rectangle {
                Layout.fillWidth: true; height: 158; color: "#141414"; border.color: "#2a2a2a"; border.width: 1
                RowLayout {
                    anchors.fill: parent; anchors.margins: 10; spacing: 12
                    Rectangle {
                        width: 118; height: 118; color: "#090909"; border.color: root.accent1; border.width: 1; clip: true
                        Image { anchors.fill: parent; anchors.margins: 2; source: root.coverPath !== "" ? "file://" + root.coverPath : ""; fillMode: Image.PreserveAspectCrop; visible: root.coverPath !== "" }
                        Text { anchors.centerIn: parent; visible: root.coverPath === ""; text: "╔═════╗\n║ ◉ ♪ ║\n╚═════╝"; color: root.accent1; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 13; horizontalAlignment: Text.AlignHCenter }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true; Layout.fillHeight: true; spacing: 5
                        Text { Layout.fillWidth: true; text: root.trackTitle; color: "#eaeaea"; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 13; font.bold: true; elide: Text.ElideRight }
                        Text { Layout.fillWidth: true; text: "BY " + root.trackArtist; color: root.accent1; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11; elide: Text.ElideRight }
                        Rectangle {
                            Layout.fillWidth: true; height: 20; color: "#0d0d0d"; border.color: "#262626"; border.width: 1
                            Text { anchors.verticalCenter: parent.verticalCenter; anchors.left: parent.left; anchors.leftMargin: 6; anchors.right: parent.right; anchors.rightMargin: 6; text: "OUT :: " + root.sinkName; color: "#a6adc8"; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10; elide: Text.ElideRight }
                        }
                        Item {
                            Layout.fillWidth: true; height: 14
                            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 3; color: "#262626"; Rectangle { width: Math.min(parent.width, parent.width * (root.elapsed / root.duration)); height: parent.height; color: root.accent1 } }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: mouse => { root.runCmd(["mpc", "seek", Math.max(0, Math.min(100, Math.round((mouse.x / width) * 100))) + "%"]) } }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: root.fmtTime(root.elapsed); color: "#888888"; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
                            Item { Layout.fillWidth: true }
                            Text { text: root.fmtTime(root.duration); color: "#888888"; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10 }
                        }
                        RowLayout {
                            Layout.alignment: Qt.AlignHCenter; spacing: 14
                            Rectangle { width: 42; height: 24; color: "#0d0d0d"; border.color: "#333333"; border.width: 1; Text { anchors.centerIn: parent; text: "|◀"; color: "#eaeaea"; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11 } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.runCmd(["mpc", "prev"]) } }
                            Rectangle { width: 52; height: 24; color: root.accent1; Text { anchors.centerIn: parent; text: root.playState === "play" ? "❚❚" : "▶"; color: "#0d0d0d"; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 12; font.bold: true } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.runCmd(["mpc", "toggle"]) } }
                            Rectangle { width: 42; height: 24; color: "#0d0d0d"; border.color: "#333333"; border.width: 1; Text { anchors.centerIn: parent; text: "▶|"; color: "#eaeaea"; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11 } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.runCmd(["mpc", "next"]) } }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true; Layout.fillHeight: true; color: "#141414"; border.color: "#2a2a2a"; border.width: 1
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 10; spacing: 8
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Equalizer [10-Band]"; color: "#eaeaea"; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 12; font.bold: true }
                        Item { Layout.fillWidth: true }
                        Text { text: "Saved :: " + root.activePreset; color: root.accent1; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 11 }
                    }
                    Item {
                        Layout.fillWidth: true; Layout.fillHeight: true
                        Canvas {
                            id: eqCanvas; anchors.fill: parent
                            onPaint: {
                                let ctx = getContext("2d"); ctx.clearRect(0, 0, width, height)
                                let colW = width / 10; let topPad = 14; let usableH = height - 34
                                ctx.strokeStyle = "#262626"; ctx.lineWidth = 1; ctx.beginPath(); ctx.moveTo(0, topPad + usableH / 2); ctx.lineTo(width, topPad + usableH / 2); ctx.stroke()
                                ctx.strokeStyle = root.accent2; ctx.lineWidth = 2; ctx.beginPath()
                                for (let i = 0; i < 10; i++) { let g = root.gains[i] || 0; let x = colW * i + colW / 2; let y = topPad + ((12 - g) / 24.0) * usableH; if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y) }
                                ctx.stroke()
                            }
                        }
                        Row {
                            anchors.fill: parent
                            Repeater {
                                model: 10
                                Item {
                                    width: parent.width / 10; height: parent.height
                                    property real gVal: root.gains[index] || 0; property real norm: (12 - gVal) / 24.0
                                    Text { anchors.top: parent.top; anchors.horizontalCenter: parent.horizontalCenter; text: (gVal > 0 ? "+" : "") + gVal.toFixed(0); color: gVal === 0 ? "#666666" : root.accent1; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 9 }
                                    Rectangle {
                                        anchors.horizontalCenter: parent.horizontalCenter; y: 14; width: 4; height: parent.height - 34; color: "#242424"
                                        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: Math.max(2, parent.height * ((gVal + 12) / 24.0)); color: root.accent1 }
                                        Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: Math.max(0, Math.min(parent.height - 8, parent.height * norm - 4)); width: 10; height: 8; color: "#eaeaea"; border.color: root.accent2; border.width: 1 }
                                    }
                                    Text { anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter; text: root.bands[index]; color: "#888888"; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 9 }
                                    MouseArea {
                                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                        function updateFromY(my) { let rel = Math.max(0, Math.min(1, (my - 14) / (height - 34))); let db = Math.round((12 - rel * 24) * 2) / 2; let copy = root.gains.slice(); copy[index] = db; root.gains = copy; root.activePreset = "Custom"; eqCanvas.requestPaint(); root.runCmd(["/home/xander/.local/bin/media-eq-ctl", "set-band", String(index), String(db)]) }
                                        onPressed: mouse => updateFromY(mouse.y); onPositionChanged: mouse => { if (pressed) updateFromY(mouse.y) }
                                    }
                                }
                            }
                        }
                    }
                    GridLayout {
                        Layout.fillWidth: true; columns: 4; rowSpacing: 5; columnSpacing: 5
                        Repeater {
                            model: root.presets
                            Rectangle {
                                Layout.fillWidth: true; height: 24; color: root.activePreset === modelData ? root.accent1 : "#0d0d0d"; border.color: root.activePreset === modelData ? root.accent1 : "#2e2e2e"; border.width: 1
                                Text { anchors.centerIn: parent; text: modelData; color: root.activePreset === modelData ? "#0d0d0d" : "#cdd6f4"; font.family: "JetBrainsMono Nerd Font"; font.pixelSize: 10; font.bold: root.activePreset === modelData }
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.activePreset = modelData; root.runCmd(["/home/xander/.local/bin/media-eq-ctl", "preset", modelData]); statusProc.running = true } }
                            }
                        }
                    }
                }
            }
        }
    }
}
