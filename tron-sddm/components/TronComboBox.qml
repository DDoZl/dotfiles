import QtQuick 2.0

// ============================================================
// TronComboBox.qml — Selector desplegable 100% Tron.
// Sustituye al ComboBox nativo de SDDM (fondo blanco heredado
// del estilo del sistema). Control total: oscuro, semitrans-
// parente, bordes cian y texto naranja en hover/selección.
// ============================================================
Item {
    id: root
    width: 260
    height: 40
    z: 100 // Mantiene la lista siempre por encima del resto

    // API para conectar con SDDM
    property variant model
    property int currentIndex: 0
    signal valueChanged(int id)

    // Rol "name" de SessionModel (SDDM 0.21):
    // DirectoryRole=UserRole+1, FileRole=+2, TypeRole=+3, NameRole=+4
    readonly property int nameRole: Qt.UserRole + 4

    // Texto mostrado: sesión seleccionada, o guía "Escritorio" si no hay
    property string currentText: {
        if (!root.model) return "Escritorio"
        var t = root.model.data(root.model.index(root.currentIndex, 0), root.nameRole)
        return t ? t : "Escritorio"
    }

    // Botón principal (antes de desplegar)
    Rectangle {
        id: mainButton
        anchors.fill: parent
        color: "transparent"
        // UX: borde naranja si la lista está abierta, cian si cerrada
        border.color: dropdown.visible ? config.orange : config.cyan
        border.width: dropdown.visible ? 2 : 1
        radius: 4

        Text {
            anchors.centerIn: parent
            text: root.currentText
            // Guía en gris, sesión real en cian
            color: root.currentText === "Escritorio" ? config.inactive : config.cyan
            font.family: config.font
        }

        MouseArea {
            anchors.fill: parent
            onClicked: dropdown.visible = !dropdown.visible
        }
    }

    // Lista desplegable
    Rectangle {
        id: dropdown
        width: parent.width
        // Altura dinámica: crece según las sesiones, máximo 120px
        height: Math.min(listView.count * 40, 120)
        anchors.top: mainButton.bottom
        anchors.topMargin: 5
        color: Qt.rgba(20/255, 20/255, 20/255, 0.9) // fondo oscuro 90%
        border.color: config.cyan
        border.width: 1
        radius: 4
        visible: false

        ListView {
            id: listView
            anchors.fill: parent
            model: root.model
            clip: true

            delegate: Rectangle {
                width: listView.width
                height: 40
                // Hover: iluminación suave en cian
                color: delegateMouse.containsMouse ? Qt.rgba(0, 255, 255, 0.1) : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: model.name
                    // Seleccionado → naranja
                    color: root.currentIndex === index ? config.orange : config.text
                    font.family: config.font
                }

                MouseArea {
                    id: delegateMouse
                    anchors.fill: parent
                    hoverEnabled: true

                    onClicked: {
                        root.currentIndex = index
                        root.valueChanged(index)
                        dropdown.visible = false // cierra al elegir
                    }
                }
            }
        }
    }
}
