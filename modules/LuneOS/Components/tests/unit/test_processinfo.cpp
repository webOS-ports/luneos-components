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

#include <gtest/gtest.h>

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QTemporaryDir>

#include <limits>
#include <sys/types.h>

#include "processinfo.h"

/* This process, on the real /proc. */
TEST(ProcessInfo, OwnProcessIsRunning)
{
    EXPECT_TRUE(ProcInfo::isRunning(QCoreApplication::applicationPid()));
    ProcessInfo info;
    EXPECT_TRUE(info.isRunning(QCoreApplication::applicationPid()));
}

/* A folder per pid; anything else under it is not a process. */
TEST(ProcessInfo, FolderPresence)
{
    QTemporaryDir proc;
    ASSERT_TRUE(proc.isValid());
    ASSERT_TRUE(QDir(proc.path()).mkdir(QStringLiteral("1234")));
    QFile file(proc.path() + QStringLiteral("/4321"));
    ASSERT_TRUE(file.open(QIODevice::WriteOnly));
    file.close();

    EXPECT_TRUE(ProcInfo::isRunning(1234, proc.path()));
    EXPECT_FALSE(ProcInfo::isRunning(4321, proc.path()));
    EXPECT_FALSE(ProcInfo::isRunning(5678, proc.path()));
}

/* No pid, a negative one, or one too big for pid_t: never a path to look at. */
TEST(ProcessInfo, PidsOutOfRange)
{
    QTemporaryDir proc;
    ASSERT_TRUE(proc.isValid());
    const qint64 tooBig = static_cast<qint64>(std::numeric_limits<pid_t>::max()) + 1;
    ASSERT_TRUE(QDir(proc.path()).mkdir(QStringLiteral("0")));
    ASSERT_TRUE(QDir(proc.path()).mkdir(QStringLiteral("-1")));
    ASSERT_TRUE(QDir(proc.path()).mkdir(QString::number(tooBig)));

    EXPECT_FALSE(ProcInfo::isRunning(0, proc.path()));
    EXPECT_FALSE(ProcInfo::isRunning(-1, proc.path()));
    EXPECT_FALSE(ProcInfo::isRunning(tooBig, proc.path()));
}
