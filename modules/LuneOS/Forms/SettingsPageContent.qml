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
import QtQuick.Controls 2.2
import QtQuick.Window 2.2
// Drawn by the LuneOS style even in an app that runs with Qt's default
// style (Phone does): these are the platform's rows, not the app's
import QtQuick.Controls.LuneOS 2.0
// Units & font sizes
import LunaNext.Common 0.1
import LuneOS.Components 1.0

/*
 * The scrolling body of a settings page: everything declared inside lands in
 * a vertical column, one group under the next.
 *
 * The column is capped and centred rather than stretched. That is what the
 * legacy apps did too - every one of them wrapped its rows in Enyo's
 * "box-center" - and it is what makes the same page read correctly on a phone
 * and on a tablet: on a phone the cap is wider than the screen, so the column
 * simply fills it, while on a tablet the rows stay a comfortable line length
 * instead of stretching a switch a foot away from its label.
 *
 * While the on-screen keyboard is up the page can be scrolled until its end
 * is above it, and the field being typed in is brought into view.
 */
Flickable {
    id: pageContent

    default property alias contentChildren: contentColumn.data
    property alias spacing: contentColumn.spacing
    // Widen or narrow the column for a page that needs it (a list of printers
    // can take more width than a column of switches).
    property real maximumContentWidth: Units.enyoPx(500)

    readonly property real columnWidth: contentColumn.width

    anchors.fill: parent
    anchors.margins: Units.gu(1)

    contentWidth: width
    contentHeight: contentColumn.y + contentColumn.height
    flickableDirection: Flickable.AutoFlickIfNeeded
    clip: true

    // The room the keyboard takes, which the page can be scrolled clear of
    bottomMargin: _keyboard.height
    property KeyboardInset _keyboard: KeyboardInset { item: pageContent }

    // The field being typed in, when it is one of this page's
    readonly property Item _focusedField: {
        var field = Window.activeFocusItem;
        if (!field || field.cursorRectangle === undefined)
            return null;
        for (var p = field.parent; p; p = p.parent) {
            if (p === contentColumn)
                return field;
        }
        return null;
    }
    on_FocusedFieldChanged: Qt.callLater(_showFocusedField)
    onBottomMarginChanged: Qt.callLater(_showFocusedField)

    function _showFocusedField() {
        if (!_focusedField || bottomMargin <= 0)
            return;
        var room = height - bottomMargin;
        var area = Qt.rect(0, 0, _focusedField.width, _focusedField.height);
        // Of a text taller than the room there is, the line with the cursor
        if (area.height > room)
            area = _focusedField.cursorRectangle;
        var top = _focusedField.mapToItem(contentItem, area.x, area.y).y;
        var bottom = top + area.height;
        var gap = Math.max(0, Math.min(Units.gu(1), (room - area.height) / 2));
        if (bottom + gap > contentY + room)
            contentY = bottom + gap - room;
        else if (top - gap < contentY)
            contentY = Math.max(0, top - gap);
    }

    Column {
        id: contentColumn

        width: Math.min(pageContent.width, pageContent.maximumContentWidth)
        x: (pageContent.width - width) / 2
        y: Units.enyoPx(20)
        // Enyo's 8px from one group to the next, which the clear edge of the
        // groups' picture makes look like 12
        spacing: Units.enyoPx(8)

        // ExplanationText lines itself up with the groups here
        readonly property bool isPageColumn: true
    }
}
