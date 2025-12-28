import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import QtQuick.Effects

Rectangle {
    id: favPage
    color: "#101010"
    property string title: "Favorites"
    property var favorites
    property var apiClient
    property var stackView
    property bool isWindowedMode: false

    ListModel { id: favModel }

    Component.onCompleted: reloadFavorites()

    Image {
        anchors.fill: parent
        source: "https://images.unsplash.com/photo-1489599849927-2ee91cede3ba?q=80&w=1920&auto=format&fit=crop"
        fillMode: Image.PreserveAspectCrop
        opacity: 0.6
    }

    Rectangle {
        anchors.fill: parent
        color: "#101010"
        opacity: 0.6
    }

    Label {
        id: titleLabel
        text: "⭐ Колекція"
        color: "white"
        font.pixelSize: 32
        font.bold: true
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 30
        z: 10

        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowBlur: 10
        }
    }

    Flickable {
        id: flickable
        anchors.top: titleLabel.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 20
        clip: true
        contentWidth: width
        contentHeight: favGrid.height + 100

        GridLayout {
            id: favGrid
            anchors.horizontalCenter: parent.horizontalCenter

            width: Math.min(flickable.width - 40, 1400)

            // Розмір карток
            property int cardW: isWindowedMode ? 140 : 180
            property int maxColumnsPossible: Math.floor(width / (cardW + 25))

            columns: Math.max(1, Math.min(favModel.count, maxColumnsPossible))

            columnSpacing: 25
            rowSpacing: 35

            Repeater {
                model: favModel

                Item {
                    Layout.alignment: Qt.AlignTop
                    width: favGrid.cardW
                    height: (favGrid.cardW * 1.5) + 40

                    Rectangle {
                        id: card
                        width: parent.width
                        height: parent.width * 1.5
                        radius: 12
                        color: "#1c1c1c"

                        scale: mouseArea.containsMouse ? 1.05 : 1.0
                        border.color: mouseArea.containsMouse ? "white" : "#333"
                        border.width: 1
                        z: mouseArea.containsMouse ? 10 : 0

                        Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                        Behavior on border.color { ColorAnimation { duration: 200 } }

                        layer.enabled: true
                        layer.effect: MultiEffect {
                            shadowEnabled: true
                            shadowColor: "black"
                            shadowBlur: mouseArea.containsMouse ? 25 : 15
                            shadowVerticalOffset: 5
                        }

                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 1
                            radius: 11
                            clip: true
                            color: "#1c1c1c"

                            Image {
                                anchors.fill: parent
                                source: model.poster
                                fillMode: Image.PreserveAspectCrop
                                smooth: true
                            }

                            Rectangle {
                                anchors.fill: parent
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: "transparent" }
                                    GradientStop { position: 0.6; color: "transparent" }
                                    GradientStop { position: 1.0; color: "#aa000000" }
                                }
                            }

                            Rectangle {
                                visible: model.rating > 0
                                anchors.top: parent.top
                                anchors.right: parent.right
                                width: ratingRow.width + 12
                                height: 24
                                color: "#cc000000"
                                bottomLeftRadius: 8

                                Row {
                                    id: ratingRow
                                    anchors.centerIn: parent
                                    spacing: 4

                                    Text {
                                        text: "⭐"
                                        font.pixelSize: 11
                                        color: "white"
                                        verticalAlignment: Text.AlignVCenter
                                    }

                                    Text {
                                        text: Number(model.rating).toFixed(2)
                                        color: "#ffcc00"
                                        font.bold: true
                                        font.pixelSize: 12
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                }
                            }
                        }

                        MouseArea {
                            id: mouseArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            z: -1
                            onClicked: {
                                const item = favModel.get(index)

                                if (item.type === "movie") {
                                    movieSheet.favId = item.id
                                    movieSheet.title = item.title
                                    movieSheet.poster = item.poster
                                    movieSheet.rating = item.rating
                                    movieSheet.status = item.status
                                    movieSheet.description = item.description
                                    movieSheet.backdrop = item.backdrop
                                    movieSheet.trailer = item.trailer

                                    apiClient.getMovieTrailer(item.id)
                                    movieSheet.open = true
                                }
                                else if (item.type === "series") {
                                    seriesSheet.favId = item.id
                                    seriesSheet.title = item.title
                                    seriesSheet.poster = item.poster
                                    seriesSheet.rating = item.rating
                                    seriesSheet.status = item.status
                                    seriesSheet.description = item.description
                                    seriesSheet.backdrop = item.backdrop
                                    seriesSheet.trailer = item.trailer

                                    seriesSheet.apiClient = apiClient
                                    seriesSheet.favoritesRef = favorites

                                    seriesSheet.currentSeason = item.current_season
                                    seriesSheet.currentEpisode = item.current_episode

                                    apiClient.getSeriesSeasons(item.id)
                                    apiClient.getSeriesTrailer(item.id)

                                    seriesSheet.visible = true
                                }
                            }
                        }
                    }

                    Column {
                        anchors.top: card.bottom
                        anchors.topMargin: 10
                        width: card.width
                        spacing: 4

                        Label {
                            text: model.title
                            color: "white"
                            width: parent.width
                            wrapMode: Text.WordWrap
                            horizontalAlignment: Text.AlignHCenter
                            font.pixelSize: isWindowedMode ? 13 : 14
                            font.bold: true
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }

    Item {
        anchors.centerIn: parent
        width: 300
        height: 100
        visible: favModel.count === 0
        z: 5

        Rectangle {
            anchors.fill: parent
            color: "#aa000000"
            radius: 10

            Column {
                anchors.centerIn: parent
                spacing: 5
                Text {
                    text: "📭"
                    font.pixelSize: 50
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                Text {
                    text: "Список порожній"
                    color: "#eee"
                    font.pixelSize: 20
                    font.bold: true
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
        }
    }

    MovieSheet {
        id: movieSheet
        open: false

        onRemoveRequested: (fid) => {
            favorites.removeFavorite(fid)
            reloadFavorites()
        }

        onFavChanged: (fid, newStatus) => {
            favorites.updateStatus(fid, newStatus)
            reloadFavorites()
        }
    }

    SeriesSheet {
        id: seriesSheet
        visible: false
        apiClient: favPage.apiClient
        favoritesRef: favPage.favorites
        currentEpisode: 0
        onClosed: { seriesSheet.visible = false }
    }

    function reloadFavorites() {
        favModel.clear()
        if (favorites) {
            let list = favorites.loadFavorites("")
            for (let item of list) favModel.append(item)
        }
    }

    Connections {
        target: favorites
        function onFavoritesChanged() {
            reloadFavorites()
        }
    }

    Connections {
        target: apiClient
        function onTrailerLoaded(url) {
            if (movieSheet.open) movieSheet.trailer = url
        }
        function onSeriesTrailerLoaded(url) {
            if (seriesSheet.visible) seriesSheet.trailer = url
        }
    }
}
