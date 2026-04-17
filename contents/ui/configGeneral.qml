import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: configPage

    property string cfg_fontFamily
    property alias cfg_fontSize: fontSizeCombo.currentIndex
    property alias cfg_alternatingColors: altColorCheck.checked
    property alias cfg_colorA: colorAField.text
    property alias cfg_colorB: colorBField.text
    property alias cfg_showWindowPreview: previewCheck.checked
    property alias cfg_maxTaskWidth: maxWidthSpinner.value
    property alias cfg_stickyDelay: stickySpinner.value
    property alias cfg_tabAlignment: alignmentCombo.currentIndex

    // Build system font list on load
    readonly property var fontSizes: [0, 7, 8, 9, 10, 11, 12, 13, 14, 16, 18, 20, 24, 28, 32, 36, 48]

    Kirigami.FormLayout {

        // ── Font ────────────────────────────────────────────────────

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Font"
        }

        QQC2.ComboBox {
            id: fontCombo
            Kirigami.FormData.label: "Font family:"
            editable: true
            model: Qt.fontFamilies()

            Component.onCompleted: {
                if (cfg_fontFamily === "") {
                    currentIndex = -1
                    editText = ""
                } else {
                    var idx = find(cfg_fontFamily)
                    if (idx >= 0) {
                        currentIndex = idx
                    } else {
                        editText = cfg_fontFamily
                    }
                }
            }

            onCurrentTextChanged: {
                cfg_fontFamily = currentText
            }

            onEditTextChanged: {
                if (editText !== currentText) {
                    cfg_fontFamily = editText
                }
            }
        }

        QQC2.Button {
            text: "Reset to default"
            visible: cfg_fontFamily !== ""
            onClicked: {
                cfg_fontFamily = ""
                fontCombo.currentIndex = -1
                fontCombo.editText = ""
            }
        }

        QQC2.ComboBox {
            id: fontSizeCombo
            Kirigami.FormData.label: "Font size:"
            model: configPage.fontSizes.map(function(s) { return s === 0 ? "Default" : s + " pt" })
        }

        // ── Appearance ──────────────────────────────────────────────

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Appearance"
        }

        QQC2.CheckBox {
            id: altColorCheck
            Kirigami.FormData.label: "Alternating row colors:"
            text: "Enable"
        }

        QQC2.TextField {
            id: colorAField
            Kirigami.FormData.label: "Even row color:"
            placeholderText: "#AARRGGBB"
            enabled: altColorCheck.checked
        }

        QQC2.TextField {
            id: colorBField
            Kirigami.FormData.label: "Odd row color:"
            placeholderText: "#AARRGGBB"
            enabled: altColorCheck.checked
        }

        QQC2.ComboBox {
            id: alignmentCombo
            Kirigami.FormData.label: "Tab alignment:"
            model: ["Left", "Center", "Right"]
        }

        QQC2.SpinBox {
            id: maxWidthSpinner
            Kirigami.FormData.label: "Max task width (px):"
            from: 50
            to: 600
            stepSize: 10
        }

        // ── Behavior ────────────────────────────────────────────────

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: "Behavior"
        }

        QQC2.CheckBox {
            id: previewCheck
            Kirigami.FormData.label: "Window preview:"
            text: "Show thumbnail on hover"
        }

        QQC2.SpinBox {
            id: stickySpinner
            Kirigami.FormData.label: "Sticky delay (ms):"
            from: 0
            to: 5000
            stepSize: 100
            textFromValue: function(value) {
                return value === 0 ? "Instant" : value.toString() + " ms"
            }
        }
    }
}
