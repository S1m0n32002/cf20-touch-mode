import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    property string currentMode: "pen-touch"

    readonly property var modeList: [
        { id: "pen-touch", label: "Pen + Touch",  icon: "input-tablet" },
        { id: "pen",       label: "Pen only",     icon: "draw-freehand" },
        { id: "touch",     label: "Touch only",   icon: "input-touchscreen" },
        { id: "glove",     label: "Gloves",       icon: "input-touchpad" },
        { id: "water",     label: "Rain / Water", icon: "weather-showers" }
    ]

    function modeLabel(modeId) {
        for (var i = 0; i < modeList.length; i++) {
            if (modeList[i].id === modeId) return modeList[i].label;
        }
        return modeId;
    }

    function modeIcon(modeId) {
        for (var i = 0; i < modeList.length; i++) {
            if (modeList[i].id === modeId) return modeList[i].icon;
        }
        return "input-tablet";
    }

    Plasmoid.icon: modeIcon(currentMode)
    toolTipMainText: "CF-20 Touch Mode"
    toolTipSubText: "Active mode: " + modeLabel(currentMode)

    Plasma5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: function(sourceName, data) {
            var stdout = (data["stdout"] || "").trim();
            if (sourceName.indexOf("cat /var/lib/cf20-touch-mode/mode") !== -1) {
                if (stdout !== "") {
                    root.currentMode = stdout;
                }
            }
            disconnectSource(sourceName);
        }
        function exec(cmd) {
            connectSource(cmd);
        }
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: executable.exec("cat /var/lib/cf20-touch-mode/mode 2>/dev/null || echo pen-touch")
    }

    function setMode(modeId) {
        root.currentMode = modeId;
        executable.exec("/usr/bin/cf20-touch-mode " + modeId);
        root.expanded = false;
    }

    fullRepresentation: Item {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 13
        Layout.minimumHeight: Kirigami.Units.gridUnit * 13
        Layout.preferredWidth: Kirigami.Units.gridUnit * 14
        Layout.preferredHeight: col.implicitHeight + Kirigami.Units.largeSpacing * 2

        ColumnLayout {
            id: col
            anchors.fill: parent
            anchors.margins: Kirigami.Units.smallSpacing
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Heading {
                level: 4
                text: "Modalità Touch CF-20"
                Layout.fillWidth: true
            }

            Repeater {
                model: root.modeList
                delegate: PlasmaComponents.Button {
                    Layout.fillWidth: true
                    Layout.minimumHeight: Kirigami.Units.gridUnit * 2.1
                    text: modelData.label
                    icon.name: modelData.icon
                    checkable: true
                    checked: root.currentMode === modelData.id
                    onClicked: root.setMode(modelData.id)
                }
            }
        }
    }
}
