#include "../src/App/PhotoMode/RecordNames.hpp"
#include <cassert>
#include <iostream>

int main(int argc, char** argv)
{
    using App::RecordNames;
    assert(RecordNames::Key("  # Character.Test:").empty());
    assert(RecordNames::Key("\xEF\xBB\xBF\"Character.Test.icon\":") == "Character.Test");
    assert(RecordNames::Key(" 'Character.Test' : {}") == "Character.Test");
    assert(RecordNames::Key("Character.Test:") == "Character.Test");
    assert(RecordNames::Key("no separator").empty());
    assert(RecordNames::Key("Character.$(name):") != "Character.Test");
    const auto all = [](uint64_t) { return true; };
    auto hash = [](std::string_view name) {
        if (name == "Character.Example") return 1;
        if (name == "Character.Other") return 2;
        if (name == "Character.Disabled") return 3;
        return 4;
    };
    RecordNames filtered;
    filtered.Load("tests/data", hash, [](uint64_t id) { return id != 2; });
    assert(filtered.Find(1) == "Character.Example");
    assert(filtered.Find(2).empty());
    assert(filtered.Find(3).empty());
    RecordNames full;
    full.Load("tests/data", hash, all);
    assert(full.Find(2) == "Character.Other");
    RecordNames collisions;
    collisions.Load("tests/data", [](auto) { return 1; }, all);
    assert(collisions.Find(1).empty());
    if (argc == 2)
    {
        RecordNames names;
        names.Load(argv[1], [](std::string_view name) {
            uint32_t crc = 0xffffffffU;
            for (unsigned char c : name)
            {
                crc ^= c;
                for (int i = 0; i < 8; ++i)
                    crc = (crc >> 1) ^ ((crc & 1) ? 0xedb88320U : 0U);
            }
            return (uint64_t(name.size()) << 32) | ~crc;
        }, all);
        uint64_t id;
        while (std::cin >> std::hex >> id)
            std::cout << names.Find(id) << '\n';
    }
}
