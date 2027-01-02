import QtQuick 2.0
import QtTest 1.0
import LunaNext.Common 0.1

/*
 * webOS's PIN pad had 30 px digits and a 50 px delete image, at 10 px to the
 * grid unit. The font size names come out larger: "x-large" is 40.
 */
Item {
    id: root
    width: 400
    height: 400

    TestCase {
        name: "PinButton"
        when: windowShown

        function child(item, property) {
            for (var i = 0; i < item.children.length; i++)
                if (item.children[i][property] !== undefined && item.children[i].border === undefined)
                    return item.children[i];
            fail("no child with " + property);
        }

        function test_sizes_data() {
            return [ { tag: "tp" }, { tag: "n7" }, { tag: "n5" } ];
        }

        function test_sizes(data) {
            Settings.setProfile(data.tag);
            // Not in the module's qmldir
            var button = Qt.createComponent("../modules/LuneOS/Passcode/PinButton.qml");
            compare(button.status, Component.Ready, button.errorString());
            var digit = createTemporaryObject(button, root, { width: Units.gu(10.6), height: Units.gu(5.5), caption: "5" });
            fuzzyCompare(child(digit, "font").font.pixelSize, Units.gu(3), 1);
            var del = createTemporaryObject(button, root, { width: Units.gu(10.6), height: Units.gu(5.5), caption: "\b",
                                            imgSource: "images/icon-delete.png" });
            var image = child(del, "fillMode");
            fuzzyCompare(image.width, Units.gu(5), 1);
            fuzzyCompare(image.height, Units.gu(5), 1);
            fuzzyCompare(image.x + image.width / 2, del.width / 2, 1);
        }
    }
}
