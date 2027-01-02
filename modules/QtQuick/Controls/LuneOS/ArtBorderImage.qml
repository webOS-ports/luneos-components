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

import QtQuick 2.12

import QtQuick.Controls.LuneOS 2.0
import LunaNext.Common 0.1

/*
 * A BorderImage of the images-1.5 art, at the size webOS draws it.
 *
 * BorderImage draws its corners one image pixel to one screen pixel, so on a
 * dense screen the frame came out at a fraction of its size. Here it is laid
 * out in image pixels and scaled as a whole. The borders are in the image's
 * pixels: Onyx's images-1.5 slices. It has no size of its own: the picture's
 * says nothing about how big the widget is.
 */
Item {
    id: art

    property alias source: image.source
    property alias border: image.border
    property alias horizontalTileMode: image.horizontalTileMode

    BorderImage {
        id: image
        width: art.width / scale
        height: art.height / scale
        scale: Units.gu(1000) / 15000
        transformOrigin: Item.TopLeft
        smooth: true
    }
}
