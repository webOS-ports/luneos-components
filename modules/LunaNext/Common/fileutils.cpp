/*
 * Copyright (C) 2013 Simon Busch <morphis@gravedo.de>
 * Copyright (C) 2016 Nikolay Nizov <nizovn@gmail.com>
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

#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>

#include <QFile>
#include <QFileInfo>
#include "fileutils.h"

namespace
{

QString localPath(const QString &resource)
{
    QString file(resource);
    const QString urlPrefix("file://");
    if (file.startsWith(urlPrefix))
        file=file.mid(urlPrefix.size());
    return file;
}

} // namespace

namespace luna
{

bool FileUtils::exists(const QString &resource)
{
    return QFileInfo::exists(localPath(resource));
}

QString FileUtils::read(const QString &resource)
{
    // Opened first and asked what it is afterwards, so that it cannot become
    // something else in between. O_NONBLOCK: opening a pipe nobody writes to
    // would wait for ever otherwise; it changes nothing for a regular file.
    const int fd = ::open(QFile::encodeName(localPath(resource)).constData(),
                          O_RDONLY | O_NONBLOCK | O_CLOEXEC | O_NOCTTY);
    if (fd < 0)
        return QString();

    // Only a regular file: not a directory, a device or a pipe.
    struct stat info;
    QFile file;
    if (fstat(fd, &info) != 0 || !S_ISREG(info.st_mode)
            || !file.open(fd, QIODevice::ReadOnly, QFileDevice::AutoCloseHandle)) {
        ::close(fd);
        return QString();
    }

    // One byte more than is allowed, to tell a file that is too large from
    // one that just fits. Its size is not asked: /proc and /sys say 0.
    const QByteArray bytes(file.read(maxReadSize + 1));
    if (bytes.size() > maxReadSize)
        return QString();
    return QString::fromUtf8(bytes);
}

} // namespace luna
