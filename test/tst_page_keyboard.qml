import QtQuick
import QtQuick.Controls
import QtTest
import LuneOS.Forms

/*
 * SettingsPageContent and the on-screen keyboard: with one up the page can
 * be scrolled until its end is above the keys, the field being typed in is
 * brought into view, and the page goes back once the keyboard is gone. Run
 * with test/run-tests.sh (the LuneOS style).
 */
Item {
    id: window
    width: 480
    height: 800

    SettingsPageContent {
        id: page

        TextField { id: first; width: parent.width; height: 50 }
        Item { width: 10; height: 1000 }
        TextField { id: last; width: parent.width; height: 50 }
        Item { width: 10; height: 40 }
    }

    TextField { id: outside; width: 100; height: 50 }

    TestCase {
        name: "PageKeyboard"
        when: windowShown

        readonly property int kb: 360   // the lower 45% of 800

        function init() {
            outside.forceActiveFocus();
            page._keyboard.heightForTest = 0;
            page.contentY = 0;
            wait(0);
        }

        // Where the field is, from the top of the page's visible part
        function topOf(field) {
            return field.mapToItem(page, 0, 0).y;
        }
        function end() {
            return page.contentHeight - page.height;
        }

        function test_no_keyboard_no_change() {
            compare(page.bottomMargin, 0);
            page.contentY = end();
            last.forceActiveFocus();
            wait(20);
            compare(page.contentY, end());
        }

        function test_field_behind_the_keys_comes_into_view() {
            page.contentY = end();
            last.forceActiveFocus();
            verify(topOf(last) > page.height - kb, "the keys would cover it");
            page._keyboard.heightForTest = kb;
            tryVerify(function() {
                return topOf(last) >= 0 && topOf(last) + last.height <= page.height - kb;
            });
        }

        function test_next_field_with_the_keyboard_up() {
            page._keyboard.heightForTest = kb;
            first.forceActiveFocus();
            wait(20);
            compare(page.contentY, 0, "a field in view does not move the page");
            last.forceActiveFocus();
            tryVerify(function() { return topOf(last) + last.height <= page.height - kb; });
            first.forceActiveFocus();
            tryVerify(function() { return topOf(first) >= 0; });
        }

        function test_page_goes_back_without_the_keyboard() {
            page.contentY = end();
            last.forceActiveFocus();
            page._keyboard.heightForTest = kb;
            tryVerify(function() { return page.contentY > end(); });
            page._keyboard.heightForTest = 0;
            tryVerify(function() { return page.contentY <= end() + 0.5; });
        }

        function test_field_elsewhere_leaves_the_page() {
            page._keyboard.heightForTest = kb;
            outside.forceActiveFocus();
            wait(20);
            compare(page.contentY, 0);
        }
    }
}
