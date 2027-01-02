/*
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
// Drawn by the LuneOS style even in an app that runs with Qt's default
// style (Phone does): these are the platform's rows, not the app's
import QtQuick.Controls.LuneOS 2.0
// Units & font sizes
import LunaNext.Common 0.1
import LuneOS.Forms 1.0

/*
 * A label with a slider underneath, the way the volume rows of the legacy
 * Sounds & Ringtones app were laid out.
 *
 * "moved" fires while the user drags, "released" once when the finger leaves
 * the handle: settings that are cheap to apply follow the drag, the ones that
 * make a noise (a feedback beep, a ringtone preview) wait for the release.
 */
Item {
    id: labelAndSlider

    // A row of a group: brings its own room above and below (see GroupBox)
    readonly property bool isFormRow: true

    property alias label: labelName.text
    property alias value: slider.value
    property alias pressed: slider.pressed
    // The range, for a setting that does not run from nothing to everything -
    // screen brightness has a floor, for one.
    property alias from: slider.from
    property alias to: slider.to
    // 1 by default, with whole numbers reported; a finer step (Camera's
    // exposure moves in half or third stops) reports the value as it is
    property alias stepSize: slider.stepSize
    readonly property bool wholeNumbers: slider.stepSize >= 1 && Math.round(slider.stepSize) === slider.stepSize
    // Optional: function(value) giving the text shown right of the label,
    // e.g. "+0.5 EV"
    property var format: null

    signal moved(real value)
    signal released(real value)

    function _report(v) {
        return wholeNumbers ? Math.round(v) : v;
    }

    // As wide as what it sits in, like LabelAndSwitch: a Column (FormGroup's)
    // leaves an item with no width out of its layout
    width: parent ? parent.width : implicitWidth
    height: implicitHeight
    // An Item's 10px above and below, around the label and the slider's 52px
    implicitHeight: Units.enyoPx(20) + labelName.height + slider.implicitHeight

    Label {
        id: labelName
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.topMargin: Units.enyoPx(10)
        font.pixelSize: FontUtils.sizeToPixels("18px")
    }

    Label {
        anchors.right: parent.right
        anchors.baseline: labelName.baseline
        visible: labelAndSlider.format !== null
        text: labelAndSlider.format ? labelAndSlider.format(slider.value) : ""
        color: Colors.secondaryText
        font.pixelSize: FontUtils.sizeToPixels("18px")
    }

    Slider {
        id: slider
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: labelName.bottom

        from: 0
        to: 100
        stepSize: 1

        // Whole numbers are rounded when reported, as they always were; a
        // finer step snaps, so the handle sits on a value the setting takes
        snapMode: labelAndSlider.wholeNumbers ? Slider.NoSnap : Slider.SnapAlways

        onMoved: labelAndSlider.moved(labelAndSlider._report(slider.value))
        onPressedChanged: if (!pressed) labelAndSlider.released(labelAndSlider._report(slider.value))
    }
}
