/****************************************************************************
**
** Copyright (C) 2016 The Qt Company Ltd.
** Contact: http://www.qt.io/licensing/
**
** This file is part of the Qt Quick Controls 2 module of the Qt Toolkit.
**
** $QT_BEGIN_LICENSE:LGPL3$
** Commercial License Usage
** Licensees holding valid commercial Qt licenses may use this file in
** accordance with the commercial license agreement provided with the
** Software or, alternatively, in accordance with the terms contained in
** a written agreement between you and The Qt Company. For licensing terms
** and conditions see http://www.qt.io/terms-conditions. For further
** information use the contact form at http://www.qt.io/contact-us.
**
** GNU Lesser General Public License Usage
** Alternatively, this file may be used under the terms of the GNU Lesser
** General Public License version 3 as published by the Free Software
** Foundation and appearing in the file LICENSE.LGPLv3 included in the
** packaging of this file. Please review the following information to
** ensure the GNU Lesser General Public License version 3 requirements
** will be met: https://www.gnu.org/licenses/lgpl.html.
**
** GNU General Public License Usage
** Alternatively, this file may be used under the terms of the GNU
** General Public License version 2.0 or later as published by the Free
** Software Foundation and appearing in the file LICENSE.GPL included in
** the packaging of this file. Please review the following information to
** ensure the GNU General Public License version 2.0 requirements will be
** met: http://www.gnu.org/licenses/gpl-2.0.html.
**
** $QT_END_LICENSE$
**
****************************************************************************/

import QtQuick 2.12

import QtQuick.Controls.LuneOS 2.0
import LunaNext.Common 0.1

/*
 * Enyo's ToggleButton, from Onyx's ToggleButton.css: 30px high, the caption in
 * at least 36px between an 8px end and the 30px that hold the knob, 14px bold
 * white capitals. The disabled one has art of its own rather than fading.
 */
Item {
    id: indicator

    property Item control
    property string onLabel: ""
    property string offLabel: ""

    readonly property bool _on: !!control && control.checked

    // As wide as the wider caption, so it does not change size when toggled
    implicitWidth: Units.enyoPx(8 + 30) + Math.max(Units.enyoPx(36), Math.ceil(Math.max(onWidth.advanceWidth, offWidth.advanceWidth)) + Units.enyoPx(6))
    implicitHeight: Units.enyoPx(30)

    TextMetrics { id: onWidth; font: caption.font; text: indicator.onLabel.toUpperCase() }
    TextMetrics { id: offWidth; font: caption.font; text: indicator.offLabel.toUpperCase() }

    ArtBorderImage {
        anchors.fill: parent
        source: "images/toggle-" + (indicator._on ? "on" : "off") + (indicator.enabled ? "" : "-disabled") + ".png"
        border.left: indicator._on ? 12 : 45
        border.right: indicator._on ? 45 : 12
    }

    Text {
        id: caption
        // Centred between the end and the knob, Onyx's padding leaning it
        // 1px away from the knob
        x: indicator._on ? Units.enyoPx(8 - 1) : Units.enyoPx(30 + 1)
        width: parent.width - Units.enyoPx(38)
        height: parent.height

        text: indicator._on ? indicator.onLabel : indicator.offLabel
        color: "white"
        opacity: indicator.enabled ? 1 : 0.5
        font.family: "Prelude"
        font.pixelSize: FontUtils.sizeToPixels("14px")
        font.bold: true
        font.capitalization: Font.AllUppercase
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
