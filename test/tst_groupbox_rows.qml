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
import LuneOS.Forms 1.0
import LunaNext.Common 0.1

/*
 * A GroupBox leaves only its edge around rows, which bring their own room,
 * and pads loose content. It finds out which it has by looking at what is in
 * it, and must not look at what a list shows: that depends on the list's
 * height, which depends on the answer.
 *   qmltestrunner -import modules -import test/imports -input test/tst_groupbox_rows.qml
 */
Item {
    id: page
    width: 400; height: 600

    GroupBox {
        id: rows
        width: 400
        Column {
            width: parent.width
            LabelAndValue { label: "One"; value: "1" }
            LabelAndValue { label: "Two"; value: "2" }
        }
    }

    GroupBox {
        id: loose
        y: 150; width: 400
        Rectangle { width: 100; height: 40 }
    }

    Component {
        id: withList
        GroupBox {
            width: 400; height: 300
            title: "Pick one"
            property alias list: list
            ListPicker {
                id: list
                anchors.fill: parent
                entries: [{ title: "A" }, { title: "B" }, { title: "C" }, { title: "D" },
                          { title: "E" }, { title: "F" }, { title: "G" }, { title: "H" }]
            }
        }
    }

    Component {
        id: withView
        GroupBox {
            width: 400; height: 200
            ListView {
                anchors.fill: parent
                model: 30
                delegate: ItemDelegate { width: ListView.view.width; text: "Row " + index }
            }
        }
    }

    TestCase {
        name: "GroupBoxRows"
        when: windowShown

        function test_rows_get_only_the_edge() {
            compare(rows.topPadding, Units.enyoPx(2));
            compare(rows.bottomPadding, Units.enyoPx(2));
        }

        function test_loose_content_is_padded() {
            compare(loose.topPadding, Units.enyoPx(8));
            compare(loose.bottomPadding, Units.enyoPx(8));
        }

        // Remote's picker page: a ListPicker filling a group
        function test_a_list_in_a_group_is_no_binding_loop_data() {
            return [{ tag: "ListPicker", component: withList }, { tag: "ListView", component: withView }];
        }
        function test_a_list_in_a_group_is_no_binding_loop(data) {
            failOnWarning(/Binding loop/);
            var group = createTemporaryObject(data.component, page);
            verify(group);
            waitForRendering(group);
            group.height = 120;
            waitForRendering(group);
            group.height = 400;
            waitForRendering(group);
            compare(group.bottomPadding, Units.enyoPx(8));
        }
    }
}
