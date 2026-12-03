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
import LuneOS.Components 1.0
import LuneOS.Forms 1.0

/*
 * The Show/Hide toggle of a password field: FormTextField and DialogLineInput
 * stay masked unless "revealable" is set, a tap on the toggle shows and masks
 * the text, predictive text stays off while it is shown, and emptying the
 * field, closing its page or taking "revealable" away masks it again.
 * AuthenticationDialog has the toggle by default:
 *   qmltestrunner -import modules -import test/imports -input test/tst_password_reveal.qml
 */
Item {
    id: page
    width: 480
    height: 800

    Column {
        id: fields
        width: 400

        FormTextField {
            id: plainPassword
            width: parent.width
            height: 50
            echoMode: TextInput.Password
        }
        FormTextField {
            id: revealablePassword
            width: parent.width
            height: 50
            echoMode: TextInput.Password
            revealable: true
        }
        FormTextField {
            id: revealableText
            width: parent.width
            height: 50
            revealable: true
        }
        Item {
            id: closingPage
            width: parent.width
            height: 50
            FormTextField {
                id: pagePassword
                anchors.fill: parent
                echoMode: TextInput.Password
                revealable: true
            }
        }
        DialogLineInput {
            id: plainLine
            anchors.verticalCenter: undefined
            echoMode: TextInput.Password
        }
        DialogLineInput {
            id: revealableLine
            anchors.verticalCenter: undefined
            echoMode: TextInput.Password
            revealable: true
        }
    }

    AuthenticationDialog {
        id: auth
        visible: false
    }

    AuthenticationDialog {
        id: authOff
        visible: false
        revealable: false
    }

    TestCase {
        name: "PasswordReveal"
        when: windowShown

        function toggleOf(item) {
            return findChild(item, "passwordRevealToggle");
        }

        function init() {
            closingPage.visible = true;
            revealablePassword.revealable = true;
            auth.visible = false;
            authOff.visible = false;
            var all = [plainPassword, revealablePassword, revealableText, pagePassword];
            for (var i = 0; i < all.length; ++i) {
                all[i].revealed = false;
                all[i].text = "";
            }
            plainLine.revealed = false;
            plainLine.text = "";
            revealableLine.revealed = false;
            revealableLine.text = "";
            auth.passwordRevealed = false;
            auth.passwordInput.text = "";
            authOff.passwordInput.text = "";
        }

        function test_default_stays_masked() {
            plainPassword.text = "secret";
            compare(plainPassword.revealable, false);
            compare(toggleOf(plainPassword).visible, false);
            plainPassword.revealed = true;
            compare(plainPassword.revealed, false, "revealed without revealable");
            compare(plainPassword.echoMode, TextInput.Password);

            plainLine.text = "secret";
            compare(plainLine.revealable, false);
            compare(toggleOf(plainLine).visible, false);
            plainLine.revealed = true;
            compare(plainLine.revealed, false);
            compare(plainLine.echoMode, TextInput.Password);
        }

        function test_plain_text_field_has_no_toggle() {
            revealableText.text = "hello";
            compare(toggleOf(revealableText).visible, false);
            revealableText.revealed = true;
            compare(revealableText.revealed, false);
            compare(revealableText.echoMode, TextInput.Normal);
        }

        function test_tap_flips_echo_mode_data() {
            return [
                { tag: "FormTextField", field: revealablePassword },
                { tag: "DialogLineInput", field: revealableLine }
            ];
        }

        function test_tap_flips_echo_mode(data) {
            var field = data.field;
            field.text = "secret";
            var toggle = toggleOf(field);
            verify(toggle.visible, "toggle shown");
            compare(field.echoMode, TextInput.Password);
            compare(toggle.text, "Show");

            mouseClick(toggle);
            compare(field.revealed, true);
            compare(field.echoMode, TextInput.Normal);
            compare(toggle.text, "Hide");
            verify(toggle.visible, "toggle stays to hide it again");

            mouseClick(toggle);
            compare(field.revealed, false);
            compare(field.echoMode, TextInput.Password);
        }

        function test_revealed_keeps_predictive_text_off_data() {
            return test_tap_flips_echo_mode_data();
        }

        function test_revealed_keeps_predictive_text_off(data) {
            var field = data.field;
            field.text = "secret";
            field.revealed = true;
            compare(field.echoMode, TextInput.Normal);
            var hints = field.inputMethodHints;
            verify(hints & Qt.ImhSensitiveData, "ImhSensitiveData");
            verify(hints & Qt.ImhNoPredictiveText, "ImhNoPredictiveText");
            verify(hints & Qt.ImhNoAutoUppercase, "ImhNoAutoUppercase");
        }

        function test_clearing_masks_again_data() {
            return test_tap_flips_echo_mode_data();
        }

        function test_clearing_masks_again(data) {
            var field = data.field;
            field.text = "secret";
            field.revealed = true;
            compare(field.echoMode, TextInput.Normal);
            field.text = "";
            compare(field.revealed, false);
            compare(field.echoMode, TextInput.Password);
        }

        function test_closing_page_masks_again() {
            pagePassword.text = "secret";
            pagePassword.revealed = true;
            compare(pagePassword.echoMode, TextInput.Normal);
            closingPage.visible = false;
            compare(pagePassword.revealed, false);
            compare(pagePassword.echoMode, TextInput.Password);
            closingPage.visible = true;
            compare(pagePassword.echoMode, TextInput.Password, "still masked when shown again");
        }

        function test_revealable_off_masks_again() {
            revealablePassword.text = "secret";
            revealablePassword.revealed = true;
            revealablePassword.revealable = false;
            compare(revealablePassword.revealed, false);
            compare(revealablePassword.echoMode, TextInput.Password);
            compare(toggleOf(revealablePassword).visible, false);
        }

        function test_authentication_dialog() {
            compare(auth.revealable, true, "on by default");
            auth.visible = true;
            var input = auth.passwordInput;
            input.text = "secret";
            var toggle = toggleOf(auth);
            verify(toggle.visible, "toggle shown");
            compare(input.echoMode, TextInput.Password);

            mouseClick(toggle);
            compare(auth.passwordRevealed, true);
            compare(input.echoMode, TextInput.Normal);
            verify(input.inputMethodHints & Qt.ImhNoPredictiveText, "ImhNoPredictiveText");
            verify(input.inputMethodHints & Qt.ImhSensitiveData, "ImhSensitiveData");

            input.text = "";
            compare(input.echoMode, TextInput.Password, "emptied");

            input.text = "secret";
            auth.passwordRevealed = true;
            auth.visible = false;
            compare(input.echoMode, TextInput.Password, "closed");
        }

        function test_authentication_dialog_can_turn_it_off() {
            authOff.visible = true;
            authOff.passwordInput.text = "secret";
            compare(toggleOf(authOff).visible, false);
            authOff.passwordRevealed = true;
            compare(authOff.passwordRevealed, false);
            compare(authOff.passwordInput.echoMode, TextInput.Password);
        }
    }
}
