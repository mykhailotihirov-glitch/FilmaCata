import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material
import QtQuick.Window
import QtQuick.Effects

ApplicationWindow {
    id: app
    visible: true
    title: "FilmaCata"
    Material.theme: Material.Dark
    Material.accent: Material.DeepPurple
    color: "#101010"

    flags: Qt.Window
    visibility: Window.Maximized

    minimumWidth: Screen.width
    minimumHeight: Screen.height
    property string trailerUrl: ""
    property bool menuOpen: false
    property bool isNetworkError: false
    property int prevX: 0
    property int prevY: 0
    property int prevW: 0
    property int prevH: 0

    Shortcut {
            sequence: "Esc"
            context: Qt.ApplicationShortcut
            onActivated: {
                app.menuOpen = !app.menuOpen
            }
        }

    StackView {
        id: stack
        anchors.fill: parent
        initialItem: homePage
        visible: !isNetworkError

        pushEnter: Transition {
            PropertyAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
            PropertyAnimation { property: "scale"; from: 0.95; to: 1; duration: 200 }
        }
        pushExit: Transition {
            PropertyAnimation { property: "opacity"; from: 1; to: 0; duration: 200 }
        }
        popEnter: Transition {
            PropertyAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
        }
        popExit: Transition {
            PropertyAnimation { property: "opacity"; from: 1; to: 0; duration: 200 }
            PropertyAnimation { property: "scale"; from: 1; to: 0.95; duration: 200 }
        }
    }

    // Кнопка Меню
    Button {
        id: menuButton
        z: 99
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 20
        visible: !isNetworkError

        background: Rectangle {
            color: menuButton.hovered ? "#44ffffff" : "#22000000"
            radius: 8
            border.color: menuButton.hovered ? "white" : "#33ffffff"
            border.width: 1

            Behavior on color { ColorAnimation { duration: 150 } }
            Behavior on border.color { ColorAnimation { duration: 150 } }
        }

        contentItem: Text {
            text: "☰"
            color: "white"
            font.pixelSize: 26
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            scale: menuButton.hovered ? 1.2 : 1.0
            Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutBack } }
        }

        onClicked: menuOpen = !menuOpen
    }

    Rectangle {
        id: overlay
        anchors.fill: parent
        color: "#000"
        z: 98
        opacity: menuOpen ? 0.6 : 0.0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 300 } }

        MouseArea {
            anchors.fill: parent
            onClicked: menuOpen = false
        }
    }

    // Бокове меню
        Rectangle {
            id: sideMenu
            width: 320
            height: parent.height
            color: "#161616"
            x: menuOpen ? 0 : -width
            z: 100

            // Тінь від меню
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true; shadowColor: "black"; shadowBlur: 20
            }

            Behavior on x { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 0
                spacing: 0

                Rectangle {
                    Layout.fillWidth: true
                    height: 100
                    color: "#1f1f1f"

                    RowLayout {
                        anchors.fill: parent; anchors.margins: 20; spacing: 15
                        Image {
                            source: "FilmaCataIco.png"
                            Layout.preferredWidth: 70; Layout.preferredHeight: 70
                            fillMode: Image.PreserveAspectFit; mipmap: true
                        }
                        Column {
                            Text { text: "FilmaCata"; color: "white"; font.bold: true; font.pixelSize: 20 }
                            Text { text: "Навігація"; color: "#888"; font.pixelSize: 14 }
                        }
                    }
                }

                // Кнопки
                Column {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.topMargin: 20
                    spacing: 5

                    component SideMenuBtn: Rectangle {
                        id: smBtn
                        width: parent.width
                        height: 50
                        color: ma.containsMouse ? "#333" : "transparent"

                        property string icon: ""
                        property string label: ""
                        property bool isActive: false
                        signal clicked()

                        // Індикатор
                        Rectangle {
                            width: 4
                            height: parent.height
                            color: Material.accent
                            visible: smBtn.isActive
                            anchors.left: parent.left
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 25
                            spacing: 20
                            Text { text: icon; font.pixelSize: 20; color: smBtn.isActive ? Material.accent : "white" }
                            Text { text: label; font.pixelSize: 16; color: smBtn.isActive ? "white" : "#ccc"; font.bold: smBtn.isActive }
                        }
                        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; onClicked: smBtn.clicked() }
                    }

                    // Кнопки в боковому меню

                    SideMenuBtn {
                        label: "Головна"; icon: "🏠"
                        isActive: stack.currentItem && stack.currentItem.title === "Home"
                        onClicked: {
                            // Очищаємо стек до початкового стану
                            stack.pop(null)
                            menuOpen = false
                        }
                    }

                    SideMenuBtn {
                        label: "Фільми"; icon: "🎬"
                        isActive: stack.currentItem && stack.currentItem.title === "Films"
                        onClicked: {
                            var page = Qt.createComponent("FilmsPage.qml")
                            // Передаємо title для ідентифікації
                            stack.push(page.createObject(stack, {
                                apiClient: apiClient, favorites: favorites, title: "Films"
                            }))
                            menuOpen = false
                        }
                    }

                    SideMenuBtn {
                        label: "Серіали"; icon: "📺"
                        isActive: stack.currentItem && stack.currentItem.title === "Series"
                        onClicked: {
                            var page = Qt.createComponent("SeriesPage.qml")
                            stack.push(page.createObject(stack, {
                                apiClient: apiClient, favorites: favorites, title: "Series"
                            }))
                            menuOpen = false
                        }
                    }

                    SideMenuBtn {
                        label: "Колекція"; icon: "⭐"
                        isActive: stack.currentItem && stack.currentItem.title === "Favorites"
                        onClicked: {
                            var page = favoritesPageComponent.createObject(stack, {
                                favorites: favorites, apiClient: apiClient, stackView: stack, title: "Favorites"
                            })
                            stack.push(page)
                            menuOpen = false
                        }
                    }

                    SideMenuBtn {
                        label: "Про програму"; icon: "ℹ️"
                        isActive: stack.currentItem && stack.currentItem.title === "About"
                        onClicked: {
                            if (stack.currentItem.title !== "About") {
                                stack.push(aboutPage)
                            }
                            menuOpen = false
                        }
                    }

                    Item {
                        width: parent.width
                        height: 13
                    }

                    // Перемикач
                    Row {
                        spacing: 5
                        anchors.horizontalCenter: parent.horizontalCenter

                        Text {
                            text: "🖥️  Безрамковий режим"
                            color: "white"
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: 16
                        }

                        Switch {
                            id: fullscreenSwitch
                            checked: false
                            onCheckedChanged: {
                                if (checked) {
                                    app.prevX = app.x; app.prevY = app.y
                                    app.prevW = app.width; app.prevH = app.height
                                    app.flags = Qt.Window | Qt.FramelessWindowHint
                                    app.visibility = Window.FullScreen
                                } else {
                                    app.flags = Qt.Window
                                    app.visibility = Window.Maximized
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 80
                    color: "transparent"

                    Button {
                        text: "🚪 Вийти"
                        anchors.centerIn: parent
                        width: parent.width * 0.8; height: 45
                        background: Rectangle { color: parent.down ? "#5a0000" : "#7a0000"; radius: 8 }
                        contentItem: Text { text: parent.text; color: "white"; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                        onClicked: Qt.quit()
                    }
                }
            }
        }

    // Головна
    Component {
        id: homePage

        Rectangle {
            id: homeRoot
            color: "#050505"
            property string title: "Home"

            property var wallpapers: [
                        "https://image.tmdb.org/t/p/original/or06FN3Dka5tukK1e9sl16pB3iy.jpg",
                        "https://image.tmdb.org/t/p/original/hZkgoQYus5vegHoetLkCJzb17zJ.jpg",
                        "https://image.tmdb.org/t/p/original/qrGtVFxaD8c7et0jUtaYhyTzzPg.jpg",
                        "https://image.tmdb.org/t/p/original/zfbjgQE1uSd9wiPTX4VzsLi0rGG.jpg",
                        "https://image.tmdb.org/t/p/original/xg27NrXi7VXCGUr7MG75UqLl6Vg.jpg",
                        "https://image.tmdb.org/t/p/original/yDHYTfA3R0jFYba16jBB1ef8oIt.jpg",
                        "https://image.tmdb.org/t/p/original//9kg73Mg8WJKlB9Y2SAJzeDKAnuB.jpg",
                        "https://image.tmdb.org/t/p/original/3V4kLQg0kSqPLctI5ziYWabAZYF.jpg"
            ]

            property int currentBgIndex: 0
            property bool showBackLayer: false

            Timer {
                interval: 30000
                running: true; repeat: true
                onTriggered: {
                    homeRoot.currentBgIndex = (homeRoot.currentBgIndex + 1) % homeRoot.wallpapers.length
                    if (showBackLayer) bgFront.source = homeRoot.wallpapers[homeRoot.currentBgIndex]
                    else bgBack.source = homeRoot.wallpapers[homeRoot.currentBgIndex]
                    showBackLayer = !showBackLayer
                }
            }

            // Шар 1
            Image {
                id: bgFront
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                source: homeRoot.wallpapers[0]
                opacity: homeRoot.showBackLayer ? 0 : 1
                Behavior on opacity { NumberAnimation { duration: 2500; easing.type: Easing.InOutQuad } }
            }

            // Шар 2
            Image {
                id: bgBack
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                source: ""
                opacity: homeRoot.showBackLayer ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 2500; easing.type: Easing.InOutQuad } }
            }

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#aa000000" }
                    GradientStop { position: 0.5; color: "#66000000" }
                    GradientStop { position: 1.0; color: "#ee000000" }
                }
            }

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 40

                Column {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 5

                    Text {
                        text: "FilmaCata"
                        font.pixelSize: 48
                        font.bold: true
                        color: "white"
                        style: Text.Outline; styleColor: "black"
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                    Text {
                        text: "СЛІДКУЙ ЗА УЛЮБЛЕНИМИ ФІЛЬМАМИ ТА СЕРІАЛАМИ"
                        font.pixelSize: 14
                        font.letterSpacing: 4
                        color: "#ccc"
                        font.capitalization: Font.AllUppercase
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                }

                // Кнопки
                Column {
                    spacing: 15
                    Layout.alignment: Qt.AlignHCenter

                    component HomeBtn: Rectangle {
                        id: hb
                        width: 320; height: 60
                        radius: 12
                        color: hbMa.containsMouse ? "#ccffffff" : "#22ffffff"
                        border.width: 1
                        border.color: hbMa.containsMouse ? "white" : "#55ffffff"

                        property string text: ""
                        property string icon: ""
                        signal clicked()

                        Behavior on color { ColorAnimation { duration: 200 } }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 20; anchors.rightMargin: 20

                            Text { text: icon; font.pixelSize: 22 }
                            Text {
                                text: parent.parent.text.toUpperCase()
                                font.bold: true
                                font.pixelSize: 16
                                font.letterSpacing: 1
                                color: hbMa.containsMouse ? "black" : "white"
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignHCenter
                            }
                            Text { text: "➔"; color: hbMa.containsMouse ? "black" : "white"; font.bold: true }
                        }
                        MouseArea { id: hbMa; anchors.fill: parent; hoverEnabled: true; onClicked: hb.clicked() }
                    }

                    HomeBtn {
                        text: "Фільми"; icon: "🎬"
                        onClicked: {
                            var page = Qt.createComponent("FilmsPage.qml")
                            stack.push(page.createObject(stack, { apiClient: apiClient, favorites: favorites }))
                        }
                    }

                    HomeBtn {
                        text: "Серіали"; icon: "📺"
                        onClicked: {
                            var page = Qt.createComponent("SeriesPage.qml")
                            stack.push(page.createObject(stack, { apiClient: apiClient, favorites: favorites }))
                        }
                    }

                    HomeBtn {
                        text: "Колекція"; icon: "⭐"
                        onClicked: {
                            var page = favoritesPageComponent.createObject(stack, {
                                favorites: favorites, apiClient: apiClient, stackView: stack
                            })
                            stack.push(page)
                        }
                    }
                }
            }
                        Rectangle {
                            id: exitFab
                            width: 45
                            height: 45
                            radius: 30

                            // Позиціонування
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.margins: 40

                            color: fabMa.containsMouse ? "#666b6b" : "#33ffffff"
                            border.color: "white"
                            border.width: 1

                            scale: fabMa.pressed ? 0.6 : (fabMa.containsMouse ? 1.0 : 1.0)

                            Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutBack } }
                            Behavior on color { ColorAnimation { duration: 200 } }

                            Image {
                                anchors.centerIn: parent
                                width: 30
                                height: 30
                                fillMode: Image.PreserveAspectFit
                                source: "Exit.png"
                                mipmap: true
                            }

                            MouseArea {
                                id: fabMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor

                                onClicked: Qt.quit()
                            }
                        }
        }
    }

    // Про програму
    Component {
         id: aboutPage

         Rectangle {
            color: "#101010"
            property string title: "About"
             Image {
                 anchors.fill: parent
                 source: "https://images.unsplash.com/photo-1536440136628-849c177e76a1?q=80&w=1920&auto=format&fit=crop"
                 opacity: 0.15
                 fillMode: Image.PreserveAspectCrop
                }

             ColumnLayout {
                 anchors.centerIn: parent
                 width: Math.min(parent.width - 40, 600)
                 spacing: 25

                 Rectangle {
                     Layout.alignment: Qt.AlignHCenter
                     width: 100; height: 100
                     radius: 50
                     color: "#1f1f1f"
                     border.color: "#333"

                     Image {
                        anchors.fill: parent
                        anchors.margins: 7
                        source: "FilmaCataIco.png"
                        fillMode: Image.PreserveAspectFit
                        mipmap: true
                    }
                }

                 Column {
                     Layout.alignment: Qt.AlignHCenter
                     spacing: 5

                     Label {
                         text: "FilmaCata"
                         color: "white"
                         font.pixelSize: 36
                         font.bold: true
                         anchors.horizontalCenter: parent.horizontalCenter
                        }

                     Label {
                         text: "Твій персональний гід у світ кіно"
                         color: Material.accent
                         font.pixelSize: 16
                         font.bold: true
                         anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }

                 Rectangle {
                     Layout.fillWidth: true
                     height: 1
                     color: "#333"
                    }

                 Text {
                     text: "Цей додаток створений для зручного пошуку та відстеження улюблених\n фільмів і серіалів.\n\n" +
                           "✨ Що ви можете робити:\n" +
                           "• Шукати фільми та серіали за назвою\n" +
                           "• Дивитися трейлери та детальний опис\n" +
                           "• Додавати контент до Колекції\n" +
                           "• Відстежувати переглянуті серії та сезони"

                     color: "#ccc"
                     font.pixelSize: 16
                     lineHeight: 1.4
                     wrapMode: Text.WordWrap
                     Layout.fillWidth: true
                     horizontalAlignment: Text.AlignHCenter
                    }

                 Column {
                     Layout.alignment: Qt.AlignHCenter
                     spacing: 5

                     Text {
                         text: "Версія: 1.0.0 (Release)"
                         color: "#666"
                         font.pixelSize: 14
                         anchors.horizontalCenter: parent.horizontalCenter
                        }

                     Text {
                         text: "Дані надані The Movie Database (TMDB)"
                         color: "#666"
                         font.pixelSize: 12
                         anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }

                 Button {
                     text: "⬅ Назад"
                     Layout.alignment: Qt.AlignHCenter
                     Layout.topMargin: 20
                     width: 150
                     height: 45

                     background: Rectangle {
                         color: parent.down ? "#444" : "#333"
                         radius: 22
                         border.color: "#555"
                        }
                     contentItem: Text {
                         text: parent.text
                         color: "white"
                         font.bold: true
                         horizontalAlignment: Text.AlignHCenter
                         verticalAlignment: Text.AlignVCenter
                        }

                     onClicked: stack.pop()
                }
            }
        }
    }
    Rectangle {
        id: networkErrorOverlay
        anchors.fill: parent
        z: 2000 // Поверх усього
        color: "#101010"
        visible: isNetworkError
        opacity: isNetworkError ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 300 } }

        Column {
            anchors.centerIn: parent
            spacing: 20

            Text {
                text: "📡"
                font.pixelSize: 80
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                text: "Зв'язок з сервером розірвано"
                color: "white"
                font.bold: true
                font.pixelSize: 28
                horizontalAlignment: Text.AlignHCenter
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                text: "Перевірте підключення до інтернету та спробуйте ще раз або зайдіть пізніше"
                color: "#888"
                font.pixelSize: 16
                horizontalAlignment: Text.AlignHCenter
                anchors.horizontalCenter: parent.horizontalCenter
            }

            RowLayout {
                spacing: 20
                anchors.horizontalCenter: parent.horizontalCenter

                Button {
                    text: "Спробувати ще раз"
                    Layout.preferredWidth: 200
                    Layout.preferredHeight: 50

                    background: Rectangle {
                        color: parent.down ? "#444" : Material.accent
                        radius: 25
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "white"
                        font.bold: true
                        font.pixelSize: 16
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: {
                        isNetworkError = false

                        apiClient.getMovieGenres()
                        apiClient.getPopularMovies()
                        apiClient.getTopRatedMovies()
                        apiClient.getSeriesGenres()
                        apiClient.getPopularSeries()
                    }
                }
                Button {
                    text: "Вийти"
                    Layout.preferredWidth: 150
                    Layout.preferredHeight: 50

                    background: Rectangle {
                        color: parent.down ? "#444" : "#c91b0e"
                        radius: 25
                        border.color: "#555"
                        border.width: 1
                    }
                    contentItem: Text {
                        text: parent.text
                        color: "white"
                        font.bold: true
                        font.pixelSize: 16
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    onClicked: Qt.quit()
                }
            }
        }
    }

    Connections {
        target: apiClient
        function onConnectionError() {
            isNetworkError = true
        }
    }
    Connections {
        target: favorites
        function onFavoritesChanged() {
            if (stack.currentItem && stack.currentItem.reloadFavorites)
                stack.currentItem.reloadFavorites()
        }
    }

    Component {
        id: favoritesPageComponent
        FavoritesPage {
            favorites: favorites
            apiClient: apiClient
            stackView: stack
        }
    }

    Component.onCompleted: {
        apiClient.getMovieGenres()
        apiClient.getSeriesGenres()
    }
}
