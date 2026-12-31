import QtQuick 2.0
import QtQuick.Controls.LuneOS 2.0

Item {
    property int index: 0;
    property int count: 0;
    property bool isHorizontal: false

    property bool showSeparator: index < count - 1

    Rectangle {
        y: parent.height - WebOSPx.line(1)
        height: WebOSPx.line(1)
        width: parent.width
        color: '#ADADAD'
        visible: showSeparator && !isHorizontal
    }
    Rectangle {
        y: parent.height
        height: WebOSPx.line(1)
        width: parent.width
        color: '#ECECEC'
        visible: showSeparator && !isHorizontal
    }
    Rectangle {
        x: parent.width - WebOSPx.line(1)
        height: parent.height
        width: WebOSPx.line(1)
        color: '#ADADAD'
        visible: showSeparator && isHorizontal
    }
    Rectangle {
        x: parent.width
        height: parent.height
        width: WebOSPx.line(1)
        color: '#ECECEC'
        visible: showSeparator && isHorizontal
    }
}
