// GMWhisper: comparing texts
#pragma once

#include <string>
#include <vector>

namespace gwh
{
    // Lower case, without accents, punctuation and double spaces: "¡Ábre la PUERTA!" -> "abre la puerta"
    std::string plain(const std::string& utf8);
    // 0 - 1: how alike two texts are, by the letters that would have to change
    double likeness(const std::string& a, const std::string& b);
    struct Match { int index = -1; double score = 0; };
    Match best_phrase(const std::string& text, const std::vector<std::string>& phrases);
    std::string trim(const std::string& s);
    std::string joined_halves(const std::string& s); // emoji as GameMaker's browser runner writes them -> UTF-8
    std::string valid_utf8(const std::string& s);    // without broken letters
}
