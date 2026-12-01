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

/*
 * ProgressDashboard: the state file is shown; a job whose process is there
 * keeps the row up, one whose process is gone (ProcessInfo) or that says it is
 * done raises finished().
 *
 *   QML_XHR_ALLOW_FILE_READ=1 \
 *   qmltestrunner -import modules -import test/imports -input test/tst_progress_dashboard.qml
 *
 * data/progress/*.json name pid 1, which is always there, or 2147483647, above
 * any pid_max, which never is.
 */

import QtQuick
import QtTest
import LunaNext.Common 0.1
import LuneOS.Components 1.0

Item {
    id: page
    width: 480
    height: 120

    Component {
        id: dashboardComponent
        ProgressDashboard {
            width: 400
            height: 60
        }
    }

    SignalSpy {
        id: finishedSpy
        signalName: "finished"
    }

    TestCase {
        name: "ProgressDashboard"
        when: windowShown

        function make(file) {
            var d = createTemporaryObject(dashboardComponent, page,
                    { stateFile: Qt.resolvedUrl("data/progress/" + file) });
            finishedSpy.clear();
            finishedSpy.target = d;
            return d;
        }

        // poll() by hand rather than once a second, so a test takes no time.
        function pollTimes(d, n) {
            for (var i = 0; i < n; i++) {
                d.poll();
                wait(20);
            }
        }

        function test_process_info_singleton() {
            verify(ProcessInfo.isRunning(1));
            verify(!ProcessInfo.isRunning(2147483647));
            verify(!ProcessInfo.isRunning(0));
            verify(!ProcessInfo.isRunning(-1));
        }

        function test_a_running_job_stays() {
            var d = make("running.json");
            tryCompare(d, "jobTitle", "Running job");
            compare(d.percent, 40);
            pollTimes(d, 8);
            compare(finishedSpy.count, 0);
        }

        function test_a_job_whose_process_is_gone_finishes() {
            var d = make("gone.json");
            tryCompare(d, "jobTitle", "Killed job");
            pollTimes(d, 8);
            compare(finishedSpy.count, 1);
        }

        function test_a_done_job_finishes() {
            var d = make("done.json");
            tryCompare(finishedSpy, "count", 1);
        }
    }
}
