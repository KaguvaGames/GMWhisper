// GMWhisper: finding and reading the game's files on every platform
#pragma once

#include "engine/wh_host.h"

namespace gwh::files
{
    // A path as GML gives it: an included file ("models/tiny.bin"), or a full path (game_save_id + ...). Null: no such file.
    // Read piece by piece, so that a large model is never in memory twice
    std::unique_ptr<ByteSource> open(const std::string& path);
}
