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
import QtTest
import LuneOS.Forms 1.0
import LunaNext.Common 0.1

/*
 * A header on a panel with a cutout at its top edge: the icon and title, which
 * are otherwise centred, keep out from under the notch, and the window's
 * header reaches down to the notch's end so the page starts below it.
 *   qmltestrunner -import modules -import test/imports -input test/tst_app_header_notch.qml
 */
Item {
    id: page
    width: 720; height: 800

    Component {
        id: bar
        AppHeader { width: page.width; height: 81; title: "Remote" }
    }
    Component {
        id: win
        AppWindow { width: 720; height: 800; title: "App" }
    }

    TestCase {
        name: "AppHeaderNotch"
        when: windowShown

        function cleanup() { Settings.setProfile("desktop"); }

        // The title's drawn span and the icon's, in the header
        function spans(header) {
            var out = [];
            var parts = header.contentItem.children;
            for (var i = 0; i < parts.length; ++i) {
                var c = parts[i];
                if (c.visible && c.width > 0 && (c.text === header.title || c.fillMode !== undefined))
                    out.push({ from: c.mapToItem(header, 0, 0).x, to: c.mapToItem(header, 0, 0).x + c.width, what: c.text || "icon" });
            }
            return out;
        }

        function test_centred_without_a_notch() {
            var header = createTemporaryObject(bar, page);
            var s = spans(header);
            verify(s.length >= 1, "a title");
            var from = s[0].from, to = s[s.length - 1].to;
            fuzzyCompare((from + to) / 2, header.width / 2, 2);
        }

        function test_beside_a_notch_data() {
            return [
                { tag: "radon", profile: "radon", from: 324, to: 396 },
                { tag: "brax3", profile: "brax3", from: 280, to: 441 }
            ];
        }
        function test_beside_a_notch(data) {
            verify(Settings.setProfile(data.profile));
            var header = createTemporaryObject(bar, page);
            var s = spans(header);
            verify(s.length >= 1, "a title");
            for (var i = 0; i < s.length; ++i)
                verify(s[i].to <= data.from || s[i].from >= data.to,
                       s[i].what + " at " + s[i].from + ".." + s[i].to + " is under the notch at " + data.from + ".." + data.to);
            verify(s[0].from >= 0 && s[s.length - 1].to <= header.width, "inside the header");
        }

        // Settings' "Emergency Broadcast" on a radon: icon and title do not
        // both fit in the 300px beside the notch
        function test_a_long_title_beside_a_notch_is_whole() {
            verify(Settings.setProfile("radon"));
            var header = createTemporaryObject(bar, page, { height: 102, title: "Emergency Broadcast",
                                                            icon: Qt.resolvedUrl("../modules/LuneOS/Forms/images/toolbar-light.png") });
            var parts = header.contentItem.children, label = null, icon = null;
            for (var i = 0; i < parts.length; ++i) {
                if (parts[i].text === header.title) label = parts[i];
                else if (parts[i].fillMode !== undefined) icon = parts[i];
            }
            verify(label && icon);
            verify(!label.truncated, "the title is cut off in its " + label.width + " px");
            verify(!icon.visible, "the icon made way");
            // a short one keeps its icon
            header.title = "Remote";
            verify(icon.visible);
            verify(!label.truncated);
        }

        // Lower down the screen there is no notch to keep clear of
        function test_a_bar_below_the_notch_is_centred() {
            verify(Settings.setProfile("radon"));
            var header = createTemporaryObject(bar, page, { y: 300 });
            var s = spans(header);
            fuzzyCompare((s[0].from + s[s.length - 1].to) / 2, header.width / 2, 2);
        }

        function test_the_windows_header_ends_below_the_notch() {
            var plain = createTemporaryObject(win, this);
            compare(plain.headerHeight, Units.enyoPx(54));
            verify(Settings.setProfile("radon"));
            var notched = createTemporaryObject(win, this);
            compare(notched.headerHeight, 102);
            verify(Settings.setProfile("asymmetric"));
            var corner = createTemporaryObject(win, this);
            // its corner cutout ends above the toolbar's own height
            compare(corner.headerHeight, Units.enyoPx(54));
        }
    }
}
