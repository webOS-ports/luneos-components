/*
 * Copyright (C) 2026 webOS Ports
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>
 */

pragma Singleton

import QtQuick 2.12
import LunaNext.Common 0.1

/*
 * webOS's own measures. Enyo's stylesheets are written in the TouchPad's
 * pixels, where a grid unit is 10 of them; px() turns one of those into this
 * screen's, so a number here can be read straight off Onyx's CSS. It is the
 * scale the web apps get too, which keeps QML and Enyo apps the same size.
 */
QtObject {
    // One CSS pixel. Not Units.gu(0.1), which is rounded to whole pixels.
    readonly property real unit: Units.gu(1000) / 10000
    // What the images are drawn at: they are Onyx's images-1.5 set, made for
    // the Pre3, with 1.5 image pixels to a CSS one.
    readonly property real artScale: unit / 1.5

    function px(v) { return Math.round(v * unit); }
    // A line: never thinner than one pixel
    function line(v) { return Math.max(1, Math.round(v * unit)); }

    /*
     * How far "item" sits inside the edge line of the GroupBox it is a row
     * of, or 0 when it is not one. In Enyo a group's rows run from edge to
     * edge and pad their own content; here the group pads them, so what is
     * drawn across the whole row (the rule under it, its highlight) reaches
     * out by this much.
     */
    function groupInset(item) {
        for (var p = item ? item.parent : null; p; p = p.parent) {
            if (p.groupRowInset !== undefined)
                return Math.abs(item.width - p.availableWidth) < 1 ? p.groupRowInset : 0;
        }
        return 0;
    }
}
