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

T.TextField {
    id: control

    implicitWidth: Math.max(background ? background.implicitWidth : 0,
                            placeholder.implicitWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(background ? background.implicitHeight : 0,
                             placeholder.implicitHeight + topPadding + bottomPadding)

    property bool showBg:true

    // Onyx's Input.css: a 14px frame its text reaches 4px into at the sides
    // and 2px above and below
    padding: Units.enyoPx(10)
    topPadding: Units.enyoPx(12)
    bottomPadding: Units.enyoPx(12)

    opacity: enabled ? 1 : 0.3
    color: "#333333"
    //! Legacy's own selection: yellow with black letters on it. #FFEA58 is the
    //! value every application of the era showed, straight out of Mojo's
    //! global-base.css: "::selection { background: #ffea58; color: #000 }". The
    //! engine highlights web pages in the same pair, so a field looks alike
    //! whichever kind of application it belongs to. Qt's default is a blue that
    //! belongs to no part of this.
    selectionColor: "#FFEA58"
    selectedTextColor: "#000000"
    verticalAlignment: TextInput.AlignVCenter

    font.family: "Prelude"
    font.pixelSize: FontUtils.sizeToPixels("18px")
    font.weight: Font.Normal

    Text {
        id: placeholder
        x: control.leftPadding
        y: control.topPadding
        width: control.width - (control.leftPadding + control.rightPadding)
        height: control.height - (control.topPadding + control.bottomPadding)

        text: control.placeholderText
        font: control.font
        color: "#888888"
        horizontalAlignment: control.horizontalAlignment
        verticalAlignment: control.verticalAlignment
        visible: !control.length && !control.preeditText && (!control.activeFocus || control.horizontalAlignment !== Qt.AlignHCenter)
        elide: Text.ElideRight
    }

    //! Legacy's selection handles, to drag either end of a selection.
    TextSelectionHandles {
        control: control
    }

    //! [background]
    // Onyx's boxed input: input-default.png, and its glowing twin with focus
    background: ArtBorderImage {
        source: control.activeFocus ? "images/input-default-focus.png" : "images/input-default.png"
        border.left: 9; border.top: 9
        border.right: 9; border.bottom: 9
        visible: control.showBg
    }
    //! [background]
}
