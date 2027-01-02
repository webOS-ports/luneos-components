/*
 * (c) 2013 Simon Busch <morphis@gravedo.de>
 * (c) 2017 Christophe Chapuis <chris.chapuis@gmail.com>
 * (c) 2026 Herman van Hazendonk <github.com@herrie.org>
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

// Theme specific properties
import QtQuick.Controls.LuneOS 2.0
// Units & font sizes
import LunaNext.Common 0.1

/*
 * The light toolbar at the top of a settings-style app: the app's icon and its
 * title, together in the middle, and the current page's action on the right.
 * webOS's preference apps all wore this: a 54px enyo-toolbar-light with a 48px
 * icon, 10px, and the title in 20px type, over a 3px shadow. A title that
 * would run into the action moves over, then shrinks, and only then elides.
 *
 * Going back is normally left to the back gesture. "showBack" puts a Back
 * key in front as well, for an app that is often driven without the gesture
 * area (Remote, on a tablet in a stand); it emits backClicked().
 */
Pane {
    id: root

    property string title
    // Pass it through Qt.resolvedUrl(): Qt 6 no longer resolves a relative
    // url where it is assigned, so a bare "images/icon.png" would be looked
    // for next to this file instead of the app's.
    property url icon
    property alias actionComponent: actionLoader.sourceComponent
    // The header has little room: with a Back key the icon goes. The title
    // finds its own size.
    property bool compact: false
    property bool showBack: false

    signal backClicked()

    padding: 0

    implicitHeight: Units.enyoPx(54)
    // The 3px shadow is drawn under the header, outside it. What comes after
    // the header in its parent covers it unless the header is raised (as
    // AppWindow does); not raised here, or a header used as a bar inside a
    // page or as a background would lie over its neighbours.

    background: Item {
        ArtBorderImage {
            anchors.fill: parent
            source: Qt.resolvedUrl("images/toolbar-light.png")
            border.left: 6; border.top: 3
            border.right: 6; border.bottom: 3
            horizontalTileMode: BorderImage.Repeat
        }
        Image {
            anchors.top: parent.bottom
            width: parent.width
            height: Units.enyoPx(3)
            source: "images/header-shadow.png"
        }
    }

    /*
     * Where the panel has a cutout over the header (a notch), as spans of the
     * header's width, with a little air either side. The cutouts are the
     * screen's, and the window is taken to fill it, as a card does.
     */
    readonly property var _notches: {
        var cutouts = Settings.displayCutouts || [];
        if (cutouts.length === 0 || root.width <= 0)
            return [];
        // read, so that a header that moves looks again
        var moved = root.x + root.y + root.height + (root.parent ? root.parent.x + root.parent.y : 0);
        var origin = root.mapToItem(null, 0, 0);
        var air = Units.enyoPx(6);
        var spans = [];
        for (var i = 0; i < cutouts.length; ++i) {
            var c = cutouts[i];
            if (c.y < origin.y + root.height && c.y + c.height > origin.y
                    && c.x < origin.x + root.width && c.x + c.width > origin.x)
                spans.push({ from: c.x - origin.x - air, to: c.x + c.width - origin.x + air });
        }
        return spans;
    }

    // The room between the Back key and the action, and of that the larger
    // side of a notch
    readonly property var _room: {
        var left = backButton.x + backButton.width + Units.enyoPx(10);
        var right = width - (actionLoader.width > 0 ? actionLoader.width + Units.enyoPx(25) : Units.enyoPx(10));
        var beside = false;
        for (var i = 0; i < _notches.length; ++i) {
            var n = _notches[i];
            if (n.to <= left || n.from >= right)
                continue;
            beside = true;
            if (n.from - left >= right - n.to)
                right = Math.max(left, n.from);
            else
                left = Math.min(right, n.to);
        }
        return { left: left, right: right, beside: beside };
    }
    readonly property real _left: _room.left
    readonly property real _right: _room.right
    // Beside a notch there can be too little room for the icon and the whole
    // title, even at its smallest: the icon goes, as it does for a Back key
    readonly property bool _iconCrowdedOut: _room.beside
            && _right - _left < Math.min(Units.enyoPx(48), height) + Units.enyoPx(10) + Math.ceil(smallTitleMetrics.advanceWidth) + 2
    readonly property real _iconRoom: iconImage.visible ? iconImage.width + Units.enyoPx(10) : 0
    readonly property real _contentWidth: Math.min(_iconRoom + Math.ceil(titleMetrics.advanceWidth) + 2, _right - _left)
    // The icon and title start centred in the header if they fit there, and
    // beside a notch in the middle of the room that is left
    readonly property real _contentX: _room.beside
            ? _left + (_right - _left - _contentWidth) / 2
            : Math.max(_left, Math.min((width - _contentWidth) / 2, _right - _contentWidth))

    TextMetrics {
        id: smallTitleMetrics
        font.family: "Prelude"
        font.pixelSize: FontUtils.sizeToPixels("14px")
        text: root.title
    }

    TextMetrics {
        id: titleMetrics
        font.family: "Prelude"
        font.pixelSize: FontUtils.sizeToPixels("20px")
        text: root.title
    }

    Button {
        id: backButton

        anchors.left: parent.left
        anchors.leftMargin: visible ? Units.gu(1) : 0
        anchors.verticalCenter: parent.verticalCenter
        width: visible ? implicitWidth : 0

        visible: root.showBack
        text: "Back"
        LuneOSButton.mainColor: LuneOSButton.secondaryColor

        onClicked: root.backClicked()
    }

    Image {
        id: iconImage

        x: root._contentX
        anchors.verticalCenter: parent.verticalCenter
        height: Math.min(Units.enyoPx(48), parent.height)
        width: visible ? height : 0
        // In a compact header the icon gives way to the Back key: the title
        // is what says where you are
        visible: root.icon.toString() !== "" && !(root.compact && root.showBack) && !root._iconCrowdedOut

        source: root.icon
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
    }

    Label {
        // Bounded by the page's action, rather than running underneath it
        x: root._contentX + root._iconRoom
        width: root._contentWidth - root._iconRoom
        height: parent.height
        verticalAlignment: Text.AlignVCenter

        text: root.title
        elide: Text.ElideRight
        font.pixelSize: FontUtils.sizeToPixels("20px")
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: FontUtils.sizeToPixels("14px")
    }

    Loader {
        id: actionLoader

        anchors.right: parent.right
        anchors.rightMargin: Units.gu(1.5)
        anchors.verticalCenter: parent.verticalCenter
    }
}
