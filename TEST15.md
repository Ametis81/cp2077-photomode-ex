# PhotoModeEx Test 15 for Cyberpunk 2077 2.51

Based on psiberx/cp2077-photomode-ex at 0cee526. Use matching 1.5.2 scripts.
The test changes custom character registration only. Inventory and pose filters are unchanged.

If a Photo Mode puppet has no usable debug name, the plugin indexes literal keys from
r6/tweaks (.yaml, .yml and .tweak) once during registration. It checks candidates against
the record ID. Ambiguous or unavailable names are logged and skipped. Generated keys,
scripts and files outside this directory may require a different source of names.
Keep your current plugin as a backup outside the game folder.

## Build on Windows

With Visual Studio 2022 C++ tools, Git and xmake installed, run in a recursive checkout:

    git submodule update --init --recursive
    xmake f -y -m release -a x64
    xmake build -y PhotoModeEx

For the standalone source ZIP the submodules are included. Skip the git command.
Look for PhotoModeEx.dll under build. The workflow produces a DLL artifact as well.

## Verify

1. Close the game. Replace only red4ext/plugins/PhotoModeEx/PhotoModeEx.dll.
2. Start the game without CET edits. Check the newest PhotoModeEx log for
   "Test 15 recovered" and "Skipping unresolved". Check registered names for the installed NPCs.
3. Confirm the names and icons in Photo Mode, then spawn one custom character.
   Verify a standard NPC and a previously working custom NPC too.
4. For the separate Test 13, compare the sniper category before and after adding a
   compatible rifle. Do not rely on character indices from older logs.
5. Close the game and restore the original DLL to roll back.
