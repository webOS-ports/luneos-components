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
import "data/combobox-items.js" as Items

/*
 * The LuneOS ComboBox's popup shows every entry's text, whatever kind of
 * model the box has: a JS array of objects (from a .js library or a QML
 * property) with textRole, a ListModel with textRole, or a plain list of
 * strings. A JS array reaches the style's delegate as a QVariantList, which
 * Array.isArray() does not recognise, and once left every option of such a
 * box blank. Run under the LuneOS style:
 *   QT_QUICK_CONTROLS_STYLE=QtQuick.Controls.LuneOS \
 *   qmltestrunner -import modules -import test/imports -input test/tst_combobox.qml
 */
Item {
    id: page
    width: 480
    height: 800

    property var inlineItems: [
        { text: "PEAP", value: "peap" },
        { text: "TLS", value: "tls" },
        { text: "TTLS", value: "ttls" }
    ]

    ListModel {
        id: listModel
        ListElement { text: "PEAP"; value: "peap" }
        ListElement { text: "TLS"; value: "tls" }
        ListElement { text: "TTLS"; value: "ttls" }
    }

    ComboBox {
        id: libraryArrayBox
        width: 300
        textRole: "text"
        valueRole: "value"
        model: Items.methods
    }
    ComboBox {
        id: inlineArrayBox
        width: 300
        textRole: "text"
        valueRole: "value"
        model: page.inlineItems
    }
    ComboBox {
        id: listModelBox
        width: 300
        textRole: "text"
        valueRole: "value"
        model: listModel
    }
    ComboBox {
        id: stringsBox
        width: 300
        model: ["PEAP", "TLS", "TTLS"]
    }

    TestCase {
        name: "ComboBox"
        when: windowShown

        function optionTexts(box) {
            box.popup.open();
            tryCompare(box.popup, "opened", true);
            var view = box.popup.contentItem;
            var texts = [];
            for (var i = 0; i < box.count; i++) {
                view.positionViewAtIndex(i, ListView.Contain);
                view.forceLayout();
                var item = view.itemAtIndex(i);
                verify(item, "no delegate for entry " + i);
                texts.push(item.text);
            }
            box.popup.close();
            tryCompare(box.popup, "visible", false);
            return texts;
        }

        function test_options_data() {
            return [
                { tag: "JS array from a .js library", box: libraryArrayBox },
                { tag: "JS array from a QML property", box: inlineArrayBox },
                { tag: "ListModel", box: listModelBox },
                { tag: "list of strings", box: stringsBox }
            ];
        }

        function test_options(data) {
            compare(data.box.count, 3);
            compare(optionTexts(data.box), ["PEAP", "TLS", "TTLS"]);
        }

        function test_displayTextAndValue_data() {
            return test_options_data().slice(0, 3);
        }

        // The closed box and the value a page reads keep following the
        // current entry: the delegate fix must not change those.
        function test_displayTextAndValue(data) {
            data.box.currentIndex = 1;
            compare(data.box.displayText, "TLS");
            compare(data.box.currentValue, "tls");
            data.box.currentIndex = 0;
        }
    }
}
