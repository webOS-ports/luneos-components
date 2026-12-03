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
import LunaNext.Common 0.1

/*
 * "Show" / "Hide" for a password field: a tap shows what was typed, another
 * masks it again. FormTextField, DialogLineInput and AuthenticationDialog
 * place one at their right edge when "revealable" is set.
 *
 * Point "target" at the TextInput or TextField. The toggle is there only while
 * the target is a password field (or is one this toggle has revealed), so a
 * plain text field never grows one.
 *
 * Revealing switches the target's echoMode to Normal and back to the masking
 * mode it had. Qt only keeps predictive text and learning off by itself while
 * a field is masked, so revealing adds ImhSensitiveData, ImhNoPredictiveText
 * and ImhNoAutoUppercase to the target's inputMethodHints first; they are left
 * there when it masks again, where Qt asks for them anyway.
 *
 * It masks again on its own when the field is emptied, when the field stops
 * being shown (its page or dialog closed) and when "available" goes false.
 * A tap does not take focus from the field, so the keyboard stays up.
 */
Text {
    id: toggle

    // A TextInput or TextField: the style's TextField is not a TextInput to
    // QML, so this cannot be typed more closely
    property Item target: null
    // False takes the toggle away and masks the field again
    property bool available: true
    property bool revealed: false

    readonly property int revealHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase

    // The echoMode to go back to, as it was when the field was revealed, and
    // whether this toggle is the one that unmasked it
    property int __maskedEchoMode: TextInput.Password
    property bool __unmasked: false

    function __masking() {
        return target !== null &&
               (target.echoMode === TextInput.Password ||
                target.echoMode === TextInput.PasswordEchoOnEdit);
    }

    visible: available && target !== null && (revealed || __masking())

    text: revealed ? qsTr("Hide") : qsTr("Show")
    font.family: "Prelude"
    font.pixelSize: FontUtils.sizeToPixels("medium")
    font.bold: true
    color: "#4b4b4b"
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignHCenter

    onRevealedChanged: {
        if (!target)
            return;
        if (revealed) {
            if (!available || !__masking()) {
                // Nothing masked to show, or not allowed to
                revealed = false;
                return;
            }
            __maskedEchoMode = target.echoMode;
            target.inputMethodHints = target.inputMethodHints | revealHints;
            target.echoMode = TextInput.Normal;
            __unmasked = true;
        } else if (__unmasked) {
            __unmasked = false;
            target.echoMode = __maskedEchoMode;
        }
    }

    onAvailableChanged: if (!available) revealed = false

    Connections {
        target: toggle.target
        function onTextChanged() {
            if (toggle.target.text.length === 0)
                toggle.revealed = false;
        }
        function onVisibleChanged() {
            if (!toggle.target.visible)
                toggle.revealed = false;
        }
    }

    MouseArea {
        // Easier to hit than the word alone
        anchors.fill: parent
        anchors.margins: -Units.gu(0.5)
        onClicked: toggle.revealed = !toggle.revealed
    }
}
