/*
 * (c) 2017 Christophe Chapuis <chris.chapuis@gmail.com>
 *
 * This program is free software: you can redistribute it and/or modify it
 * under the terms of the GNU General Public License version 3, as published
 * by the Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful, but
 * WITHOUT ANY WARRANTY; without even the implied warranties of
 * MERCHANTABILITY, SATISFACTORY QUALITY, or FITNESS FOR A PARTICULAR
 * PURPOSE.  See the GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License along
 * with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

import QtQuick 2.9
import QtQuick.Controls 2.2
// Drawn by the LuneOS style even in an app that runs with Qt's default
// style (Phone does): these are the platform's rows, not the app's
import QtQuick.Controls.LuneOS 2.0
// Units & font sizes
import LunaNext.Common 0.1

Item {
    // A row of a group: brings its own room above and below (see GroupBox)
    readonly property bool isFormRow: true

    property alias label: labelName.text
    property alias value: labelValue.text

    // Both, so the row is sized correctly whether it is laid out by a
    // Column (which reads height) or by a GroupBox (which reads implicit).
    // As wide as what it sits in, like LabelAndSwitch: a Column (FormGroup's)
    // leaves an item with no width out of its layout
    width: parent ? parent.width : implicitWidth
    height: implicitHeight
    implicitHeight: Units.enyoPx(44)
    Label {
        id: labelName
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        font.pixelSize: FontUtils.sizeToPixels("18px")
    }
    Label {
        id: labelValue
        // Held to the right of the label rather than only to the right edge:
        // a long value used to run underneath the label instead of being cut
        // short, and the two overlapped.
        anchors.left: labelName.right
        anchors.leftMargin: Units.gu(1)
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideRight
        font.pixelSize: FontUtils.sizeToPixels("18px")
    }
}
