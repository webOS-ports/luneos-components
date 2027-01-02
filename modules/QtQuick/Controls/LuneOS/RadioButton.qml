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
import QtQml.Models 2.2

import QtQuick.Controls.LuneOS 2.0
import LunaNext.Common 0.1

T.RadioButton {
    id: control

    // Reached with Tab, not taken by a press. A press that took the focus
    // from a text field closed the on-screen keyboard; a popup then moved
    // back to the middle of the window, out from under the finger, and the
    // tap was lost.
    focusPolicy: Qt.TabFocus

    implicitWidth: contentItem.implicitWidth + leftPadding + rightPadding
    implicitHeight: Math.max(contentItem.implicitHeight, indicator && indicator.visible ? indicator.height : 0,
                             _useCollapsedLayout ? Units.enyoPx(37) - topPadding - bottomPadding : 0) + topPadding + bottomPadding
    baselineOffset: contentItem.y + contentItem.baselineOffset

    padding: Units.enyoPx(6)
    spacing: Units.enyoPx(8)
    opacity: enabled ? 1 : 0.4

    readonly property bool _useCollapsedLayout: LuneOSRadioButton.useCollapsedLayout
    readonly property bool _isFirst: _useCollapsedLayout && Positioner.isFirstItem
    readonly property bool _isLast: _useCollapsedLayout && Positioner.isLastItem
    readonly property bool _isSingle: _isFirst && _isLast

    font.family: "Prelude"
    font.pixelSize: FontUtils.sizeToPixels("16px")
    font.weight: Font.Normal

    //! [indicator]
    indicator: RadioIndicatorLuneOS {
        x: text ? (control.mirrored ? control.width - width - control.rightPadding : control.leftPadding) : control.leftPadding + (control.availableWidth - width) / 2
        y: control.topPadding + (control.availableHeight - height) / 2
        control: control
        visible: !_useCollapsedLayout
    }
    //! [indicator]

    //! [contentItem]
    contentItem: Text {
        leftPadding: control.indicator && control.indicator.visible && !control.mirrored ? control.indicator.width + control.spacing : 0
        rightPadding: control.indicator && control.indicator.visible && control.mirrored ? control.indicator.width + control.spacing : 0

        text: control.text
        font: control.font
        // In the collapsed layout the selected segment is drawn on the blue of
        // radiobutton-*-pressed.png, where the dark label all but disappears;
        // white and bold is what the rest of the theme puts on that blue. The
        // expanded layout keeps its dark label on the page background.
        color: (_useCollapsedLayout && (control.checked || control.down))
                    ? "#ffffff"
                    : "#333333"
        elide: Text.ElideRight
        visible: control.text
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
    //! [contentItem]

    //! [background]
    background: ArtBorderImage {
        implicitHeight: Units.enyoPx(37)
        property string _positionButton: _isSingle ? "single" :
                                            _isFirst ? "first" :
                                               _isLast ? "last" : "middle"
        property string _pressed: (control.pressed || control.checked) ? "-pressed" : ""
        source: _useCollapsedLayout ? "images/radiobutton-"+_positionButton+_pressed+".png" : ""
        width: control.width; height: control.height
        border.left: 9; border.top: 9
        border.right: 9; border.bottom: 9
        visible: _useCollapsedLayout
    }
    //! [background]
}
