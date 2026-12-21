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
        });
        RecordNames collisions;
        collisions.Load(argv[1], [](auto) { return 1; });
        assert(collisions.Find(1).empty());
        uint64_t id;
        while (std::cin >> std::hex >> id)
            std::cout << names.Find(id) << '\n';
    }
}
