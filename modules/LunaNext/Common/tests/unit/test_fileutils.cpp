/*
 * Copyright (C) 2027 Herman van Hazendonk <github.com@herrie.org>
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

#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>

#include <QByteArray>
#include <QFile>
#include <QString>
#include <QTemporaryDir>

#include "fileutils.h"

using luna::FileUtils;

namespace
{

class FileUtilsTest : public ::testing::Test
{
protected:
    void SetUp() override
    {
        ASSERT_TRUE(dir.isValid());
    }

    /* Writes a file into the test's own directory and gives its path. */
    QString write(const QString &name, const QByteArray &bytes)
    {
        const QString path(dir.filePath(name));
        QFile file(path);
        EXPECT_TRUE(file.open(QIODevice::WriteOnly));
        EXPECT_EQ(file.write(bytes), bytes.size());
        return path;
    }

    QTemporaryDir dir;
    FileUtils utils;
};

TEST_F(FileUtilsTest, ExistsTakesAPathOrAFileUrl)
{
    const QString path(write("appinfo.json", "{}"));
    EXPECT_TRUE(utils.exists(path));
    EXPECT_TRUE(utils.exists("file://" + path));
    EXPECT_TRUE(utils.exists(dir.path()));
    EXPECT_FALSE(utils.exists(dir.filePath("missing.json")));
    EXPECT_FALSE(utils.exists("file://" + dir.filePath("missing.json")));
}

TEST_F(FileUtilsTest, ReadGivesTheTextOfAFile)
{
    const QByteArray text("{ \"id\": \"org.example\", \"title\": \"Caf\xc3\xa9\" }\n");
    const QString path(write("appinfo.json", text));
    EXPECT_EQ(utils.read(path), QString::fromUtf8(text));
    EXPECT_EQ(utils.read("file://" + path), QString::fromUtf8(text));
}

TEST_F(FileUtilsTest, ReadOfAnEmptyFileIsEmpty)
{
    EXPECT_EQ(utils.read(write("empty", QByteArray())), QString());
}

TEST_F(FileUtilsTest, ReadOfWhatIsNotThereIsEmpty)
{
    EXPECT_EQ(utils.read(dir.filePath("missing.json")), QString());
    EXPECT_EQ(utils.read("file://" + dir.filePath("missing.json")), QString());
    EXPECT_EQ(utils.read(QString()), QString());
}

TEST_F(FileUtilsTest, ReadOfADirectoryIsEmpty)
{
    EXPECT_EQ(utils.read(dir.path()), QString());
}

/* /dev/zero never ends: it must not be read at all. */
TEST_F(FileUtilsTest, ReadOfADeviceIsEmpty)
{
    EXPECT_EQ(utils.read("/dev/zero"), QString());
}

/* A pipe nobody writes to would hold the caller for ever. The alarm ends the
 * test, as a failure, should read() wait on it after all. */
TEST_F(FileUtilsTest, ReadOfAPipeIsEmptyAndDoesNotWait)
{
    const QString path(dir.filePath("pipe"));
    ASSERT_EQ(mkfifo(QFile::encodeName(path).constData(), 0600), 0);
    alarm(10);
    EXPECT_EQ(utils.read(path), QString());
    alarm(0);
}

/* Nor is what waits in a pipe read: it is no file. */
TEST_F(FileUtilsTest, ReadOfAPipeWithTextInItIsEmpty)
{
    const QString path(dir.filePath("pipe"));
    ASSERT_EQ(mkfifo(QFile::encodeName(path).constData(), 0600), 0);
    const int writer = ::open(QFile::encodeName(path).constData(), O_RDWR | O_NONBLOCK);
    ASSERT_GE(writer, 0);
    ASSERT_EQ(::write(writer, "text", 4), 4);
    alarm(10);
    EXPECT_EQ(utils.read(path), QString());
    alarm(0);
    ::close(writer);
}

TEST_F(FileUtilsTest, ReadOfAFileItMayNotReadIsEmpty)
{
    if (geteuid() == 0)
        GTEST_SKIP() << "root reads a file whatever its mode";
    const QString path(write("secret", "hidden"));
    ASSERT_TRUE(QFile::setPermissions(path, QFileDevice::WriteOwner));
    EXPECT_EQ(utils.read(path), QString());
}

TEST_F(FileUtilsTest, ReadTakesAFileOfJustTheLargestSize)
{
    const QByteArray bytes(FileUtils::maxReadSize, 'a');
    EXPECT_EQ(utils.read(write("fits", bytes)).size(), FileUtils::maxReadSize);
}

TEST_F(FileUtilsTest, ReadOfAFileThatIsTooLargeIsEmpty)
{
    const QByteArray bytes(FileUtils::maxReadSize + 1, 'a');
    EXPECT_EQ(utils.read(write("too-large", bytes)), QString());
}

/* A /proc file says its size is 0 and has text all the same. */
TEST_F(FileUtilsTest, ReadTakesAFileWhoseSizeReadsAsZero)
{
    if (!QFile::exists("/proc/self/stat"))
        GTEST_SKIP() << "no /proc here";
    EXPECT_FALSE(utils.read("/proc/self/stat").isEmpty());
}

} // namespace
