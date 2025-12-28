import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Controls.Material

Rectangle {
    id: seriesPage
    color: "#101010"
    property string title: "Favorites"
    property var apiClient
    property var favorites
    property string trailerUrlSeries: ""
    property int currentSeriesId: -1
    property var seriesGenres: ({})
    property var genresList: []
    property var genreNames: []
    property int genreVersion: 0
    Material.theme: Material.Dark
    Material.accent: Material.Red

    // Моделі
    ListModel { id: seriesModel }
    ListModel { id: topSeriesModel }
    ListModel { id: recSeriesModel }
    ListModel { id: suggestionsModel }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#1a0b2e" }
            GradientStop { position: 1.0; color: "#000000" }
        }
    }

    // Пошук
    Item {
        id: searchContainer
        width: Math.min(parent.width * 0.6, 600)
        height: 50
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 20
        z: 1000

        Rectangle {
            id: searchBarSeries
            anchors.fill: parent
            color: "#222"
            radius: 25
            border.color: searchSeriesField.activeFocus ? "#9966cc" : "#333"
            border.width: 1

            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "black"
                shadowBlur: 20
                shadowVerticalOffset: 5
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 15
                anchors.rightMargin: 15
                spacing: 10

                Text { text: "🔍"; font.pixelSize: 18; color: "#aaa" }

                TextField {
                    id: searchSeriesField
                    placeholderText: "Введіть назву серіалу..."
                    color: "white"
                    font.pixelSize: 16
                    Layout.fillWidth: true
                    background: null

                    onTextChanged: {
                        if (text.length >= 2) apiClient.searchSeriesSuggestions(text)
                        else suggestionsModel.clear()
                    }

                    onAccepted: {
                        if (searchSeriesField.text.trim().length > 0) {
                            suggestionsModel.clear()
                            apiClient.searchSeries(searchSeriesField.text)
                        }
                    }
                }

                Text {
                    text: "✖"
                    color: "#888"
                    font.pixelSize: 16
                    visible: searchSeriesField.text.length > 0
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { searchSeriesField.text = ""; suggestionsModel.clear() }
                    }
                }

                // Кнопка Знайти
                Rectangle {
                    width: 70; height: 32; radius: 16

                    // Перевірка
                    property bool isValid: searchSeriesField.text.trim().length > 0

                        color: {
                            if (!isValid) return "#222"
                            if (findMa.pressed) return "#555"
                            if (findMa.containsMouse) return "#444"
                            return "#333"
                        }

                        border.color: (isValid && findMa.containsMouse) ? "#888" : "transparent"
                        border.width: 1
                        scale: {
                            if (!isValid) return 1.0
                            if (findMa.pressed) return 0.95
                            if (findMa.containsMouse) return 1.05
                            return 1.0
                        }

                        Behavior on color { ColorAnimation { duration: 150 } }
                        Behavior on scale { NumberAnimation { duration: 100 } }

                        Text {
                            text: "Знайти"
                            color: parent.isValid ? "white" : "#555"
                            anchors.centerIn: parent
                            font.pixelSize: 13
                            font.bold: true
                        }

                        MouseArea {
                            id: findMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: parent.isValid ? Qt.PointingHandCursor : Qt.ArrowCursor

                           onClicked: {
                               if (parent.isValid) {
                                 suggestionsModel.clear()
                                apiClient.searchSeries(searchSeriesField.text)
                            }
                        }
                    }
                }
            }
        }

        // Підказки
        Rectangle {
            id: suggestionsMenu
            width: parent.width - 30
            height: suggestionsCol.height
            anchors.top: searchBarSeries.bottom
            anchors.topMargin: 8
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#1f1f1f"
            radius: 12
            border.color: "#333"
            border.width: 1
            visible: suggestionsModel.count > 0
            clip: true
            Material.theme: Material.Dark
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: "black"
                shadowBlur: 15
                shadowVerticalOffset: 5
            }

            property var boxClient: apiClient

            Column {
                id: suggestionsCol
                width: parent.width

                Repeater {
                    model: suggestionsModel
                    Rectangle {
                        width: parent.width
                        height: 55
                        color: sugMa.containsMouse ? "#2a2a2a" : "transparent"

                        Row {
                            anchors.fill: parent; anchors.margins: 10; spacing: 15

                            Rectangle {
                                width: 35; height: 35; radius: 4; clip: true; color: "transparent"
                                Image {
                                    anchors.fill: parent; source: model.poster; fillMode: Image.PreserveAspectCrop; visible: model.poster !== ""
                                }
                            }

                            Text {
                                text: model.name || model.title
                                color: "white"
                                font.pixelSize: 15
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 60
                                elide: Text.ElideRight
                            }
                        }

                        Rectangle {
                            width: parent.width - 20; height: 1; color: "#333"
                            anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter
                            visible: index < suggestionsModel.count - 1
                        }

                        MouseArea {
                            id: sugMa
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            hoverEnabled: true
                            onClicked: {
                                searchSeriesField.text = model.name || model.title
                                suggestionsModel.clear()
                                suggestionsMenu.boxClient.searchSeries(searchSeriesField.text)
                            }
                        }
                    }
                }
            }
        }
    }

    Flickable {
        id: contentScrollSeries
        anchors.top: searchContainer.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 20
        clip: true
        enabled: !seriesOverlay.visible
        contentHeight: contentSeriesColumn.height + 50
        z: 0

        Column {
            id: contentSeriesColumn
            width: parent.width
            spacing: 35

            SeriesSection {
                title: "📺 Популярні серіали"
                model: seriesModel
                apiClient: seriesPage.apiClient
                showRatingBadge: true
            }

            SeriesSection {
                title: "⭐ Топ рейтингових"
                model: topSeriesModel
                apiClient: seriesPage.apiClient
                showRatingBadge: true
            }

            SeriesSection {
                title: "🎯 Рекомендовані"
                model: recSeriesModel
                apiClient: seriesPage.apiClient
                showRatingBadge: true
            }
        }
    }

        component SeriesSection: Column {
            id: sectionRoot
            property string title: ""
            property var model
            property var apiClient
            property bool showRatingBadge: false

            spacing: 15
            width: parent.width

            // Заголовок секції
            Row {
                anchors.left: parent.left; anchors.leftMargin: 20
                spacing: 10
                Rectangle { width: 4; height: 24; color: "#bb86fc"; radius: 2 }
                Label { text: sectionRoot.title; color: "white"; font.pixelSize: 22; font.bold: true }
            }

            Item {
                width: parent.width
                height: 270

                Flickable {
                    id: posterScroll
                    anchors.fill: parent
                    contentWidth: rowLayout.width + 40
                    flickableDirection: Flickable.HorizontalFlick
                    clip: false

                    Behavior on contentX {
                        NumberAnimation { duration: 400; easing.type: Easing.OutCubic }
                    }

                    Row {
                        id: rowLayout
                        anchors.left: parent.left; anchors.leftMargin: 20
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 15

                        Repeater {
                            model: sectionRoot.model

                            Item {
                                width: 160
                                height: 240
                                scale: ma.containsMouse ? 1.08 : 1.0
                                z: ma.containsMouse ? 10 : 0
                                Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                                // Тінь
                                Rectangle {
                                    anchors.fill: parent; radius: 10; color: "black"; opacity: 0.5
                                    layer.enabled: true
                                    layer.effect: MultiEffect {
                                        shadowEnabled: true; shadowColor: "black"
                                        shadowBlur: ma.containsMouse ? 25 : 15; shadowVerticalOffset: 5
                                    }
                                }

                                // Картка
                                Rectangle {
                                    id: card
                                    anchors.fill: parent; radius: 10; color: "#1a1a1a"
                                    border.color: ma.containsMouse ? "white" : "#333"; border.width: 1

                                    Rectangle {
                                        anchors.fill: parent; anchors.margins: 1; radius: 9; clip: true; color: "#1a1a1a"
                                        Image {
                                            anchors.fill: parent; source: model.poster
                                            fillMode: Image.PreserveAspectCrop; smooth: true; asynchronous: true
                                        }
                                        Rectangle {
                                            anchors.fill: parent
                                            gradient: Gradient {
                                                GradientStop { position: 0.0; color: "transparent" }
                                                GradientStop { position: 0.6; color: "transparent" }
                                                GradientStop { position: 1.0; color: "#ee000000" }
                                            }
                                        }
                                        // Рейтинг
                                        Rectangle {
                                            visible: sectionRoot.showRatingBadge && (model.rating > 0)
                                            anchors.top: parent.top; anchors.right: parent.right
                                            width: ratingText.contentWidth + 12; height: 22
                                            color: "#cc000000"; bottomLeftRadius: 8
                                            Text {
                                                id: ratingText
                                                anchors.centerIn: parent
                                                text: "⭐ " + Number(model.rating).toFixed(2)
                                                color: "#ffcc00"; font.bold: true; font.pixelSize: 11
                                            }
                                        }
                                        // Назва
                                        Label {
                                            anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 8
                                            text: model.title || model.name
                                            color: "white"; font.pixelSize: 12; font.bold: true
                                            elide: Text.ElideRight; horizontalAlignment: Text.AlignHCenter
                                            visible: !ma.containsMouse
                                        }
                                    }
                                    MouseArea {
                                        id: ma
                                        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: sectionRoot.apiClient.searchSeries(model.name || model.title)
                                    }
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    width: 40; height: 40; radius: 20
                    color: maRight.pressed ? "#dd333333" : (maRight.containsMouse ? "#cc444444" : "#aa000000")
                    anchors.left: parent.left; anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    visible: posterScroll.contentX > 0 // Ховаємо, якщо ми на початку
                    z: 100

                    // Анімація масштабу (пружина)
                    scale: maLeft.pressed ? 0.9 : (maLeft.containsMouse ? 1.1 : 1.0)
                    Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutQuad } }
                    Behavior on color { ColorAnimation { duration: 150 } }

                    Text { text: "❮"; color: "white"; anchors.centerIn: parent; font.pixelSize: 20 }

                    MouseArea {
                        id: maLeft
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor; hoverEnabled: true
                        onClicked: {
                            var newPos = posterScroll.contentX - 600
                            posterScroll.contentX = Math.max(0, newPos)
                        }
                    }
                }

                Rectangle {
                    width: 40; height: 40; radius: 20
                    color: maRight.pressed ? "#dd333333" : (maRight.containsMouse ? "#cc444444" : "#aa000000")
                    anchors.right: parent.right; anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    visible: posterScroll.contentX < (posterScroll.contentWidth - posterScroll.width) - 10
                    z: 100

                    scale: maRight.pressed ? 0.9 : (maRight.containsMouse ? 1.1 : 1.0)
                    Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutQuad } }
                    Behavior on color { ColorAnimation { duration: 150 } }

                    Text { text: "❯"; color: "white"; anchors.centerIn: parent; font.pixelSize: 20 }

                    MouseArea {
                        id: maRight
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor; hoverEnabled: true
                            onClicked: {
                            var newPos = posterScroll.contentX + 600
                            var maxPos = posterScroll.contentWidth - posterScroll.width
                            posterScroll.contentX = Math.min(maxPos, newPos)
                        }
                    }
                }
            }
        }

    // Шторка
    Rectangle {
        id: seriesOverlay
        anchors.fill: parent
        color: "#000000aa"
        visible: false
        z: 2000
        opacity: 0

        Behavior on opacity { NumberAnimation { duration: 300 } }
        MouseArea { anchors.fill: parent; onClicked: {} }

        Image {
            id: backdropImage
            anchors.fill: parent
            source: ""
            fillMode: Image.PreserveAspectCrop
            visible: source !== ""
        }

        MultiEffect {
            anchors.fill: backdropImage
            source: backdropImage
            blurEnabled: true
            blur: 0.7
            brightness: -0.05
            opacity: seriesOverlay.opacity
        }

        Rectangle {
            id: seriesCard
            width: parent.width * 0.8
            height: parent.height * 0.8
            radius: 20
            anchors.horizontalCenter: parent.horizontalCenter
            y: visible ? parent.height * 0.1 : -parent.height
            color: "#1a1a1a"
            z: 2001
            Behavior on y { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }

            // Кнопка закриття (Стара)
            Text {
                id: closeButton
                text: "✖"
                anchors.top: parent.top; anchors.right: parent.right; anchors.margins: 25
                font.pixelSize: 30
                color: hover ? "#ff5555" : "white"
                property bool hover: false

                MouseArea {
                    anchors.fill: parent; hoverEnabled: true
                    onEntered: closeButton.hover = true; onExited: closeButton.hover = false
                    onClicked: {
                        seriesOverlay.opacity = 0
                        seriesCard.visible = false
                        Qt.callLater(() => seriesOverlay.visible = false)
                    }
                }
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 30
                spacing: 30

                Image {
                    id: overlayPosterSeries
                    width: 300
                    fillMode: Image.PreserveAspectFit
                    source: ""
                }

                ColumnLayout {
                    spacing: 10
                    Layout.fillWidth: true

                    Label {
                        id: overlayTitleSeries
                        text: ""
                        color: "white"
                        font.pixelSize: 30
                        font.bold: true
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        id: overlayRatingSeries
                        text: ""
                        color: "orange"
                        font.pixelSize: 18
                    }

                    Label {
                        id: overlayGenres
                        text: {
                            genreVersion;
                            genreNames.length > 0
                              ? ("Жанри: " + genreNames.join(", "))
                              : "Жанри: невідомо"
                        }
                        color: "#bbbbbb"
                        font.pixelSize: 16
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    Text {
                        id: overlayDescSeries
                        text: ""
                        color: "#ccc"
                        wrapMode: Text.WordWrap
                        font.pixelSize: 16
                        Layout.fillWidth: true
                        width: seriesCard.width * 0.45
                    }

                    Rectangle {
                        id: favBtn
                        width: 200; height: 40; radius: 8
                        property bool isFav: favorites && favorites.isFavorite(currentSeriesId)
                        color: favBtn.isFav ? "#cc3333" : "#333333"

                        Text {
                            anchors.centerIn: parent
                            text: favBtn.isFav ? "⭐ У колекції" : "☆ Додати до колекції"
                            color: "white"
                        }

                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (!favorites) return
                                if (favBtn.isFav) {
                                    favorites.removeFavorite(currentSeriesId)
                                    favBtn.isFav = false
                                } else {
                                    favorites.addFavorite(
                                        currentSeriesId, "series", overlayTitleSeries.text,
                                        overlayPosterSeries.source,
                                        Number(overlayRatingSeries.text.replace(/[^\d\.]/g, "")),
                                        overlayDescSeries.text, backdropImage.source, trailerUrlSeries
                                    )
                                    favBtn.isFav = true
                                }
                            }
                        }
                    }

                    Rectangle {
                        id: trailerBoxSeries
                        Layout.fillWidth: true; height: 200; radius: 10; color: "#111"
                        Text {
                            id: trailerLabelSeries
                            anchors.centerIn: parent
                            text: trailerUrlSeries === "" ? "🎬 Трейлер недоступний" : "▶ Натисніть для перегляду трейлера"
                            color: "#ccc"
                            font.pixelSize: 18
                        }
                        MouseArea {
                            anchors.fill: parent; enabled: trailerUrlSeries !== ""
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Qt.openUrlExternally(trailerUrlSeries)
                        }
                    }
                }
            }
        }
    }

    Connections {
        target: apiClient
        function onPopularSeriesLoaded(series) {
            seriesModel.clear()
            for (var i = 0; i < series.length; i++) seriesModel.append(series[i])
        }
        function onTopRatedSeriesLoaded(series) {
            topSeriesModel.clear()
            for (var i = 0; i < series.length; i++) topSeriesModel.append(series[i])
        }
        function onAiringTodaySeriesLoaded(series) {
            recSeriesModel.clear()
            for (var i = 0; i < series.length; i++) recSeriesModel.append(series[i])
        }
        function onSeriesTrailerLoaded(url) {
            trailerUrlSeries = url
        }
        function updateGenreNames() {
            genreNames = []
            for (let id of genresList) {
                let key = id.toString()
                if (seriesGenres[key]) genreNames.push(seriesGenres[key])
            }
            genreVersion++
        }
        function onSeriesFound(seriesId, title, desc, posterUrl, releaseDate, rating, votes, backdropUrl, genresList) {
            currentSeriesId = seriesId
            favBtn.isFav = favorites.isFavorite(seriesId)

            overlayPosterSeries.source = posterUrl
            overlayTitleSeries.text = title
            // Форматування рейтингу
            overlayRatingSeries.text = "⭐ " + Number(rating).toFixed(2) + " (" + votes + " голосів) | 📅 " + releaseDate
            overlayDescSeries.text = desc

            backdropImage.source = (backdropUrl !== "https://image.tmdb.org/t/p/w780") ? backdropUrl : posterUrl

            trailerUrlSeries = ""
            apiClient.getSeriesTrailer(seriesId)

            seriesOverlay.visible = true
            seriesOverlay.opacity = 1
            seriesCard.visible = true

            seriesPage.genresList = [...genresList]
            updateGenreNames()
            suggestionsModel.clear()
        }
        function onSeriesGenresLoaded(genres) {
            seriesGenres = genres
            updateGenreNames()
        }
        function onSeriesSuggestionsLoaded(list) {
            suggestionsModel.clear()
            let max = Math.min(list.length, 5)
            for (let i = 0; i < max; i++) suggestionsModel.append(list[i])
        }
    }

    Component.onCompleted: {
        apiClient.getSeriesGenres()
        apiClient.getPopularSeries()
        apiClient.getTopRatedSeries()
        apiClient.getAiringTodaySeries()
    }
}
