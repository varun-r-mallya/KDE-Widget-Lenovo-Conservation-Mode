import QtQuick
import QtQuick.Controls
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as Plasma5Support

PlasmoidItem {
    id: root
    width: 220
    height: 120

    property string modeState: "unknown"
    property string lastError: ""
    property var callbacks: ({})
    readonly property int compactIconSize: 14
    readonly property int compactFontSize: 10

    Plasma5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []

        onNewData: function(sourceName, data) {
            executable.disconnectSource(sourceName)
            var callback = root.callbacks[sourceName]
            delete root.callbacks[sourceName]
            if (!callback) {
                return
            }

            var exitCode = Number(data["exit code"])
            var stdout = String(data["stdout"] || "").trim()
            var stderr = String(data["stderr"] || "").trim()
            callback(exitCode, stdout, stderr)
        }
    }

    function runAction(args, onSuccess) {
        var cmd = "/usr/local/bin/lenovo-conservation-mode " + args.join(" ")
        callbacks[cmd] = function(exitCode, stdout, stderr) {
            if (exitCode === 0 && stdout.length > 0) {
                lastError = ""
                onSuccess(stdout)
            } else if (exitCode === 0 && args[0] === "toggle") {
                refreshState()
            } else {
                lastError = stderr.length > 0 ? stderr : "Command failed"
            }
        }
        executable.connectSource(cmd)
    }

    function refreshState() {
        runAction(["status"], function(out) {
            modeState = out
        })
    }

    Plasmoid.icon: modeState === "on" ? "battery-060" : (modeState === "off" ? "battery-100" : "battery-missing")
    Plasmoid.title: "Conservation Mode"
    Plasmoid.status: PlasmaCore.Types.ActiveStatus

    compactRepresentation: ToolButton {
        text: modeState === "on" ? "ON" : (modeState === "off" ? "OFF" : "?")
        display: AbstractButton.TextBesideIcon
        icon.name: modeState === "on" ? "battery-060" : (modeState === "off" ? "battery-100" : "battery-missing")
        icon.width: root.compactIconSize
        icon.height: root.compactIconSize
        font.pixelSize: root.compactFontSize
        padding: 2
        leftPadding: 4
        rightPadding: 4
        topPadding: 1
        bottomPadding: 1
        flat: true
        onClicked: {
            root.runAction(["toggle"], function(out) {
                root.modeState = out
            })
        }
    }

    fullRepresentation: Column {
        spacing: 8
        anchors.fill: parent
        anchors.margins: 12

        Label {
            text: "Conservation mode: " + root.modeState
        }

        Row {
            spacing: 8
            Button {
                text: "Refresh"
                onClicked: root.refreshState()
            }
            Button {
                text: "Toggle"
                onClicked: {
                    root.runAction(["toggle"], function(out) {
                        root.modeState = out
                    })
                }
            }
        }

        Label {
            visible: root.lastError.length > 0
            color: "tomato"
            text: root.lastError
            wrapMode: Text.Wrap
        }
    }

    Component.onCompleted: refreshState()
}
