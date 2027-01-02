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
import QtQuick.Window 2.12
import QtQuick.Templates 2.4 as T

import QtQuick.Controls.LuneOS 2.0

import LunaNext.Common 0.1

T.ComboBox {
    id: control

    // Reached with Tab, not taken by a press. A press that took the focus
    // from a text field closed the on-screen keyboard; a popup then moved
    // back to the middle of the window, out from under the finger, and the
    // tap was lost.
    focusPolicy: Qt.TabFocus

    implicitWidth: Math.max(background ? background.implicitWidth : 0,
                            contentItem.implicitWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(background ? background.implicitHeight : 0,
                             Math.max(contentItem.implicitHeight,
                                      indicator ? indicator.implicitHeight : 0) + topPadding + bottomPadding)
    baselineOffset: contentItem.y + contentItem.baselineOffset

    // Enyo's ListSelector: 34px high, the value 6px from an arrow that sits
    // at the very end of the row
    spacing: Units.enyoPx(6)
    padding: 0

    opacity: enabled ? 1 : 0.5

    font.family: "Prelude"
    font.pixelSize: FontUtils.sizeToPixels("16px")
    font.weight: Font.Normal

    //! [delegate]
    delegate: ItemDelegate {
        width: control.width
        // A JS array of objects reaches here as a QVariantList, which
        // Array.isArray() does not recognise, and its entries' fields are not
        // model roles: read them from modelData. A ListModel or C++ model
        // has the role itself.
        text: control.textRole
              ? ((modelData !== null && typeof modelData === "object" && control.textRole in modelData)
                 ? modelData[control.textRole] : model[control.textRole])
              : modelData
        font.pixelSize: FontUtils.sizeToPixels("16px")
        checked: control.currentIndex == index

        property int myIndex: index

        ListDelegateSeparator {
            anchors.fill: parent
            index: parent.myIndex
            count: control.count
        }
    }
    //! [delegate]

    //! [indicator]
    indicator: Image {
        x: control.mirrored ? control.leftPadding : control.width - width - control.rightPadding
        y: control.topPadding + (control.availableHeight - height) / 2
        source: "images/menu-arrow.png"
        width: Units.enyoPx(14)
        height: Units.enyoPx(10)
    }
    //! [indicator]

    //! [contentItem]
    contentItem: Text {
        leftPadding: control.mirrored && control.indicator ? control.indicator.width + control.spacing : 0
        rightPadding: !control.mirrored && control.indicator ? control.indicator.width + control.spacing : 0

        text: control.displayText
        font: control.font
        color: "#333333"
        // The closed control shows the current value against its label, to
        // its left, so it reads right-aligned like the Mojo ListSelector it
        // replaces. The choices inside the open popup are a plain list and
        // stay left-aligned - that's the delegate below, not this Text.
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
    //! [contentItem]

    //! [background]
    background: Item {
        implicitHeight: Units.enyoPx(34)
    }
    //! [background]

    //! [popup]
    popup: T.Popup {
        // How tall the list is allowed to get. LuneOS apps are WebOSWindows,
        // not ApplicationWindows, so T.ApplicationWindow.overlay is undefined
        // in all of them, and control.Window.window is not reliably resolved
        // by the time this binding first evaluates either - both used to
        // silently fall through to control.parent.height, one settings row,
        // which cut the list down to a sliver with nothing to scroll to.
        // Screen.height needs no item/window attachment to be ready, so it
        // is the one basis here that is always available.
        readonly property real maximumHeight: Screen.height * 0.5

        y: control.height - (control.visualFocus ? 0 : 1)
        width: control.width
        implicitHeight: Math.min(listview.contentHeight, maximumHeight)
        topMargin: Units.enyoPx(6)
        bottomMargin: Units.enyoPx(6)

        contentItem: ListView {
                id: listview
                model: control.popup.visible ? control.delegateModel : null
                currentIndex: control.highlightedIndex
                boundsBehavior: Flickable.StopAtBounds
                anchors.fill: parent
                clip: true

                T.ScrollIndicator.vertical: ScrollIndicator { }
        }

        // Item: a popup resizes its background to its own size
        background: Item {
            ArtBorderImage {
                source: "images/popupselect-background.png"
                x: -Units.enyoPx(6); y: -Units.enyoPx(8)
                width: parent.width - 2 * x
                height: parent.height - 2 * y
                border.left: 15; border.top: 19
                border.right: 15; border.bottom: 19
            }
        }
    }
    //! [popup]
}
