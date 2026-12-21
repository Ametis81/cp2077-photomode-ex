#pragma once

#include <cstdint>
#include <filesystem>
#include <fstream>
#include <map>
#include <string>
#include <string_view>

namespace App
{
// Use only literal record keys. Never interpret or execute mod directives.
class RecordNames
{
public:
    template<class Hash, class Wanted>
    void Load(const std::filesystem::path& aRoot, Hash aHash, Wanted aWanted)
    {
        namespace fs = std::filesystem;
        std::error_code ec;
        fs::recursive_directory_iterator it(aRoot, fs::directory_options::skip_permission_denied, ec), end;
        for (; !ec && it != end; it.increment(ec))
        {
            std::error_code error;
            if (!it->is_regular_file(error))
                continue;

            auto ext = it->path().extension().wstring();
            for (auto& c : ext)
                if (c >= L'A' && c <= L'Z')
                    c += L'a' - L'A';
            if (ext != L".yaml" && ext != L".yml" && ext != L".tweak")
                continue;

            std::ifstream file(it->path());
            std::string line;
            while (std::getline(file, line))
            {
                auto key = Key(line);
                if (key.empty())
                    continue;
                auto id = aHash(key);
                if (!aWanted(id))
                    continue;
                auto [entry, added] = m_names.try_emplace(id, key);
                if (!added && entry->second != key)
                    entry->second.clear(); // Ambiguous ID
            }
        }
    }

    static std::string_view Key(std::string_view line)
    {
        if (line.starts_with("\xEF\xBB\xBF"))
            line.remove_prefix(3);
        auto start = line.find_first_not_of(" \t");
        if (start == line.npos || line[start] == '#')
            return {};
        line.remove_prefix(start);
        auto colon = line.find(':');
        if (colon == line.npos)
            return {};
        auto key = line.substr(0, colon);
        key = key.substr(0, key.find_last_not_of(" \t") + 1);
        if (key.size() >= 2 && (key.front() == '"' || key.front() == '\'') && key.back() == key.front())
            key = key.substr(1, key.size() - 2);
        if (key.ends_with(".icon"))
            key.remove_suffix(5);
        if (key.empty() || key.size() > 250 || key.find_first_of(" \t{}[]") != key.npos)
            return {};
        return key;
    }

    std::string Find(uint64_t aID) const
    {
        auto it = m_names.find(aID);
        return it == m_names.end() ? std::string{} : it->second;
    }

private:
    std::map<uint64_t, std::string> m_names;
};
}
