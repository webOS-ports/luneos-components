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

        // The glow of a held key fills it, with webOS's 10 px border
        function test_highlight_data() { return test_sizes_data(); }

        function test_highlight(data) {
            Settings.setProfile(data.tag);
            var component = Qt.createComponent("../modules/LuneOS/Passcode/PinButton.qml");
            var key = createTemporaryObject(component, root, { width: Units.gu(10.6), height: Units.gu(5.5), caption: "5" });
            var glow = null;
            for (var i = 0; i < key.children.length; i++)
                if (key.children[i].border !== undefined)
                    glow = key.children[i];
            tryCompare(glow, "status", Image.Ready);
            verify(!glow.visible);
            fuzzyCompare(glow.width * glow.scale, key.width, 0.1);
            fuzzyCompare(glow.height * glow.scale, key.height, 0.1);
            fuzzyCompare(glow.border.left * glow.scale, Units.gu(1), 0.5);
            fuzzyCompare(glow.sourceSize.height * glow.scale, Units.gu(5.5), 0.5);
        }

        function darkLines(item) {
            var found = [];
            if (item.color !== undefined && item.radius !== undefined
                    && Math.abs(item.color.a - 0.4) < 0.01)
                found.push(item);
            for (var i = 0; i < item.children.length; i++)
                found = found.concat(darkLines(item.children[i]));
            return found;
        }

        // webOS's lines were a pixel of its own, not of a denser screen
        function test_grid_data() { return test_sizes_data(); }

        function test_grid(data) {
            Settings.setProfile(data.tag);
            var component = Qt.createComponent("../modules/LuneOS/Passcode/PinPad.qml");
            compare(component.status, Component.Ready, component.errorString());
            var pad = createTemporaryObject(component, root);
            var line = Math.max(1, Math.round(Units.gu(0.1)));
            var lines = darkLines(pad);
            compare(lines.length, 7);
            lines.forEach(function(l) { compare(Math.min(l.width, l.height), line); });
            // The first ends where the keys begin
            compare(lines[0].mapToItem(pad, 0, line).y, Units.gu(0.4));
        }
    }
}
