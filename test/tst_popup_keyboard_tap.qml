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
 * A tap on a control in a popup that has the on-screen keyboard up. The
 * style's controls do not take the focus at a press: the field would lose it,
 * the keyboard go, the popup move back to the middle of the window, and the
 * finger come up beside the control. Tab still reaches them. Run with
 * test/run-tests.sh (the LuneOS style).
 */
Item {
    id: window
    width: 480
    height: 800

    Popup {
        id: popup
        width: 320

        Column {
            width: parent.width
            spacing: 4

            TextField {
                id: field
                width: parent.width
            }
            TabBar {
                width: parent.width
                TabButton { objectName: "TabButton"; text: "One" }
                TabButton { text: "Two" }
            }
            CheckBox { objectName: "CheckBox"; text: "Check" }
            RadioButton { objectName: "RadioButton"; text: "Radio" }
            Switch { objectName: "Switch" }
            ComboBox { objectName: "ComboBox"; model: ["a", "b"] }
            Slider { objectName: "Slider"; width: parent.width }
            RangeSlider { objectName: "RangeSlider"; width: parent.width }
            ToolButton { objectName: "ToolButton"; text: "Tool" }
            Button { objectName: "Button"; text: "OK" }
        }
    }

    SignalSpy {
        id: clickedSpy
        signalName: "clicked"
    }

    TestCase {
        name: "PopupKeyboardTap"
        when: windowShown

        readonly property real keys: 330

        function find(item, name) {
            if (item.objectName === name)
                return item;
            for (var i = 0; i < item.children.length; ++i) {
                var found = find(item.children[i], name);
                if (found)
                    return found;
            }
            return null;
        }

        // The keyboard is up for as long as the field has the focus.
        function init() {
            popup._keyboard.heightForTest = Qt.binding(function () { return field.activeFocus ? keys : 0; });
            popup.open();
            tryCompare(popup, "opened", true);
            field.forceActiveFocus();
            tryCompare(popup._keyboard, "height", keys);
        }

        function cleanup() {
            popup._keyboard.heightForTest = -1;
            popup.close();
            tryCompare(popup, "visible", false);
        }

        function test_a_tap_leaves_the_keyboard_up_data() {
            return [
                { tag: "Button", clicks: true },
                { tag: "ToolButton", clicks: true },
                { tag: "TabButton", clicks: true },
                { tag: "CheckBox", clicks: true },
                { tag: "RadioButton", clicks: true },
                { tag: "Switch", clicks: true },
                { tag: "ComboBox", clicks: false },
                { tag: "Slider", clicks: false },
                { tag: "RangeSlider", clicks: false }
            ];
        }

        function test_a_tap_leaves_the_keyboard_up(data) {
            var control = find(popup.contentItem, data.tag);
            verify(control !== null);
            waitForRendering(control);
            var y = popup.y;
            clickedSpy.target = data.clicks ? control : null;
            clickedSpy.clear();

            // The finger stays where it is, whatever the popup does
            var at = control.mapToItem(window, control.width / 2, control.height / 2);
            var finger = touchEvent(window);
            finger.press(0, window, at.x, at.y).commit();
            wait(50);
            verify(field.activeFocus, "the field kept the focus at the press");
            compare(popup._keyboard.height, keys);
            compare(popup.y, y);
            // No finger is quite still
            finger.move(0, window, at.x + 2, at.y + 1).commit();
            finger.release(0, window, at.x + 2, at.y + 1).commit();
            if (data.clicks)
                compare(clickedSpy.count, 1);
            if (data.tag === "ComboBox") {
                tryCompare(control.popup, "opened", true);
                control.popup.close();
                tryCompare(control.popup, "visible", false);
            }
        }

        // With a hardware keyboard there is no finger: Tab goes from the
        // field over every control, and Space presses the one it is on.
        function test_tab_reaches_the_controls() {
            var reached = [];
            var last = null;
            for (var i = 0; i < 12; ++i) {
                keyClick(Qt.Key_Tab);
                var item = window.Window.activeFocusItem;
                if (item === field)
                    break;
                if (item && item.objectName !== "" && item !== last)
                    reached.push(item.objectName);
                last = item;
            }
            // A RangeSlider hands the focus to its two handles
            ["TabButton", "CheckBox", "RadioButton", "Switch", "ComboBox", "Slider", "ToolButton",
             "Button"].forEach(function (name) {
                verify(reached.indexOf(name) >= 0, "Tab reached " + name + " (" + reached.join(", ") + ")");
            });

            var button = find(popup.contentItem, "Button");
            button.forceActiveFocus();
            clickedSpy.target = button;
            clickedSpy.clear();
            keyClick(Qt.Key_Space);
            compare(clickedSpy.count, 1);
        }
    }
}
