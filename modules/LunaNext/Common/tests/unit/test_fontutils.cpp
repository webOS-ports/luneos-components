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

#include <QtGlobal>

#include "fontutils.h"
#include "units.h"

using luna::FontUtils;
using luna::Units;

namespace
{

class FontUtilsTest : public ::testing::Test
{
protected:
    void TearDown() override
    {
        qunsetenv("LUNA_UI_SCALE");
        qunsetenv("GRID_UNIT_PX");
    }

    void gridUnit(const char *px)
    {
        qputenv("LUNA_UI_SCALE", "1");
        qputenv("GRID_UNIT_PX", px);
        Units units;
    }
};

}

TEST_F(FontUtilsTest, aNamedSizeIsAShareOfFourteenDp)
{
    gridUnit("16");
    FontUtils fonts;
    EXPECT_DOUBLE_EQ(fonts.sizeToPixels("medium"), 28);
    EXPECT_DOUBLE_EQ(fonts.sizeToPixels("28pt"), 56);
    EXPECT_DOUBLE_EQ(fonts.sizeToPixels("enormous"), 0);
}

TEST_F(FontUtilsTest, aPixelSizeIsInEnyosPixels)
{
    gridUnit("10");
    FontUtils fonts;
    EXPECT_DOUBLE_EQ(fonts.sizeToPixels("16px"), 16);
    gridUnit("15");
    EXPECT_DOUBLE_EQ(fonts.sizeToPixels("16px"), 24);
    EXPECT_DOUBLE_EQ(fonts.sizeToPixels("14px"), 21);
    EXPECT_DOUBLE_EQ(fonts.sizeToPixels("13.5px"), 20);  // 20.25
}

TEST_F(FontUtilsTest, aPixelSizeThatIsNoSizeIsNone)
{
    gridUnit("15");
    FontUtils fonts;
    EXPECT_DOUBLE_EQ(fonts.sizeToPixels("px"), 0);
    EXPECT_DOUBLE_EQ(fonts.sizeToPixels("bigpx"), 0);
    EXPECT_DOUBLE_EQ(fonts.sizeToPixels("nanpx"), 0);
    EXPECT_DOUBLE_EQ(fonts.sizeToPixels("infpx"), 0);
    EXPECT_DOUBLE_EQ(fonts.sizeToPixels("-4px"), 0);
    EXPECT_DOUBLE_EQ(fonts.sizeToPixels("0px"), 0);
    // times the grid unit, more than the int it is rounded to holds
    EXPECT_DOUBLE_EQ(fonts.sizeToPixels("3e9px"), 0);
    EXPECT_DOUBLE_EQ(fonts.sizeToPixels("10001px"), 0);
    EXPECT_DOUBLE_EQ(fonts.sizeToPixels("10000px"), 15000);
}
