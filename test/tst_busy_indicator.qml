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

import QtQuick
import QtQuick.Controls
import QtTest

/*
 * The style's BusyIndicator: its ring turns about its own centre (it does
 * not wobble), and is white on a dark background:
 *   QT_QUICK_CONTROLS_STYLE=QtQuick.Controls.LuneOS \
 *   qmltestrunner -import modules -import test/imports -input test/tst_busy_indicator.qml
 */
Item {
    id: root
    width: 480
    height: 800

    BusyIndicator {
        id: plain
        x: 20; y: 20
    }

    ToolBar {
        x: 20; y: 120; width: 440
        BusyIndicator {
            id: inBar
        }
    }

    BusyIndicator {
        id: onDark
        x: 20; y: 220
        palette.window: "#202020"
    }

    BusyIndicator {
        id: sized
        x: 20; y: 320
        width: 36; height: 50
    }

    // The ring's picture, still and at its own size, on a grey it shows on.
    Rectangle {
        id: stage
        x: 200; y: 300
        width: 100; height: 100
        color: "#808080"
        Image {
            id: still
            x: (stage.width - width) / 2
            y: (stage.height - height) / 2
        }
    }

    TestCase {
        name: "BusyIndicator"
        when: windowShown

        function ring(indicator) {
            return indicator.contentItem.children[0];
        }

        function test_light_background_dark_ring() {
            verify(String(ring(plain).source).endsWith("images/spinner-light.png"), ring(plain).source);
        }

        function test_toolbar_white_ring() {
            verify(String(ring(inBar).source).endsWith("images/spinner-dark.png"), ring(inBar).source);
        }

        function test_dark_palette_white_ring() {
            verify(String(ring(onDark).source).endsWith("images/spinner-dark.png"), ring(onDark).source);
        }

        // Left at its own size the ring is its picture's 60px; given a size,
        // it fits inside the padding, square and in the middle.
        function test_ring_size() {
            compare(ring(plain).width, 60);
            compare(ring(plain).height, 60);
            var r = ring(sized);
            compare(r.width, 36 - sized.leftPadding - sized.rightPadding);
            compare(r.height, r.width);
            var c = r.mapToItem(sized, r.width / 2, r.height / 2);
            compare(c.x, 18);
            compare(c.y, 25);
        }

        // The middles of the first and last run of ring pixels along a row
        // (or a column) of the grabbed stage: the two dots it crosses, cut
        // through their centres.
        function dotMiddles(img, horizontal, at) {
            var runs = [], start = -1;
            for (var i = 0; i <= stage.width; i++) {
                var on = false;
                if (i < stage.width) {
                    var c = horizontal ? img.pixel(i, at) : img.pixel(at, i);
                    on = Math.abs(c.r - 0.5) + Math.abs(c.g - 0.5) + Math.abs(c.b - 0.5) > 0.3;
                }
                if (on && start < 0)
                    start = i;
                if (!on && start >= 0) {
                    runs.push((start + i - 1) / 2);
                    start = -1;
                }
            }
            verify(runs.length >= 2, "the ring's dots not found");
            return [runs[0], runs[runs.length - 1]];
        }

        // The ring is turned about its picture's centre, so that is where the
        // ring's own centre must be, or it wobbles. The legacy frame's was
        // 3px right and 2.5px below it.
        function test_ring_centred_data() {
            return [ { tag: "light", indicator: plain }, { tag: "dark", indicator: onDark } ];
        }

        function test_ring_centred(data) {
            var r = ring(data.indicator);
            compare(r.implicitWidth, r.implicitHeight, "the ring's picture is square");
            still.source = Qt.resolvedUrl(r.source, r);
            tryCompare(still, "status", Image.Ready);
            waitForRendering(stage);
            var img = grabImage(stage);
            var mid = (stage.width - 1) / 2;    // the picture's centre, in pixels
            var row = dotMiddles(img, true, Math.floor(mid + 0.5));
            var col = dotMiddles(img, false, Math.floor(mid + 0.5));
            var cx = (row[0] + row[1]) / 2, cy = (col[0] + col[1]) / 2;
            verify(Math.abs(cx - mid) <= 0.5 && Math.abs(cy - mid) <= 0.5,
                   "ring centre " + cx + "," + cy + ", picture centre " + mid + "," + mid);
        }
    }
}
