import QtQuick 2.0
import QtQuick.Window 2.0
import SddmComponents 2.0
import "Components"

// ============================================================
// Main.qml — Orquestador del tema tron-legacy.
// Fondo vectorial + tarjeta central responsiva + ListView de
// usuarios + login con foco automático y feedback neón.
// ============================================================
Rectangle {
    id: root
    width: Screen.width
    height: Screen.height
    color: config.bg

    // Usuario que intentará iniciar sesión
    property string selectedUser: ""

    // Fondo vectorial escalable sin deformación (requisito 1)
    Image {
        anchors.fill: parent
        source: config.background
        fillMode: Image.PreserveAspectCrop
        opacity: 0.8
    }

    // Tarjeta central: contenido centrado para cualquier resolución (requisito 6)
    Rectangle {
        id: loginCard
        width: parseInt(config.cardW)
        height: 550
        anchors.centerIn: parent
        color: Qt.rgba(20/255, 20/255, 20/255, 0.85)
        radius: 4
        border.color: config.cyan
        border.width: parseInt(config.borderW)

        Column {
            anchors.centerIn: parent
            width: parent.width - 60
            spacing: 20

            // ── Reloj digital neón (24h) ──
            Text {
                id: clockText
                anchors.horizontalCenter: parent.horizontalCenter
                color: config.cyan
                font.pixelSize: 48
                font.family: config.font
                font.bold: true

                Timer {
                    interval: 1000
                    running: true
                    repeat: true
                    onTriggered: clockText.text = new Date().toLocaleTimeString(Qt.locale(), "hh:mm:ss")
                }
                Component.onCompleted: clockText.text = new Date().toLocaleTimeString(Qt.locale(), "hh:mm:ss")
            }

            Text {
                text: "BIENVENIDO, USUARIO"
                anchors.horizontalCenter: parent.horizontalCenter
                color: config.cyan
                font.pixelSize: 18
                font.family: config.font
                font.letterSpacing: 2
            }

            // ── Lista visual de usuarios (requisito 2) ──
            ListView {
                id: userList
                width: parent.width
                height: Math.min(150, userModel.count * 45) // crece con el nº de usuarios
                clip: true
                model: userModel
                spacing: 5

                delegate: Rectangle {
                    width: userList.width
                    height: 40
                    radius: 4
                    // Feedback: fondo naranja sutil si está seleccionado (requisito 4)
                    color: ListView.isCurrentItem ? Qt.rgba(255/255, 153/255, 0/255, 0.1) : "transparent"
                    border.color: ListView.isCurrentItem ? config.orange : "transparent"
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: model.name
                        color: ListView.isCurrentItem ? config.orange : config.text
                        font.pixelSize: 16
                        font.family: config.font
                        font.bold: ListView.isCurrentItem
                    }

                    // Requisito 3: clic → selecciona usuario + foco a la contraseña
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            userList.currentIndex = index
                            root.selectedUser = model.name
                            passwordField.forceActiveFocus()
                        }
                    }
                }

                // Selección inicial: último usuario activo (SDDM) o el primero
                Component.onCompleted: selectUser(userModel.lastUser)

                function selectUser(target) {
                    var nameRole = Qt.UserRole + 1 // SDDM: NameRole (verificado en SDDM 0.21)
                    for (var i = 0; i < userModel.count; i++) {
                        if (userModel.data(userModel.index(i, 0), nameRole) === target) {
                            userList.currentIndex = i
                            root.selectedUser = target
                            return
                        }
                    }
                    // Fallback: primer usuario disponible
                    if (userModel.count > 0) {
                        userList.currentIndex = 0
                        root.selectedUser = userModel.data(userModel.index(0, 0), nameRole)
                    }
                }
            }

            // ── Selector de sesión personalizado Tron ──
            TronComboBox {
                id: sessionBox
                width: parent.width
                anchors.horizontalCenter: parent.horizontalCenter
                model: sessionModel
                // Preselecciona la última sesión usada (la persiste SDDM en
                // state.conf tras un login exitoso con RememberLastSession).
                currentIndex: sessionModel.lastIndex
            }

            // ── Campo de contraseña (borde naranja al tener foco) ──
            TronInput {
                id: passwordField
                width: parent.width
                anchors.horizontalCenter: parent.horizontalCenter
                placeholderText: "Contraseña"
                echoMode: TextInput.Password

                onAccepted: {
                    if (root.selectedUser !== "" && passwordField.text !== "") {
                        sddm.login(root.selectedUser, passwordField.text, sessionBox.currentIndex)
                    }
                }
            }

            // ── Botones de acción del sistema ──
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 20

                Text {
                    text: "[ INICIAR ]"
                    color: config.cyan
                    font.family: config.font
                    MouseArea { anchors.fill: parent; onClicked: passwordField.accepted() }
                }
                Text {
                    text: "[ REINICIAR ]"
                    color: config.inactive
                    font.family: config.font
                    MouseArea { anchors.fill: parent; onClicked: sddm.reboot() }
                }
                Text {
                    text: "[ APAGAR ]"
                    color: config.urgent
                    font.family: config.font
                    MouseArea { anchors.fill: parent; onClicked: sddm.powerOff() }
                }
            }

            // ── Mensaje de error (oculto por defecto) ──
            Text {
                id: errorMessage
                anchors.horizontalCenter: parent.horizontalCenter
                color: config.urgent
                font.family: config.font
                font.pixelSize: 12
                visible: false
            }
        }
    }

    // ── Respuestas del daemon SDDM ──
    Connections {
        target: sddm
        function onLoginFailed() {
            passwordField.text = ""
            errorMessage.text = "ERROR DE ACCESO"
            errorMessage.visible = true
            passwordField.forceActiveFocus()
        }
    }
}
