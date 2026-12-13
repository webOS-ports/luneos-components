/*
 * Copyright (C) 2015 Simon Busch <morphis@gravedo.de>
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

#ifndef VOLUMECONTROL_H
#define VOLUMECONTROL_H

#include <QObject>
#include <QTimer>
#include <QEvent>

class VolumeKeys : public QObject
{
    Q_OBJECT
    /*!
     * The volume keys go on to the window that has the keyboard, as any other
     * key does, instead of changing the volume: an application in front that
     * asked for them (a camera, for its shutter). keyPressed and keyReleased
     * are still emitted. A key held as this turns on stops changing the
     * volume.
     */
    Q_PROPERTY(bool passToWindow READ passToWindow WRITE setPassToWindow NOTIFY passToWindowChanged)
public:
    explicit VolumeKeys(QObject *parent = 0);
    ~VolumeKeys();

    virtual bool eventFilter(QObject *watched, QEvent *event);

    bool passToWindow() const { return mPassToWindow; }
    void setPassToWindow(bool pass);

signals:
    void volumeUp();
    void volumeDown();

    /*!
     * A volume key went down or came up: Qt::Key_VolumeUp or
     * Qt::Key_VolumeDown. Auto-repeat is left out, so a press is reported once
     * however long the key is held. The keys are still taken here and step the
     * volume as before; these are for whoever needs to know a key is held, such
     * as a chord with the power key.
     */
    void keyPressed(int key);
    void keyReleased(int key);

    void passToWindowChanged();

private slots:
    void changeVolume();

private:
    QTimer mKeyRepeatDelayTimer;
    QTimer mKeyRepeatTimer;
    bool mVolumeUp;
    bool mPassToWindow;

    void stopKeyRepeat();
};

#endif // VOLUMECONTROL_H
