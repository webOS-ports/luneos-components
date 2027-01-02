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

// Drawn as Slider.qml is, with two handles
T.RangeSlider {
    id: control

    // Reached with Tab, not taken by a press. A press that took the focus
    // from a text field closed the on-screen keyboard; a popup then moved
    // back to the middle of the window, out from under the finger, and the
    // tap was lost.
    focusPolicy: Qt.TabFocus

    readonly property bool _horizontal: control.orientation === Qt.Horizontal
    readonly property real _overhang: Units.enyoPx(20)

    implicitWidth: _horizontal ? Units.enyoPx(200) : Units.enyoPx(40)
    implicitHeight: _horizontal ? Units.enyoPx(52) : Units.enyoPx(200)

    leftPadding: _horizontal ? -_overhang : 0
    rightPadding: leftPadding
    topPadding: _horizontal ? 0 : -_overhang
    bottomPadding: topPadding

    opacity: enabled ? 1 : 0.4

    //! [firstHandle]
    first.handle: Image {
        x: control.leftPadding + (control._horizontal ? control.first.visualPosition * (control.availableWidth - width) : (control.availableWidth - width) / 2)
        y: control.topPadding + (control._horizontal ? (control.availableHeight - height) / 2 : control.first.visualPosition * (control.availableHeight - height))
        width: Units.enyoPx(40)
        height: Units.enyoPx(40)
        source: control.first.pressed ? "images/slider-handle-pressed.png" : "images/slider-handle.png"
        smooth: true
    }
    //! [firstHandle]

    //! [secondHandle]
    second.handle: Image {
        x: control.leftPadding + (control._horizontal ? control.second.visualPosition * (control.availableWidth - width) : (control.availableWidth - width) / 2)
        y: control.topPadding + (control._horizontal ? (control.availableHeight - height) / 2 : control.second.visualPosition * (control.availableHeight - height))
        width: Units.enyoPx(40)
        height: Units.enyoPx(40)
        source: control.second.pressed ? "images/slider-handle-pressed.png" : "images/slider-handle.png"
        smooth: true
    }
    //! [secondHandle]

    //! [background]
    background: ArtBorderImage {
        source: control._horizontal ? "images/slider-track.png" : "images/slider-track-vertical.png"
        border.left: control._horizontal ? 6 : 0; border.right: border.left
        border.top: control._horizontal ? 0 : 6; border.bottom: border.top

        x: control._horizontal ? 0 : (control.width - width) / 2
        y: control._horizontal ? (control.height - height) / 2 : 0
        width: control._horizontal ? control.width : Units.enyoPx(10)
        height: control._horizontal ? Units.enyoPx(10) : control.height
    }
    //! [background]
}
