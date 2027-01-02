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
import QtQuick.Templates 2.4 as T

import QtQuick.Controls.LuneOS 2.0
import LunaNext.Common 0.1

T.ToolButton {
    id: control

    // Reached with Tab, not taken by a press. A press that took the focus
    // from a text field closed the on-screen keyboard; a popup then moved
    // back to the middle of the window, out from under the finger, and the
    // tap was lost.
    focusPolicy: Qt.TabFocus

    implicitWidth: contentItem.implicitWidth + leftPadding + rightPadding
    implicitHeight: contentItem.implicitHeight + topPadding + bottomPadding
    baselineOffset: contentItem.y + contentItem.baselineOffset

    // Onyx's ToolButton.css
    padding: Units.enyoPx(8)
    leftPadding: Units.enyoPx(12)
    rightPadding: Units.enyoPx(12)
    opacity: enabled ? 1 : 0.4

    font.family: "Prelude"
    font.pixelSize: FontUtils.sizeToPixels("16px")

    //! [contentItem]
    // Not a Loader: sized to nothing before it had loaded, it left the
    // button without its caption
    contentItem: Item {
        readonly property bool _iconOnly: control.display === T.AbstractButton.IconOnly
        implicitWidth: _iconOnly ? icon.width : caption.implicitWidth
        implicitHeight: _iconOnly ? icon.height : Units.enyoPx(20)

        Text {
            id: caption
            visible: !parent._iconOnly
            anchors.fill: parent
            text: control.text
            font: control.font
            color: "#f2f2f2"
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        Image {
            id: icon
            visible: parent._iconOnly
            anchors.centerIn: parent
            fillMode: Image.Pad
            width: control.icon.width
            height: control.icon.height
            source: visible ? control.icon.source : ""
        }
    }
    //! [contentItem]

    //! [background]
    background: ArtBorderImage {
        width: control.width
        height: control.height
        source: (control.pressed || control.checked) ? "images/button-down.png" : "images/button-toolbar.png"
        border.left: 6; border.top: 6
        border.right: 6; border.bottom: 6
    }
    //! [background]
}
