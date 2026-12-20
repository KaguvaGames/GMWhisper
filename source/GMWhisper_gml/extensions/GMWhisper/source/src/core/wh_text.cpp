#include "wh_text.h"

#include <algorithm>
#include <cstdint>

namespace gwh
{
    namespace
    {
        // The next letter, or 0xFFFD and one byte for something broken
        std::uint32_t next(const std::string& s, std::size_t& i)
        {
            const auto b = [&](std::size_t k) { return k < s.size() ? static_cast<unsigned char>(s[k]) : 0u; };
            const unsigned c = b(i);
            const auto more = [&](std::size_t k) { return (b(i + k) & 0xC0) == 0x80; };
            if (c < 0x80) { i += 1; return c; }
            if (c >= 0xC2 && c < 0xE0 && more(1)) { const std::uint32_t v = (c & 31) << 6 | (b(i + 1) & 63); i += 2; return v; }
            if (c >= 0xE0 && c < 0xF0 && more(1) && more(2))
            {
                const std::uint32_t v = (c & 15) << 12 | (b(i + 1) & 63) << 6 | (b(i + 2) & 63);
                if (v >= 0x800) { i += 3; return v; }
            }
            if (c >= 0xF0 && c < 0xF5 && more(1) && more(2) && more(3))
            {
                const std::uint32_t v = (c & 7) << 18 | (b(i + 1) & 63) << 12 | (b(i + 2) & 63) << 6 | (b(i + 3) & 63);
                if (v >= 0x10000 && v < 0x110000) { i += 4; return v; }
            }
            i += 1;
            return 0xFFFD;
        }
        void put(std::string& o, std::uint32_t c)
        {
            if (c < 0x80) o += static_cast<char>(c);
            else if (c < 0x800) { o += static_cast<char>(0xC0 | c >> 6); o += static_cast<char>(0x80 | (c & 63)); }
            else if (c < 0x10000) { o += static_cast<char>(0xE0 | c >> 12); o += static_cast<char>(0x80 | (c >> 6 & 63)); o += static_cast<char>(0x80 | (c & 63)); }
            else { o += static_cast<char>(0xF0 | c >> 18); o += static_cast<char>(0x80 | (c >> 12 & 63)); o += static_cast<char>(0x80 | (c >> 6 & 63)); o += static_cast<char>(0x80 | (c & 63)); }
        }
        // Small letter without its accent. 0: not a letter, " ": a gap
        std::uint32_t fold(std::uint32_t c)
        {
            if (c < 0x80)
            {
                if (c >= 'A' && c <= 'Z') return c + 32;
                if ((c >= 'a' && c <= 'z') || (c >= '0' && c <= '9')) return c;
                return c == '\'' ? 0 : ' ';
            }
            if (c >= 0xC0 && c <= 0x17F)
            {
                static const char* const latin = "aaaaaaaceeeeiiiidnooooo ouuuuypsaaaaaaaceeeeiiiidnooooo ouuuuypy"; // C0 - FF
                static const char* const more = "aaaaaaccccccccddddeeeeeeeeeegggggggghhhhiiiiiiiiiiiijjkkkllllllllllnnnnnnnnnoooooooorrrrrrssssssssttttttuuuuuuuuuuuuwwyyyzzzzzzs"; // 100 - 17F
                const char v = c < 0x100 ? latin[c - 0xC0] : more[c - 0x100];
                return static_cast<unsigned char>(v);
            }
            if (c >= 0x300 && c < 0x370) return 0;                             // accents of their own
            if (c >= 0x391 && c <= 0x3A9) return c + 32;                       // Greek
            if (c >= 0x410 && c <= 0x42F) return c + 32;                       // Cyrillic
            if (c >= 0x400 && c <= 0x40F) return c + 80;
            if (c == 0x451) return 0x435;
            if (c < 0xC0 || (c >= 0x2000 && c < 0x2070) || (c >= 0x3000 && c < 0x3005) || (c >= 0x3008 && c < 0x3020) || (c >= 0xFF00 && c < 0xFF10) || (c >= 0xFF1A && c < 0xFF21) || c == 0xFFFD) return ' ';
            return c;
        }
        std::vector<std::uint32_t> letters(const std::string& s)
        {
            std::vector<std::uint32_t> o;
            for (std::size_t i = 0; i < s.size();)
            {
                const std::uint32_t c = fold(next(s, i));
                if (c == 0 || (c == ' ' && (o.empty() || o.back() == ' '))) continue;
                o.push_back(c);
            }
            if (!o.empty() && o.back() == ' ') o.pop_back();
            return o;
        }
        double alike(const std::vector<std::uint32_t>& a, const std::vector<std::uint32_t>& b)
        {
            if (a.empty() || b.empty()) return a.empty() && b.empty() ? 1 : 0;
            std::vector<std::size_t> row(b.size() + 1);
            for (std::size_t k = 0; k <= b.size(); ++k) row[k] = k;
            for (std::size_t i = 1; i <= a.size(); ++i)
            {
                std::size_t corner = row[0];
                row[0] = i;
                for (std::size_t k = 1; k <= b.size(); ++k)
                {
                    const std::size_t up = row[k];
                    row[k] = std::min({up + 1, row[k - 1] + 1, corner + (a[i - 1] == b[k - 1] ? 0 : 1)});
                    corner = up;
                }
            }
            return 1 - static_cast<double>(row.back()) / static_cast<double>(std::max(a.size(), b.size()));
        }
    }

