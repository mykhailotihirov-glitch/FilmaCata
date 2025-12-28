cmake_minimum_required(VERSION 3.16)

project(FilmaCata VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick)

qt_standard_project_setup(REQUIRES 6.8)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Qml Quick Network Sql)

qt_add_executable(appFilmaCata
    main.cpp
    ApiClient.cpp
    Favorites.cpp
    ApiClient.h
    Favorites.h
    logo.rc
)

# --- QML модуль ---
qt_add_qml_module(appFilmaCata
    URI FilmaCata
    VERSION 1.0
    QML_FILES
     Main.qml
     SeriesPage.qml
     FavoritesPage.qml
     FilmsPage.qml
     SeriesSheet.qml
     MovieSheet.qml
     RESOURCES FilmaCataIco.png
     Exit.png
     FilmIco.ico
    )

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(appFilmaCata PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appFilmaCata
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appFilmaCata
    PRIVATE Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::Network
    Qt6::Sql
)

include(GNUInstallDirs)
install(TARGETS appFilmaCata
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
