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

#include "processinfo.h"

#include <QFileInfo>

#include <limits>
#include <sys/types.h>

bool ProcInfo::isRunning(qint64 pid, const QString &procRoot)
{
    if (pid <= 0 || pid > static_cast<qint64>(std::numeric_limits<pid_t>::max()))
        return false;
    return QFileInfo(procRoot + QLatin1Char('/') + QString::number(pid)).isDir();
}

ProcessInfo::ProcessInfo(QObject *parent)
    : QObject(parent)
{
}

bool ProcessInfo::isRunning(qint64 pid) const
{
    return ProcInfo::isRunning(pid);
}
