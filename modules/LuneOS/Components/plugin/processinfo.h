/*
 * Copyright (C) 2026 Herman van Hazendonk <github.com@herrie.org>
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

#ifndef PROCESSINFO_H
#define PROCESSINFO_H

#include <QObject>
#include <QString>

/*
 * Whether a process is still there: /proc/<pid> exists. Free of anything but
 * QtCore so it can be tested on its own; procRoot is there for the tests.
 * A pid that is not positive, or does not fit a pid_t, is never running.
 */
namespace ProcInfo {

bool isRunning(qint64 pid, const QString &procRoot = QStringLiteral("/proc"));

} // namespace ProcInfo

/*
 * ProcInfo for QML, as the singleton LuneOS.Components.ProcessInfo:
 *
 *     if (!ProcessInfo.isRunning(state.pid)) ...
 */
class ProcessInfo : public QObject
{
    Q_OBJECT

public:
    explicit ProcessInfo(QObject *parent = nullptr);

    Q_INVOKABLE bool isRunning(qint64 pid) const;
};

#endif // PROCESSINFO_H
