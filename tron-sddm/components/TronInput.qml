import QtQuick 2.0

// ============================================================
// TronInput.qml — Campo de texto personalizado estilo Tron.
// Sustituye a QtQuick.Controls (no instalado): FocusScope +
// TextInput nativo con control total del borde neón.
// ============================================================
FocusScope {
    id: root
    width: 260
    height: 40

    // API expuesta para Main.qml
    property alias text: input.text
    property alias echoMode: input.echoMode
    property string placeholderText: ""
    signal accepted() // Se emite al presionar Enter

    // Marco: cian en reposo, naranja al recibir foco (feedback UX)
    Rectangle {
        anchors.fill: parent
        color: config.surface
        radius: 4

        border.color: root.activeFocus ? config.orange : config.cyan
        border.width: root.activeFocus ? parseInt(config.borderW) : 1

        // Transición suave simulando encendido de luces neón
        Behavior on border.color { ColorAnimation { duration: 200 } }
        Behavior on border.width { NumberAnimation { duration: 200 } }
    }

    // Placeholder: solo visible si está vacío y sin foco
    Text {
        text: root.placeholderText
        color: config.inactive
        anchors.fill: parent
        anchors.leftMargin: 10
        verticalAlignment: Text.AlignVCenter
        visible: input.text === "" && !input.activeFocus
        font.family: config.font
    }

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        verticalAlignment: TextInput.AlignVCenter
        color: config.text
        font.family: config.font
        focus: true
        clip: true

        // Enter → señal accepted() para lanzar el login
        onAccepted: root.accepted()
    }
}
