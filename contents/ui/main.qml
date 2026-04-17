import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import QtQuick.Window

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import org.kde.taskmanager as TaskManager
import org.kde.kitemmodels as KItemModels

PlasmoidItem {
    id: root

    preferredRepresentation: fullRepresentation

    readonly property bool horizontal: Plasmoid.location === PlasmaCore.Types.TopEdge
                                    || Plasmoid.location === PlasmaCore.Types.BottomEdge

    property string activeAppId: ""

    // Font sizes matching the config dropdown (index 0 = default)
    readonly property var fontSizes: [0, 7, 8, 9, 10, 11, 12, 13, 14, 16, 18, 20, 24, 28, 32, 36, 48]
    readonly property int resolvedFontSize: fontSizes[Plasmoid.configuration.fontSize] ?? 0

    // Window aliases: windowId -> user-defined name (session lifetime)
    property var tabAliases: ({})

    function setAlias(winId, alias) {
        var copy = Object.assign({}, tabAliases)
        if (alias === "") {
            delete copy[winId]
        } else {
            copy[winId] = alias
        }
        tabAliases = copy
    }

    function getAlias(winIdList) {
        if (!winIdList || winIdList.length === 0) return ""
        return tabAliases[winIdList[0]] ?? ""
    }

    // Re-assign the filter callback whenever activeAppId changes to force re-evaluation
    onActiveAppIdChanged: {
        var appId = activeAppId
        filteredModel.filterRowCallback = function(sourceRow, sourceParent) {
            if (appId === "") return false
            var idx = tasksModel.index(sourceRow, 0)
            return tasksModel.data(idx, TaskManager.AbstractTasksModel.AppId) === appId
        }
    }

    // Track which tab was last right-clicked for the context menu rename action
    property var lastClickedWinIdList: null
    property string lastClickedWindowTitle: ""

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: "Rename Tab..."
            icon.name: "edit-rename"
            enabled: root.lastClickedWinIdList !== null && root.lastClickedWinIdList.length > 0
            onTriggered: renameWindow.show(root.lastClickedWinIdList, root.lastClickedWindowTitle)
        }
    ]

    Plasmoid.constraintHints: Plasmoid.CanFillArea
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    Layout.fillWidth: horizontal
    Layout.fillHeight: !horizontal
    Layout.minimumWidth: horizontal ? Kirigami.Units.gridUnit * 10 : -1
    Layout.minimumHeight: horizontal ? -1 : Kirigami.Units.gridUnit * 10
    Layout.preferredWidth: horizontal ? filteredModel.count * Plasmoid.configuration.maxTaskWidth : -1
    Layout.preferredHeight: horizontal ? -1 : filteredModel.count * Plasmoid.configuration.maxTaskWidth

    // ── Data layer ──────────────────────────────────────────────────

    TaskManager.TasksModel {
        id: tasksModel
        groupMode: TaskManager.TasksModel.GroupDisabled
        filterByActivity: true
        filterByVirtualDesktop: true
        filterHidden: true
        activity: activityInfo.currentActivity
        virtualDesktop: virtualDesktopInfo.currentDesktop
    }

    TaskManager.ActivityInfo {
        id: activityInfo
    }

    TaskManager.VirtualDesktopInfo {
        id: virtualDesktopInfo
    }

    KItemModels.KSortFilterProxyModel {
        id: filteredModel
        sourceModel: tasksModel
        filterRowCallback: function(sourceRow, sourceParent) {
            return false  // initial: show nothing until an app is focused
        }
    }

    // ── Active task tracking ────────────────────────────────────────

    Timer {
        id: stickyTimer
        interval: Plasmoid.configuration.stickyDelay
        repeat: false
        property string pendingAppId: ""
        onTriggered: {
            root.activeAppId = pendingAppId
        }
    }

    Connections {
        target: tasksModel
        function onActiveTaskChanged() {
            var idx = tasksModel.activeTask
            if (!idx.valid) {
                if (Plasmoid.configuration.stickyDelay > 0) {
                    stickyTimer.pendingAppId = ""
                    stickyTimer.restart()
                } else {
                    root.activeAppId = ""
                }
                return
            }
            var newAppId = tasksModel.data(idx, TaskManager.AbstractTasksModel.AppId)
            if (newAppId !== root.activeAppId) {
                if (Plasmoid.configuration.stickyDelay > 0) {
                    stickyTimer.pendingAppId = newAppId
                    stickyTimer.restart()
                } else {
                    root.activeAppId = newAppId
                }
            }
        }
    }

    // ── Rename dialog ───────────────────────────────────────────────

    Kirigami.ApplicationWindow {
        id: renameWindow
        title: "Rename Tab"
        width: 350
        height: 150
        flags: Qt.Dialog | Qt.WindowStaysOnTopHint
        modality: Qt.ApplicationModal
        visible: false

        property var targetWinId: null
        property string currentTitle: ""

        function show(winIdList, windowTitle) {
            if (!winIdList || winIdList.length === 0) return
            targetWinId = winIdList[0]
            currentTitle = windowTitle
            renameField.text = root.getAlias(winIdList) || windowTitle
            renameField.selectAll()
            visible = true
            renameField.forceActiveFocus()
        }

        function apply() {
            root.setAlias(renameWindow.targetWinId, renameField.text.trim())
            visible = false
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.smallSpacing

            QQC2.Label {
                text: renameWindow.currentTitle
                opacity: 0.6
                elide: Text.ElideRight
                Layout.fillWidth: true
                font: Kirigami.Theme.smallFont
            }

            QQC2.TextField {
                id: renameField
                Layout.fillWidth: true
                placeholderText: "Tab name..."
                onAccepted: renameWindow.apply()
                Keys.onEscapePressed: renameWindow.visible = false
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing

                QQC2.Button {
                    text: "Clear"
                    enabled: root.getAlias([renameWindow.targetWinId]) !== ""
                    onClicked: {
                        root.setAlias(renameWindow.targetWinId, "")
                        renameWindow.visible = false
                    }
                }

                Item { Layout.fillWidth: true }

                QQC2.Button {
                    text: "Cancel"
                    onClicked: renameWindow.visible = false
                }

                QQC2.Button {
                    text: "OK"
                    highlighted: true
                    onClicked: renameWindow.apply()
                }
            }
        }
    }

    // ── Visual layer ────────────────────────────────────────────────

    fullRepresentation: Item {
        id: fullRep


        ListView {
            id: taskList
            orientation: root.horizontal ? ListView.Horizontal : ListView.Vertical
            model: filteredModel
            visible: filteredModel.count > 0
            clip: true
            spacing: 2

            anchors.top: parent.top
            anchors.bottom: parent.bottom

            // Content width for alignment calculation
            readonly property real contentTotalWidth: filteredModel.count * Plasmoid.configuration.maxTaskWidth
                                                     + Math.max(0, filteredModel.count - 1) * spacing

            width: root.horizontal ? Math.min(parent.width, contentTotalWidth) : parent.width

            // Alignment: 0 = left, 1 = center, 2 = right
            x: {
                if (!root.horizontal || width >= parent.width) return 0
                switch (Plasmoid.configuration.tabAlignment) {
                    case 1: return (parent.width - width) / 2
                    case 2: return parent.width - width
                    default: return 0
                }
            }

            delegate: Item {
                id: taskDelegate

                required property var model
                required property int index

                readonly property string displayLabel: {
                    var alias = root.getAlias(taskDelegate.model.WinIdList)
                    return alias !== "" ? alias : (taskDelegate.model.display ?? "")
                }

                width: root.horizontal
                    ? Math.min(Plasmoid.configuration.maxTaskWidth,
                               (taskList.width - (filteredModel.count - 1) * taskList.spacing) / Math.max(1, filteredModel.count))
                    : taskList.width
                height: root.horizontal
                    ? taskList.height
                    : Math.min(Plasmoid.configuration.maxTaskWidth,
                               (taskList.height - (filteredModel.count - 1) * taskList.spacing) / Math.max(1, filteredModel.count))

                Rectangle {
                    anchors.fill: parent
                    radius: 3
                    color: {
                        if (taskDelegate.model.IsActive === true) {
                            return Qt.rgba(Kirigami.Theme.highlightColor.r,
                                           Kirigami.Theme.highlightColor.g,
                                           Kirigami.Theme.highlightColor.b, 0.25)
                        }
                        if (Plasmoid.configuration.alternatingColors) {
                            return taskDelegate.index % 2 === 0
                                ? Plasmoid.configuration.colorA
                                : Plasmoid.configuration.colorB
                        }
                        return "transparent"
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: parent.radius
                        color: delegateMouseArea.containsMouse
                            ? Qt.rgba(Kirigami.Theme.textColor.r,
                                      Kirigami.Theme.textColor.g,
                                      Kirigami.Theme.textColor.b, 0.08)
                            : "transparent"
                        Behavior on color { ColorAnimation { duration: 80 } }
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Kirigami.Units.smallSpacing
                    anchors.rightMargin: Kirigami.Units.smallSpacing
                    spacing: Kirigami.Units.smallSpacing

                    Kirigami.Icon {
                        source: taskDelegate.model.decoration ?? ""
                        Layout.preferredWidth: Kirigami.Units.iconSizes.small
                        Layout.preferredHeight: Kirigami.Units.iconSizes.small
                        Layout.alignment: Qt.AlignVCenter
                    }

                    PlasmaComponents.Label {
                        text: taskDelegate.displayLabel
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        font.family: Plasmoid.configuration.fontFamily || Kirigami.Theme.defaultFont.family
                        font.pointSize: root.resolvedFontSize > 0
                            ? root.resolvedFontSize
                            : Kirigami.Theme.defaultFont.pointSize
                        font.bold: taskDelegate.model.IsActive === true
                    }
                }

                MouseArea {
                    id: delegateMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton

                    onClicked: function(mouse) {
                        var proxyIdx = filteredModel.index(taskDelegate.index, 0)
                        var sourceIdx = filteredModel.mapToSource(proxyIdx)
                        if (mouse.button === Qt.LeftButton) {
                            tasksModel.requestActivate(sourceIdx)
                        } else if (mouse.button === Qt.MiddleButton) {
                            tasksModel.requestClose(sourceIdx)
                        }
                    }
                }

                // Separate MouseArea for right-click: captures context then lets event propagate
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.RightButton
                    onPressed: function(mouse) {
                        root.lastClickedWinIdList = taskDelegate.model.WinIdList
                        root.lastClickedWindowTitle = taskDelegate.model.display ?? ""
                        mouse.accepted = false
                    }
                }

                PlasmaCore.ToolTipArea {
                    anchors.fill: parent
                    active: Plasmoid.configuration.showWindowPreview
                    mainText: taskDelegate.displayLabel
                    subText: taskDelegate.model.AppName ?? ""
                }
            }
        }
    }
}
