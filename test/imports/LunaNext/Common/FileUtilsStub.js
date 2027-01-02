/*
 * Copyright (C) 2016 Herman van Hazendonk <github.com@herrie.org>
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>
 */

.pragma library

function exists(file) {
    console.log("FileUtils stub: exists always return true");
    return true;
}

// As the real read(): the text of a file, "" if there is none. It goes through
// XMLHttpRequest, which only reads files with QML_XHR_ALLOW_FILE_READ=1 in the
// environment (test/run-tests.sh sets it); without it everything reads as "".
function read(file) {
    var url = file.indexOf("file://") === 0 ? file : "file://" + file;
    var request = new XMLHttpRequest();
    try {
        request.open("GET", url, false);
        request.send();
        return request.responseText || "";
    } catch (e) {
        return "";
    }
}
