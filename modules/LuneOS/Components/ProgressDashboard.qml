/*
 * (c) 2026 Herman van Hazendonk <github.com@herrie.org>
 *
 * This program is free software: you can redistribute it and/or modify it
 * under the terms of the GNU General Public License version 3, as published
 * by the Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful, but
 * WITHOUT ANY WARRANTY; without even the implied warranties of
 * MERCHANTABILITY, SATISFACTORY QUALITY, or FITNESS FOR A PARTICULAR
 * PURPOSE.  See the GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License along
 * with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

import QtQuick 2.12

import LunaNext.Common 0.1

/*
 * One entry for the notification list that shows how far a background job -
 * a download, an install - has got, and keeps itself current.
 *
 * A toast or an alert cannot do that: each can only be closed and posted
 * again, and every post pops a banner. The shell draws a _WEBOS_WINDOW_TYPE_
 * FLOATING window into the notification list and keeps it there, so a bar in
 * such a window moves in place. This is the content of that window; the app
 * that hosts it (org.webosports.app.progress) is the window itself, which is
 * why this is a plain Item and not a WebOSWindow.
 *
 * It is driven entirely by a JSON state file that the job rewrites - whole,
 * via a temp file and rename, so a reader never sees half of one:
 *
 *   { "state":    "active" | "done" | "failed", // done/failed -> finished()
 *     "title":    "Streaming DRM (Widevine)",     // the bold line
 *     "detail":   "90 MB of 142 MB",              // optional second line
 *     "percent":  63,                             // 0..100; omit/<0 = sweeping
 *     "received": 94371840, "total": 148897792,   // optional, for an auto detail
 *     "icon":     "/usr/.../icon.png",            // optional; else defaultIcon
 *     "pid":      1234,                           // optional; dead pid -> finished()
 *     "launchId": "Waydroid",                     // optional; makes the row tappable
 *     "launchParams": { "download": "status" },   // optional; params for that launch
 *     "error":    "..." }                         // optional, carried on failed
 *
 * SAM starts QML apps with QML_XHR_ALLOW_FILE_READ, so the file - and /proc,
 * to tell a job that is still going from one whose process was killed before
 * it could write its end - is read with XMLHttpRequest.
 */
