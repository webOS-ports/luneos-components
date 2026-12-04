#!/bin/sh
# Run the components gallery on a development machine, in the LuneOS style.
# Under Qt 6 the style is named by its module: QT_QUICK_CONTROLS_STYLE=LuneOS
# looks for a module called "LuneOS" and no control loads. qmlscene is
# deprecated in Qt 6; qml runs the same file.
cd "$(dirname "$0")" || exit 1
QT_QUICK_CONTROLS_STYLE=QtQuick.Controls.LuneOS \
    exec qml -I modules -I test/imports examples/gallery/gallery.qml "$@"
