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

T.Switch {
    id: control

    // Reached with Tab, not taken by a press. A press that took the focus
    // from a text field closed the on-screen keyboard; a popup then moved
    // back to the middle of the window, out from under the finger, and the
    // tap was lost.
    focusPolicy: Qt.TabFocus

    implicitWidth: Math.max(background ? background.implicitWidth : 0,
                            contentItem.implicitWidth + 2 * padding)
    implicitHeight: Math.max(background ? background.implicitHeight : 0,
                             Math.max(contentItem.implicitHeight,
                                      indicator ? indicator.implicitHeight : 0) + topPadding + bottomPadding)
    baselineOffset: contentItem.y + contentItem.baselineOffset

    // As wide as the group it is in, it is a row of it: no padding of its own
    // at the sides, and an Item's 10px above and below
    readonly property real _groupInset: GroupRows.inset(control)
    property bool isFormRow: _groupInset > 0

    padding: Units.enyoPx(6)
    topPadding: isFormRow ? Units.enyoPx(10) : padding
    bottomPadding: topPadding
    leftPadding: isFormRow ? 0 : padding
    rightPadding: leftPadding
    spacing: Units.enyoPx(6)

    readonly property string _textColor: LuneOSSwitch.textColor
    readonly property string _onLabel: LuneOSSwitch.labelOn
    readonly property string _offLabel: LuneOSSwitch.labelOff

    font.family: "Prelude"
    font.pixelSize: FontUtils.sizeToPixels("18px")
    font.weight: Font.Normal

    //! [indicator]
    indicator: SwitchIndicatorLuneOS {
        x: text ? (control.mirrored ? control.width - width - control.rightPadding : control.leftPadding) :
                  control.leftPadding + (control.availableWidth - width) / 2
        y: control.topPadding + (control.availableHeight - height) / 2
        control: control

        onLabel: control._onLabel
        offLabel: control._offLabel
    }
    //! [indicator]

    //! [contentItem]
    contentItem: Text {
        leftPadding: control.indicator && !control.mirrored ? control.indicator.width + control.spacing : 0
        rightPadding: control.indicator && control.mirrored ? control.indicator.width + control.spacing : 0

        text: control.text
        font: control.font
        opacity: control.enabled ? 1 : 0.5
        color: control._textColor
        elide: Text.ElideRight
        visible: control.text
        horizontalAlignment: control.mirrored ? Text.AlignLeft : Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
    //! [contentItem]
}
