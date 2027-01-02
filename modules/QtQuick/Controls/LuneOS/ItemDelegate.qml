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
import QtQuick.Templates 2.12 as T

import QtQuick.Controls.LuneOS 2.0
import LunaNext.Common 0.1

T.ItemDelegate {
    id: control

    // Not the side paddings: those depend on the group, whose width asks for this
    implicitWidth: contentItem.implicitWidth + 2 * padding
    implicitHeight:contentItem.implicitHeight + topPadding + bottomPadding
    baselineOffset: contentItem.y + contentItem.baselineOffset

    // Onyx's Item.css. In a group the group has already padded the sides, and
    // the highlight reaches back out to its edges.
    readonly property bool isFormRow: true
    readonly property real _groupInset: GroupRows.inset(control)
    padding: Units.enyoPx(10)
    leftPadding: _groupInset > 0 ? 0 : padding
    rightPadding: leftPadding
    leftInset: -_groupInset
    rightInset: -_groupInset
    spacing: Units.enyoPx(10)

    font.family: "Prelude"
    font.pixelSize: FontUtils.sizeToPixels("18px")
    font.weight: Font.Normal

    //! [contentItem]
    contentItem: Text {
        leftPadding: control.mirrored ? (control.indicator ? control.indicator.width : 0) + control.spacing : 0
        rightPadding: !control.mirrored ? (control.indicator ? control.indicator.width : 0) + control.spacing : 0

        text: control.text
        font: control.font
        color: control.enabled ? "#333333" : "#828282"
        elide: Text.ElideRight
        visible: control.text.length>0
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
    }
    //! [contentItem]

    //! [background]
    indicator: Image {
        source: "images/checkmark.png"
        height: Units.enyoPx(25)
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        fillMode: Image.PreserveAspectFit
        visible: control.checked
    }
    //! [background]

    //! [background]
    // No size of its own: the control then resizes its background to cover
    // the whole delegate. Bound to implicitHeight, it covered only the text's
    // height, so a row given a taller height highlighted just its top part.
    // .enyo-held's gradient
    background: Rectangle {
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.rgba(218 / 255, 235 / 255, 251 / 255, 0.4) }
                GradientStop { position: 1; color: Qt.rgba(197 / 255, 224 / 255, 249 / 255, 0.4) }
            }
            visible: control.down || control.highlighted || control.visualFocus
    }
    //! [background]
}
