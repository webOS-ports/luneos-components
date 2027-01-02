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

/*
 * What a row has to know about the GroupBox it sits in. The sizes themselves
 * come from Units.enyoPx() and FontUtils.
 */
QtObject {
    /*
     * How far "item" sits inside the edge line of the GroupBox it is a row
     * of, or 0 when it is not one. In Enyo a group's rows run from edge to
     * edge and pad their own content; here the group pads them, so what is
     * drawn across the whole row (the rule under it, its highlight) reaches
     * out by this much.
     */
    function inset(item) {
        for (var p = item ? item.parent : null; p; p = p.parent) {
            if (p.groupRowInset !== undefined)
                return Math.abs(item.width - p.availableWidth) < 1 ? p.groupRowInset : 0;
        }
        return 0;
    }
}