Item {
    id: dashboard

    // The JSON state file to watch: a plain path or a file:// URL.
    property string stateFile: ""
    // Shown when the state file names no icon of its own.
    property url defaultIcon: ""
    // Raised once, when the job is done or has failed, or its process is gone:
    // the host app quits on it.
    signal finished()

    // --- parsed state, for anyone who wants to bind to it ---
    property string phase: "active"
    property string jobTitle: ""
    property string jobDetail: ""
    property real received: 0
    property real total: 0
    property int percent: -1
    property url jobIcon: ""
    // Optional, from the state file: when launchId is set the row is tappable,
    // and the host app launches that app id with launchParams (a JSON object)
    // - e.g. Waydroid points it at itself to check or stop the download. This
    // component has no luna-service of its own, so it only emits tapped() and
    // leaves the launch to the host app.
    property string launchId: ""
    property var launchParams: ({})
    signal tapped()

    // Polls in a row that found no state file, or no process behind it.
    property int _misses: 0
    readonly property string _stateUrl: stateFile === "" ? ""
            : (stateFile.indexOf("://") >= 0 ? stateFile : "file://" + stateFile)

    function size(n) {
        if (n >= 1e9)
            return (n / 1e9).toFixed(1) + " GB";
        return Math.max(1, Math.round(n / 1e6)) + " MB";
    }

    function _finish() {
        pollTimer.stop();
        dashboard.finished();
    }

    function _alive(pid, cb) {
        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE)
                cb(xhr.responseText.length > 0);
        };
        xhr.open("GET", "file:///proc/" + pid + "/cmdline");
        xhr.send();
    }

    function poll() {
        if (_stateUrl === "")
            return;
        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return;
            var s = null;
            try {
                s = JSON.parse(xhr.responseText);
            } catch (e) {
                s = null;
            }
            if (!s) {
                // Not written yet when this starts at the same moment as the
                // job; gone for good once a few polls in a row miss it.
                if (++dashboard._misses > 10)
                    dashboard._finish();
                return;
            }
            if (s.state === "done" || s.state === "failed") {
                dashboard._finish();
                return;
            }
            dashboard.phase = s.state || "active";
            dashboard.jobTitle = s.title || "";
            dashboard.jobDetail = s.detail || "";
            dashboard.received = s.received || 0;
            dashboard.total = s.total || 0;
            dashboard.percent = (s.percent === undefined || s.percent === null)
                    ? -1 : s.percent;
            dashboard.jobIcon = s.icon
                    ? (String(s.icon).indexOf("://") >= 0 ? s.icon : "file://" + s.icon)
                    : dashboard.defaultIcon;
            dashboard.launchId = s.launchId || "";
            dashboard.launchParams = s.launchParams || ({});
            if (s.pid) {
                dashboard._alive(s.pid, function(running) {
                    dashboard._misses = running ? 0 : dashboard._misses + 1;
                    if (dashboard._misses > 3)
                        dashboard._finish();
                });
            } else {
                dashboard._misses = 0;
            }
        };
        xhr.open("GET", _stateUrl);
        xhr.send();
    }

    Component.onCompleted: poll()

    Timer {
        id: pollTimer
        interval: 1000
        repeat: true
        running: true
        onTriggered: dashboard.poll()
    }

    // Laid out like the shell's own notification entries: the icon in a box of
    // its own, the text in the box beside it.
    Rectangle {
        id: iconBox
        width: Units.gu(6)
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
        color: "#393939"
        radius: 8

        Image {
            anchors.fill: parent
            anchors.margins: Units.gu(0.5)
            source: dashboard.jobIcon != "" ? dashboard.jobIcon : dashboard.defaultIcon
            fillMode: Image.PreserveAspectFit
            mipmap: true
            visible: source != ""
        }
    }

    Rectangle {
        anchors {
            left: iconBox.right
            leftMargin: Units.gu(0.5)
            right: parent.right
            top: parent.top
            bottom: parent.bottom
        }
        color: "#393939"
        radius: 8

        Text {
            id: title
            anchors { left: parent.left; right: parent.right; top: parent.top }
            anchors { leftMargin: 10; rightMargin: 10; topMargin: 3 }
            font.bold: true
            font.pixelSize: FontUtils.sizeToPixels("medium")
            color: "white"
            elide: Text.ElideRight
            text: dashboard.jobTitle
        }

        Text {
            id: detail
            anchors { left: parent.left; right: parent.right; top: title.bottom }
            anchors { leftMargin: 10; rightMargin: 10 }
            font.pixelSize: FontUtils.sizeToPixels("small")
            color: "white"
            elide: Text.ElideRight
            text: {
                if (dashboard.jobDetail !== "")
                    return dashboard.jobDetail;
                if (dashboard.total > 0)
                    return dashboard.size(dashboard.received) + " of "
                            + dashboard.size(dashboard.total)
                            + (dashboard.percent >= 0 ? " · " + dashboard.percent + "%" : "");
                return dashboard.percent >= 0 ? dashboard.percent + "%" : "Starting";
            }
        }

        Rectangle {
            id: track
            anchors {
                left: parent.left; right: parent.right; bottom: parent.bottom
                leftMargin: 10; rightMargin: 10; bottomMargin: Units.gu(0.8)
            }
            height: Units.gu(0.6)
            radius: height / 2
            color: "#5a5a5a"
            clip: true

            // A known percentage: the bar fills to it and eases there.
            Rectangle {
                visible: dashboard.percent >= 0
                anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
                width: parent.width * Math.min(100, Math.max(0, dashboard.percent)) / 100
                radius: parent.radius
                color: "#7ec03d"
                Behavior on width { NumberAnimation { duration: 400 } }
            }

            // No percentage yet: a stripe sweeps across so it does not look stuck.
            Rectangle {
                visible: dashboard.percent < 0
                width: parent.width * 0.3
                height: parent.height
                radius: parent.radius
                color: "#7ec03d"
                SequentialAnimation on x {
                    running: dashboard.percent < 0
                    loops: Animation.Infinite
                    NumberAnimation { from: -track.width * 0.3; to: track.width; duration: 1200 }
                }
            }
        }
    }

    // A tap opens the job's own app (launchId) when the state file names one -
    // e.g. the launcher, to check or stop the job. The host app does the call.
    MouseArea {
        anchors.fill: parent
        enabled: dashboard.launchId !== ""
        onClicked: dashboard.tapped()
    }
}
