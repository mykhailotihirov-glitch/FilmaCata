import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Controls.Material

Rectangle {
    id: root
    anchors.fill: parent
    color: "#000000aa"
    visible: false
    opacity: visible ? 1 : 0
    z: 100

    MouseArea {
        anchors.fill: parent
        enabled: root.visible
    }

    property int favId: -1
    property string title: ""
    property string poster: ""
    property real rating: 0
    property string status: ""
    property string description: ""
    property string backdrop: ""
    property string trailer: ""

    property var favoritesRef
    property var apiClient
    property int currentSeason: 1
    property int currentEpisode: 0
    property int selectedEpisode: -1
    property int itemToDeleteId: -1

    onVisibleChanged: if (visible) episodeList.forceLayout()

    signal closed()

    Behavior on opacity { NumberAnimation { duration: 200 } }

    ListModel { id: seasonModel }
    ListModel { id: episodeModel }

    // Фонове зображення
    Image {
        id: backdropImg
        anchors.fill: parent
        source: root.backdrop
        visible: source !== ""
        fillMode: Image.PreserveAspectCrop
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

    // Картка
    Rectangle {
        id: card
        width: parent.width * 0.8
        height: parent.height * 0.8
        radius: 20
        color: "#1a1a1a"
        border.color: "#444"
        anchors.centerIn: parent

        MouseArea { anchors.fill: parent; acceptedButtons: Qt.NoButton }

        Text {
            id: closeBtn
            text: "✖"
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 25
            color: hovered ? "#ff5555" : "white"
            font.pixelSize: 30
            property bool hovered: false

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onEntered: closeBtn.hovered = true
                onExited: closeBtn.hovered = false
                onClicked: {
                    root.visible = false
                    root.closed()
                }
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 30
            spacing: 30

            // постер
            Image {
                id: posterImg
                width: 300
                fillMode: Image.PreserveAspectFit
                source: root.poster
            }

            ColumnLayout {
                spacing: 10
                Layout.fillWidth: true

                Label {
                    text: root.title
                    color: "white"
                    font.pixelSize: 30
                    font.bold: true
                    wrapMode: Text.WordWrap
                }

                Label {
                    id: ratingLabel
                    text: root.rating > 0 ? ("⭐ " + Number(root.rating).toFixed(2)) : ""
                    color: "#ffcc00"
                    font.pixelSize: 18
                    font.bold: true
                }

                // статус
                Label {
                    id: statusLabel
                    text: "Статус: " + root.status
                    color: "#bbb"
                    font.pixelSize: 16
                }

                ComboBox {
                    id: statusBox
                    width: 220
                    model: ["подивлюсь", "дивлюся", "подивився"]
                    currentIndex: model.indexOf(root.status)

                    Component.onCompleted: {
                        for (let i = 0; i < seasonModel.count; i++) {
                            if (seasonModel.get(i).number === root.currentSeason) {
                                seasonSelector.currentIndex = i
                                break
                            }
                        }
                    }

                    onActivated: {
                        root.status = currentText
                        statusLabel.text = "Статус: " + currentText
                        if (root.favoritesRef)
                            root.favoritesRef.updateStatus(root.favId, currentText)
                    }
                }

                // Видалити з колекції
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
                        onClicked: {
                            confirmDeleteDialog.open()
                        }
                    }
                }

                // опис
                Text {
                    text: root.description
                    color: "#ccc"
                    wrapMode: Text.WordWrap
                    font.pixelSize: 14
                    Layout.fillWidth: true
                    Layout.preferredHeight: 80
                }

                // трейлер
                Rectangle {
                    height: 160
                    radius: 10
                    color: "#111"
                    border.color: "#333"
                    Layout.fillWidth: true

                    Text {
                        anchors.centerIn: parent
                        text: root.trailer === "" ?
                                  "🎬 Трейлер недоступний" :
                                  "▶ Натисніть для перегляду трейлера"
                        color: "#ccc"
                        font.pixelSize: 18
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: root.trailer !== ""
                        onClicked: Qt.openUrlExternally(root.trailer)
                    }
                }
                ColumnLayout {
                    id: progressBox
                    spacing: 10
                    Layout.fillWidth: true
                    visible: root.status === "дивлюся"

                    Label {
                        text: "📺 Прогрес перегляду"
                        color: "white"
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Label {
                        visible: root.currentEpisode > 0
                        text: "📌 Ви зупинилися на сезоні "
                              + root.currentSeason
                              + ", серії "
                              + root.currentEpisode
                        color: "#66aaff"
                        font.pixelSize: 16
                    }

                    // Сезони
                    ComboBox {
                        id: seasonSelector
                        width: 200
                        model: seasonModel
                        textRole: "name"

                        onActivated: function(index) {
                            let s = seasonModel.get(index)
                            root.currentSeason = s.number
                            favoritesRef.updateCurrentSeason(root.favId, s.number)
                            apiClient.getSeasonEpisodes(root.favId, s.number)
                        }

                    }

                    // Серії
                    ListView {
                        id: episodeList
                        model: episodeModel
                        Layout.fillWidth: true
                        height: 200
                        spacing: 6
                        clip: true

                        delegate: Rectangle {
                            width: ListView.view.width
                            height: 40
                            radius: 5
                            color: episode_number < root.currentEpisode
                                   ? "#333333"
                                   : (episode_number === root.currentEpisode
                                      ? "#225522"
                                      : "#222222")

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 10

                                Text {
                                    text: name
                                    color: "white"
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: episode_number < root.currentEpisode
                                          ? "✓"
                                          : (episode_number === root.currentEpisode ? "▶" : "")
                                    color: episode_number <= root.currentEpisode ? "lightgreen" : "#888"
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    root.currentEpisode = episode_number
                                    favoritesRef.updateCurrentEpisode(root.favId, episode_number)
                                    episodeList.forceLayout()
                                }
                            }
                        }
                    }

                }
            }
        }
    }Dialog {
        id: confirmDeleteDialog
        anchors.centerIn: parent
        modal: true
        title: "Видалення"

        background: Rectangle {
            color: "#1f1f1f"
            border.color: "#333"
            radius: 12
            implicitWidth: 340
            implicitHeight: 220
        }

        header: Label {
            text: "🗑 Підтвердження"
            color: "white"
            font.bold: true
            font.pixelSize: 18
            padding: 15
            horizontalAlignment: Text.AlignHCenter
        }

        contentItem: Text {
            text: "Ви точно хочете видалити цей серіал зі своєї колекції?"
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

                // Скасувати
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

                // Видалити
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
                        root.visible = false
                    }
                }
            }
        }
    }

    Connections {
        target: apiClient

        function onSeasonsLoaded(seasons) {
            seasonModel.clear()
            for (let i = 0; i < seasons.length; i++) {
                let s = seasons[i]
                seasonModel.append({
                    name: s.name,
                    number: s.season_number
                })
            }
        }

        function onEpisodesLoaded(eps) {
            episodeModel.clear()
            for (let i = 0; i < eps.length; i++) {
                let e = eps[i]
                episodeModel.append({
                    episode_number: e.episode_number,
                    name: e.name
                })
            }
        }
    }
}
