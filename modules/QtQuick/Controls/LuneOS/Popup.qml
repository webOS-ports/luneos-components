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
import LuneOS.Components 1.0 as LC
import LunaNext.Common 0.1

T.Popup {
    id: control

    // Every plain Popup in LuneOS is a centred dialog, and Qt's default
    // parent - the item it is declared in - sizes and centres it against
    // whatever page declared it. A page usually starts below an app header,
    // so on a short screen (720x720) the dialog lost that header's height
    // and showed barely two rows. The window overlay is what each of them
    // meant; one that really wants a page can still set parent itself.
    parent: T.Overlay.overlay

    // Centred, since that is where every one of them was put by hand. A popup
    // anchored to something - a menu under a button - sets its own x and y.
    //
    // While the on-screen keyboard is up it is centred in the part of the
    // window above the keys instead, so a field and the buttons under it
    // stay in sight while typing; centred on the whole window, anything
    // taller than a line or two had its buttons behind the keyboard on a
    // phone. One taller than that part keeps its top on screen.
    // keyboardTop is where the keys start (the window's height with none
    // up), for a popup that caps its own height.
    x: parent ? (parent.width - width) / 2 : 0
    y: !parent ? 0
               : _keyboard.height > 0 ? Math.max(0, (keyboardTop - height) / 2)
                                      : (parent.height - height) / 2
    readonly property real keyboardTop: _keyboard.top
    property LC.KeyboardInset _keyboard: LC.KeyboardInset { item: control.parent }
    // No size cap here: squeezing a popup whose content does not scroll only
    // pushes its buttons out of the box (First Use's feed warning on a
    // 720x720 screen). A popup that can be taller than the screen caps
    // itself and scrolls its content.

    implicitWidth: Math.max(background ? background.implicitWidth : 0,
                            contentWidth > 0 ? contentWidth + leftPadding + rightPadding : 0)
    implicitHeight: Math.max(background ? background.implicitHeight : 0,
                             contentWidth > 0 ? contentHeight + topPadding + bottomPadding : 0)

    // contentChildren is whatever a user of Popup{} declared as plain
    // children - often exactly one (a ColumnLayout, say), but not always: a
    // Loader sitting alongside one to host a second, nested popup is a
    // common shape (see org.webosports.app.settings' VpnImportProfilePopup/
    // CertificatePage), and singling out "exactly one child" here silently
    // dropped back to 0 the moment a second one showed up - the popup lost
    // its size, and with it this background, without any error to explain
    // why. Taking the largest implicit size across every content child
    // handles 0, 1 or many the same way; an empty Loader reports 0 either
    // way and simply does not contribute.
    contentWidth: contentItem.implicitWidth || _maxImplicit(contentChildren, "Width")
    contentHeight: contentItem.implicitHeight || _maxImplicit(contentChildren, "Height")

    function _maxImplicit(children, axis) {
        var max = 0;
        for (var i = 0; i < children.length; i++)
            max = Math.max(max, children[i]["implicit" + axis] || 0);
        return max;
    }

    // Enyo's ModalDialog: content 20px inside the picture, of which the outer
    // 10px are shadow
    padding: Units.enyoPx(20)

    contentItem: Item { }

    font.family: "Prelude"
    font.pixelSize: FontUtils.sizeToPixels("18px")
    font.weight: Font.Normal

    background: ArtBorderImage {
        source: "images/dialog.png"
        border.left: 36; border.top: 63
        border.right: 36; border.bottom: 36
    }

}
