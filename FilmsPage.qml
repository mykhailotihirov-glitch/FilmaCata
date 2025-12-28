import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Controls.Material

Rectangle {
    id: filmsPage
    color: "#101010"
    property string title: "Films"
    property var apiClient
    property var favorites
    property string trailerUrl: ""
    property var movieGenres: ({})
    property var genresList: []
    property var genreNames: []
    property int genreVersion: 0
    property int currentMovieId: -1

    ListModel { id: movieModel }
    ListModel { id: topModel }
    ListModel { id: recModel }
    ListModel { id: suggestionsModel }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#14141f" }
            GradientStop { position: 1.0; color: "#000000" }
        }
    }

    Item {
        id: searchContainer
        width: Math.min(parent.width * 0.6, 600)
        height: 50
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 20
        z: 1000

        Rectangle {
            id: searchBar
            anchors.fill: parent
            color: "#222"
            radius: 25
            border.color: searchField.activeFocus ? "#9966cc" : "#333"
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
                    id: searchField
                    placeholderText: "Введіть назву фільму..."
                    color: "white"
                    font.pixelSize: 16
                    Layout.fillWidth: true
                    background: null

                    onTextChanged: {
                        if (text.length >= 2) apiClient.searchMovieSuggestions(text)
                        else suggestionsModel.clear()
                    }

                    onAccepted: {
                        if (searchField.text.trim().length > 0) {
                            suggestionsModel.clear()
                            apiClient.searchMovie(searchField.text)
                        }
                    }
                }

                Text {
                    text: "✖"
                    color: "#888"
                    font.pixelSize: 16
                    visible: searchField.text.length > 0
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { searchField.text = ""; suggestionsModel.clear() }
                    }
                }

                Rectangle {
                    width: 70; height: 32; radius: 16

                    property bool isValid: searchField.text.trim().length > 0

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
                    // Анімація збільшення
                    Behavior on scale { NumberAnimation { duration: 100 } }
                    Behavior on color { ColorAnimation { duration: 150 } }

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
                                apiClient.searchMovie(searchField.text)
                            }
                        }
                    }
                }
            }
        }

        // Підказки в пошуку
        Rectangle {
            id: suggestionsMenu
            width: parent.width - 30
            height: suggestionsCol.height
            anchors.top: searchBar.bottom
            anchors.topMargin: 8
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#1f1f1f"
            radius: 12
            border.color: "#333"
            border.width: 1
            visible: suggestionsModel.count > 0
            clip: true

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
                                width: 80
                                height: 35
                                radius: 4
                                clip: true
                                color: "transparent"

                                Image {
                                    anchors.fill: parent
                                    source: model.poster
                                    fillMode: Image.PreserveAspectCrop
                                    visible: model.poster !== ""
                                }
                            }

                            Text {
                                text: model.title || model.name
                                color: "white"
                                font.pixelSize: 15
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 60
                                elide: Text.ElideRight
                            }
                        }

                        Rectangle {
                            width: parent.width - 20
                            height: 1
                            color: "#333"
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            visible: index < suggestionsModel.count - 1
                        }

                        MouseArea {
                            id: sugMa
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            hoverEnabled: true
                            onClicked: {
                                searchField.text = model.title || model.name
                                suggestionsModel.clear()
                            }
                        }
                    }
                }
            }
        }
    }

    Flickable {
        id: contentScroll
        anchors.top: searchContainer.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 20
        clip: true
        enabled: !movieOverlay.visible
        contentHeight: contentColumn.height + 50
        z: 0

        Column {
            id: contentColumn
            width: parent.width
            spacing: 35

            MovieSection {
                title: "🔥 Популярні фільми"
                model: movieModel
                apiClient: filmsPage.apiClient
                showRatingBadge: true
            }

            MovieSection {
                title: "⭐ Топ рейтингових"
                model: topModel
                apiClient: filmsPage.apiClient
                showRatingBadge: true
            }

            MovieSection {
                title: "🎯 Рекомендації"
                model: recModel
                apiClient: filmsPage.apiClient
                showRatingBadge: true
            }
        }
    }

        component MovieSection: Column {
            id: sectionRoot
            property string title: ""
            property var model
            property var apiClient
            property bool showRatingBadge: false

            spacing: 15
            width: parent.width

            Row {
                anchors.left: parent.left; anchors.leftMargin: 20
                spacing: 10
                Rectangle { width: 4; height: 24; color: "#e50914"; radius: 2 } // Червоний акцент для фільмів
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

                                Rectangle {
                                    anchors.fill: parent; radius: 10; color: "black"; opacity: 0.5
                                    layer.enabled: true
                                    layer.effect: MultiEffect {
                                        shadowEnabled: true; shadowColor: "black"
                                        shadowBlur: ma.containsMouse ? 25 : 15; shadowVerticalOffset: 5
                                    }
                                }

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
                                        onClicked: sectionRoot.apiClient.searchMovie(model.name || model.title)
                                    }
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    width: 40; height: 40; radius: 20
                    color: maLeft.pressed ? "#dd333333" : (maLeft.containsMouse ? "#cc444444" : "#aa000000")
                    anchors.left: parent.left; anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    visible: posterScroll.contentX > 0
                    z: 100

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
        id: movieOverlay
        anchors.fill: parent
        color: "#000000aa"
        visible: false
        opacity: 0
        z: 2000

        Behavior on opacity { NumberAnimation { duration: 300 } }
        MouseArea { anchors.fill: parent; onClicked: {} }

        Image {
            id: backdrop
            anchors.fill: parent
            source: ""
            fillMode: Image.PreserveAspectCrop
        }

        MultiEffect {
            anchors.fill: backdrop
            source: backdrop
            blurEnabled: true
            blur: 0.7
            opacity: movieOverlay.opacity
        }

        Rectangle {
            id: movieCard
            width: parent.width * 0.8
            height: parent.height * 0.8
            radius: 20
            anchors.horizontalCenter: parent.horizontalCenter
            y: visible ? parent.height * 0.1 : -parent.height
            color: "#1a1a1a"
            z: 1001
            Behavior on y { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }

            Text {
                id: closeBtn
                text: "✖"
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: 25
                font.pixelSize: 30
                color: hover ? "#ff5555" : "white"
                property bool hover: false
                MouseArea {
                    anchors.fill: parent; hoverEnabled: true
                    onEntered: closeBtn.hover = true; onExited: closeBtn.hover = false
                    onClicked: { movieOverlay.opacity = 0; movieCard.visible = false; Qt.callLater(() => movieOverlay.visible = false) }
                }
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 30
                spacing: 30

                Image {
                    id: posterFull
                    width: 300
                    fillMode: Image.PreserveAspectFit
                }

                ColumnLayout {
                    spacing: 10
                    Layout.fillWidth: true

                    Label {
                        id: titleLabel
                        color: "white"
                        font.pixelSize: 30
                        font.bold: true
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        id: ratingLabel
                        text: ""
                        color: "orange"
                        font.pixelSize: 18
                    }

                    Label {
                        id: overlayGenres
                        text: {
                            genreVersion;
                            genreNames.length > 0 ? ("Жанри: " + genreNames.join(", ")) : "Жанри: невідомо"
                        }
                        color: "#bbbbbb"
                        font.pixelSize: 16
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    Text {
                        id: descLabel
                        color: "#ccc"
                        wrapMode: Text.WordWrap
                        font.pixelSize: 16
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        id: favBtn
                        width: 200; height: 40; radius: 8
                        property bool isFav: favorites && favorites.isFavorite(currentMovieId)
                        color: favBtn.isFav ? "#cc3333" : "#333"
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
                                    favorites.removeFavorite(currentMovieId)
                                    favBtn.isFav = false
                                } else {
                                    favorites.addFavorite(
                                        currentMovieId, "movie", titleLabel.text, posterFull.source,
                                        Number(ratingLabel.text.replace(/[^\d\.]/g, "")), descLabel.text, backdrop.source, trailerUrl
                                    )
                                    favBtn.isFav = true
                                }
                            }
                        }
                    }

                    Rectangle {
                        id: trailerBox
                        Layout.fillWidth: true; height: 200; radius: 10; color: "#111"
                        Text {
                            anchors.centerIn: parent
                            text: trailerUrl === "" ? "🎬 Трейлер недоступний" : "▶ Натисніть для перегляду трейлера"
                            color: "#ccc"
                            font.pixelSize: 18
                        }
                        MouseArea {
                            anchors.fill: parent; enabled: trailerUrl !== ""
                            onClicked: Qt.openUrlExternally(trailerUrl)
                        }
                    }
                }
            }
        }
    }

    Connections {
        target: apiClient
        function onPopularMoviesLoaded(movies) {
            movieModel.clear()
            for (let m of movies) movieModel.append(m)
        }
        function onTopRatedMoviesLoaded(movies) {
            topModel.clear()
            for (let m of movies) topModel.append(m)
        }
        function onNowPlayingMoviesLoaded(movies) {
            recModel.clear()
            for (let m of movies) recModel.append(m)
        }
        function onTrailerLoaded(url) { trailerUrl = url }
        function updateGenreNames() {
            genreNames = []
            for (let id of genresList) {
                let key = id.toString()
                if (movieGenres[key]) genreNames.push(movieGenres[key])
            }
            genreVersion++
        }
        function onMovieFound(movieId, title, desc, poster, release, rating, votes, backdropUrl, genresList) {
            currentMovieId = movieId
            favBtn.isFav = favorites.isFavorite(movieId)
            posterFull.source = poster
            titleLabel.text = title
            ratingLabel.text = "⭐ " + Number(rating).toFixed(2) + " (" + votes + " голосів)"
            descLabel.text = desc
            backdrop.source = backdropUrl
            trailerUrl = ""
            apiClient.getMovieTrailer(movieId)
            movieOverlay.visible = true
            movieCard.visible = true
            movieOverlay.opacity = 1

            filmsPage.genresList = [...genresList]
            updateGenreNames()
            suggestionsModel.clear()
        }
        function onMovieGenresLoaded(genres) {
            movieGenres = genres
            updateGenreNames()
        }
        function onMoviesSuggestionsLoaded(list) {
            suggestionsModel.clear()
            let max = Math.min(list.length, 5)
            for (let i = 0; i < max; i++) suggestionsModel.append(list[i])
        }
    }

    Component.onCompleted: {
        apiClient.getMovieGenres()
        apiClient.getPopularMovies()
        apiClient.getTopRatedMovies()
        apiClient.getNowPlayingMovies()
    }
}
