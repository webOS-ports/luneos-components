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

T.GroupBox {
    id: control

    implicitWidth: Math.max(background ? background.implicitWidth : 0,
                            label ? label.implicitWidth + leftPadding + rightPadding : 0,
                            contentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(background ? background.implicitHeight : 0, contentHeight + topPadding + bottomPadding)

    contentWidth: contentItem.implicitWidth || (contentChildren.length === 1 ? contentChildren[0].implicitWidth : 0)
    contentHeight: contentItem.implicitHeight || (contentChildren.length === 1 ? contentChildren[0].implicitHeight : 0)

    readonly property bool _titled: control.title.length > 0

    /*
     * Enyo's RowGroup, from Onyx's Group.css and Item.css: a 28px title bar,
     * and rows whose content starts 12px in from the edge line. The rows
     * bring their own height, 10px above and below what is in them, so the
     * group leaves only its edge around them. Loose content (a button, a
     * picture) at either end brings none and is given some.
     */
    readonly property bool _rowFirst: _endsInRow(contentItem, false, 0) === true
    readonly property bool _rowLast: _endsInRow(contentItem, true, 0) === true
    // What a row's rule and highlight reach out by, up to the edge line
    readonly property real groupRowInset: leftPadding - Units.enyoPx(2)

    // Whether the first (or last) thing shown in the group is a row, which
    // LuneOS.Forms' rows and the delegates say of themselves. Looks through
    // what lays them out; undefined when there is nothing to see. Asks no
    // sizes: those can depend on the answer.
    function _endsInRow(item, last, depth) {
        var n = item ? item.children.length : 0;
        for (var i = 0; i < n; ++i) {
            var child = item.children[last ? n - 1 - i : i];
            if (!child.visible)
                continue;
            if (child.isFormRow !== undefined)
                return child.isFormRow;
            // Rules are drawn between rows; a Repeater is not drawn at all
            if (child.isRule || child instanceof Repeater)
                continue;
            // Not into a list: what it shows comes and goes with its height,
            // which depends on the answer (a binding loop in Remote's picker).
            // A list of rows that wants the edge to itself says isFormRow.
            if (child instanceof Flickable)
                return false;
            if (child.children.length === 0 || depth >= 5)
                return false;
            var inside = _endsInRow(child, last, depth + 1);
            if (inside !== undefined)
                return inside;
        }
        return undefined;
    }

    spacing: 0
    padding: Units.enyoPx(12)
    topPadding: Units.enyoPx((_titled ? 26 : 0) + (_rowFirst ? 2 : _titled ? 10 : 8))
    bottomPadding: Units.enyoPx(_rowLast ? 2 : 8)

    font.family: "Prelude"
    font.pixelSize: FontUtils.sizeToPixels("14px")
    font.weight: Font.Normal

    //! [contentItem]
    contentItem: Item { }
    //! [contentItem]

    //! [label]
    label: Text {
        x: control.leftPadding
        width: control.availableWidth
        // No height without a title: the template adds the label's to the group
        height: control._titled ? Units.enyoPx(30) : 0
        visible: control._titled

        text: control.title
        font.family: control.font.family
        font.pixelSize: control.font.pixelSize
        font.weight: Font.Bold
        font.capitalization: Font.AllUppercase

        color: "white"
        style: Text.Raised
        styleColor: "#646454"
        elide: Text.ElideRight
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
    }
    //! [label]

    //! [background]
    background: ArtBorderImage {
        source: control._titled ? "images/group-labeled.png" : "images/group-unlabeled.png"
        border.left: 21; border.right: 21; border.bottom: 21
        border.top: control._titled ? 54 : 21
    }
    //! [background]
}
