/* @@@LICENSE
*
*      Copyright (c) 2009-2013 LG Electronics, Inc.
*
* Licensed under the Apache License, Version 2.0 (the "License");
* you may not use this file except in compliance with the License.
* You may obtain a copy of the License at
*
* http://www.apache.org/licenses/LICENSE-2.0
*
* Unless required by applicable law or agreed to in writing, software
* distributed under the License is distributed on an "AS IS" BASIS,
* WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
* See the License for the specific language governing permissions and
* limitations under the License.
*
* LICENSE@@@ */

import QtQuick 2.0
import LunaNext.Common 0.1

Item {
    property bool isPressed: false
    property string caption: ""
    property string imgSource: ""
    property bool active: true

    BorderImage {
        id: pressedBkg
        source: "images/pin-key-highlight.png"
        visible: isPressed;
        // The image has 40 pixels to the grid unit. Scaled as a whole, as
        // BorderImage draws its border one pixel of it to one of the screen.
        width: parent.width / scale
        height: parent.height / scale
        scale: Units.gu(10) / 400
        transformOrigin: Item.TopLeft
        border { left: 40; top: 40; right: 40; bottom: 40 }
        smooth: true
    }

    Text {
        id: buttonText
        text: caption
        visible: caption != ""  && !buttonImg.visible;
        anchors.centerIn: parent
        color: "#FFF";
        font.bold: true;
        font.pixelSize: FontUtils.sizeToPixels("24pt") // webOS: 30
        font.family: "Prelude"
        font.capitalization: Font.AllUppercase
    }

    Image {
        id: buttonImg
        source: imgSource
        visible: imgSource != "";
        // webOS's image was 50 px, whatever the size of the key
        anchors.centerIn: parent
        width: Units.gu(50/10)
        height: Units.gu(50/10)
        smooth: true
        fillMode: Image.PreserveAspectFit
    }

    MouseArea {
        id: mouseArea
        enabled: true;
        anchors.fill: parent
        onPressAndHold:  setPressed(true);
        onPressed: { mouse.accepted = true; setPressed(true); }
        onReleased: {setPressed(false);}
        onExited: {setPressed(false);}
        onCanceled: {setPressed(false);}
        onClicked: {
            actionPerformed()
        }
    }

    function setPressed (pressed) {
        if(active) {
            isPressed = pressed;
        }
    }

    function actionPerformed () {
        if(active) {
            action(caption)
        }
    }

    signal action(string text)
}

