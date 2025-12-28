import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Controls.Material

Rectangle {
    id: root
    anchors.fill: parent
    color: "#000000aa"
    visible: open
    opacity: visible ? 1 : 0
    z: 100

    MouseArea {
        anchors.fill: parent
        enabled: root.visible
    }

    property bool open: false
    property int favId: -1
    property string title: ""
    property string poster: ""
    property real rating: 0
    property string status: ""
    property string description: ""
    property string backdrop: ""
    property string trailer: ""
    property int itemToDeleteId: -1

    signal removeRequested(int favId)
    signal favChanged(int favId, string newStatus)

    Behavior on opacity { NumberAnimation { duration: 200 } }

    Image {
        id: backdropImg
        anchors.fill: parent
        source: root.backdrop
        fillMode: Image.PreserveAspectCrop
        visible: source !== ""
    }

    MultiEffect {
        anchors.fill: backdropImg
        source: backdropImg
        blurEnabled: true
        blur: 0.7
        brightness: -0.1
        saturation: 1.0
        visible: backdropImg.visible
    }

    Rectangle {
        id: card
        width: parent.width * 0.8
        height: parent.height * 0.8
        radius: 20
        color: "#1a1a1a"
        border.color: "#444"
        anchors.centerIn: parent

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.NoButton
        }

        Text {
            id: closeText
            text: "✖"
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 25
            font.pixelSize: 30
            color: hovered ? "#ff5555" : "white"

            property bool hovered: false
            Behavior on color { ColorAnimation { duration: 120 } }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onEntered: closeText.hovered = true
                onExited: closeText.hovered = false
                onClicked: root.open = false
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 30
            spacing: 30

            Image {
                id: posterImage
                width: 300
                fillMode: Image.PreserveAspectFit
                source: root.poster
            }

            ColumnLayout {
                spacing: 10
                Layout.fillWidth: true

                Label {
                    id: titleLabel
                    text: root.title
                    color: "white"
                    font.pixelSize: 30
                    font.bold: true
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }

                Label {
                    id: ratingLabel
                    text: root.rating > 0 ? ("⭐ " + Number(root.rating).toFixed(2)) : ""
                    color: "#ffcc00"
                    font.pixelSize: 18
                    font.bold: true
                }

                // Статус
                Label {
                    id: statusLabel
                    text: root.status === "" ? "Статус: (не вказано)" : "Статус: " + root.status
                    color: "#bbbbbb"
                    font.pixelSize: 16
                }

                ComboBox {
                    id: statusBox
                    width: 220
                    model: [ "подивлюсь", "дивлюся", "подивився" ]
                    currentIndex: {
                        var idx = model.indexOf(root.status)
                        return idx >= 0 ? idx : 0
                    }

                    onActivated: {
                        root.status = currentText
                        statusLabel.text = "Статус: " + currentText
                        favChanged(root.favId, currentText)
                    }
                }

                Rectangle {
                    id: removeBtn
                    width: 220
                    height: 40
                    radius: 8
                    color: "#772222"

                    Text {
                        anchors.centerIn: parent
                        text: "🗑 Видалити з колекції"
                        color: "white"
                        font.pixelSize: 16
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            confirmDeleteDialog.open()
                        }
                    }
                }

                // Опис
                Text {
                    id: descLabel
                    text: root.description
                    color: "#cccccc"
                    wrapMode: Text.WordWrap
                    font.pixelSize: 14
                    Layout.fillWidth: true
                    Layout.preferredHeight: 80
                }

                // Трейлер
                Rectangle {
                    id: trailerBox
                    Layout.fillWidth: true
                    height: 180
                    radius: 10
                    color: "#111111"
                    border.color: "#333333"

                    Text {
                        anchors.centerIn: parent
                        text: root.trailer === "" ?
                                  "🎬 Трейлер недоступний" :
                                  "▶ Натисніть для перегляду трейлера"
                        color: "#cccccc"
                        font.pixelSize: 18
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: root.trailer !== ""
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: {
                            if (root.trailer !== "")
                                Qt.openUrlExternally(root.trailer)
                        }
                    }
                }
            }
        }
    }
    Dialog {
        id: confirmDeleteDialog
        anchors.centerIn: parent
        modal: true
        title: "Видалення"

        // Фон діалогу
        background: Rectangle {
            color: "#1f1f1f"
            border.color: "#333"
            radius: 12
            implicitWidth: 340
            implicitHeight: 220
        }

        // Заголовок
        header: Label {
            text: "🗑 Підтвердження"
            color: "white"
            font.bold: true
            font.pixelSize: 18
            padding: 15
            horizontalAlignment: Text.AlignHCenter
            background: Rectangle { color: "transparent" }
        }

        contentItem: Text {
            text: "Ви точно хочете видалити цей фільм зі своєї колекції?"
            color: "#ccc"
            font.pixelSize: 16
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            width: 300
            padding: 10
        }

        footer: Rectangle {
            color: "transparent"
            width: parent.width
            height: 60

            Row {
                anchors.centerIn: parent
                spacing: 20

                // Кнопка "Скасувати"
                Button {
                    width: 120
                    height: 45
                    text: "Скасувати"

                    background: Rectangle {
                        color: parent.down ? "#444" : "#333"
                        radius: 6
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "white"
                        font.pixelSize: 15
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: confirmDeleteDialog.close()
                }

                Button {
                    width: 120
                    height: 45
                    text: "Видалити"

                    background: Rectangle {
                        color: parent.down ? "#993333" : "#cc3333"
                        radius: 6
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "white"
                        font.pixelSize: 15
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: {
                        root.removeRequested(root.favId)
                        confirmDeleteDialog.close()
                        root.open = false
                    }
                }
            }
        }
    }
}