    std::string plain(const std::string& s)
    {
        std::string o;
        for (const std::uint32_t c : letters(s)) put(o, c);
        return o;
    }

    double likeness(const std::string& a, const std::string& b) { return alike(letters(a), letters(b)); }

    Match best_phrase(const std::string& text, const std::vector<std::string>& phrases)
    {
        Match m;
        std::vector<std::uint32_t> t = letters(text);
        if (t.empty()) return m;
        if (t.size() > 2000) t.resize(2000);
        for (std::size_t i = 0; i < phrases.size(); ++i)
        {
            std::vector<std::uint32_t> p = letters(phrases[i]);
            if (p.size() > 2000) p.resize(2000);
            const double v = t.empty() || p.empty() ? 0 : alike(t, p);
            if (m.index < 0 || v > m.score) m = {static_cast<int>(i), v};
        }
        return m;
    }

    std::string trim(const std::string& s)
    {
        const std::size_t a = s.find_first_not_of(" \t\r\n"), b = s.find_last_not_of(" \t\r\n");
        return a == std::string::npos ? std::string() : s.substr(a, b - a + 1);
    }

    std::string joined_halves(const std::string& s)
    {
        if (s.find('\xED') == std::string::npos) return s;
        std::string o;
        const auto half = [&](std::size_t i, unsigned from) -> std::uint32_t { // one of the two halves, or 0
            if (i + 2 >= s.size() || static_cast<unsigned char>(s[i]) != 0xED) return 0;
            const unsigned b = static_cast<unsigned char>(s[i + 1]);
            return b >= from && b < from + 16 ? 0xD000u | (b & 63) << 6 | (static_cast<unsigned char>(s[i + 2]) & 63) : 0;
        };
        for (std::size_t i = 0; i < s.size();)
        {
            const std::uint32_t a = half(i, 0xA0), b = a ? half(i + 3, 0xB0) : 0;
            if (b) { put(o, 0x10000 + ((a & 0x3FF) << 10) + (b & 0x3FF)); i += 6; }
            else o += s[i++];
        }
        return o;
    }

    std::string valid_utf8(const std::string& s)
    {
        std::string o;
        for (std::size_t i = 0; i < s.size();)
        {
            const std::size_t from = i;
            if (next(s, i) != 0xFFFD || i - from == 3) o.append(s, from, i - from);
        }
        return o;
    }
}
