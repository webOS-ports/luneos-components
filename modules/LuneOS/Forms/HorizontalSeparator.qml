/*
 * (c) 2017 Christophe Chapuis <chris.chapuis@gmail.com>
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
import QtQuick.Controls.LuneOS 2.0
import LuneOS.Forms 1.0

/*
 * The rule between two rows, a dark line over a light one: the border-bottom
 * of one of Enyo's Items and the border-top of the next. In a group it runs
 * from edge to edge, as theirs did.
 */
Item {
    id: rule

    readonly property bool isRule: true   // for the style's GroupBox

    readonly property real _reach: WebOSPx.groupInset(rule)

    height: 2 * WebOSPx.line(1)
    Rectangle {
        x: -rule._reach
        height: WebOSPx.line(1)
        width: rule.width + 2 * rule._reach
        color: Colors.ruleDark
    }
    Rectangle {
        x: -rule._reach
        y: WebOSPx.line(1)
        height: WebOSPx.line(1)
        width: rule.width + 2 * rule._reach
        color: Colors.ruleLight
    }
}
