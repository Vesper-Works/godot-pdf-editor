#!/usr/bin/env python
import os
import sys

env = SConscript("godot-cpp/SConstruct")

# For reference:
# - CCFLAGS are compilation flags shared between C and C++
# - CFLAGS are for C-specific compilation flags
# - CXXFLAGS are for C++-specific compilation flags
# - CPPFLAGS are for pre-processor flags
# - CPPDEFINES are for pre-processor defines
# - LINKFLAGS are for linking flags

# tweak this if you want to use different folders, or more folders, to store your source code in.
env.Append(CPPPATH=["src/", "include/"])
env.Append(LIBPATH=["libs/"])
env.Append(LIBS=["libs/*"])
sources = Glob("src/*.cpp")

if env["platform"] == "macos":
    library = env.SharedLibrary(
        "pdf-editor/bin/libgdexample.{}.{}.framework/libgdexample.{}.{}".format(
            env["platform"], env["target"], env["platform"], env["target"]
        ),
        source=sources,
    )
elif env["platform"] == "ios":
    if env["ios_simulator"]:
        library = env.StaticLibrary(
            "pdf-editor/bin/libgdexample.{}.{}.simulator.a".format(env["platform"], env["target"]),
            source=sources,
        )
    else:
        library = env.StaticLibrary(
            "pdf-editor/bin/libgdexample.{}.{}.a".format(env["platform"], env["target"]),
            source=sources,
        )
else:
    library = env.SharedLibrary(
        "pdf-editor/bin/libgdexample{}{}".format(env["suffix"], env["SHLIBSUFFIX"]),
        source=sources,
    )

# Ensure the DLLs are copied to the target directory 
if env["platform"] == "windows":
    dlls = [
        "libs/podofo.dll",
        "libs/brotlicommon.dll",
        "libs/brotlidec.dll",
        "libs/bz2.dll",
        "libs/fontconfig-1.dll",
        "libs/freetype.dll",
        "libs/iconv-2.dll",
        "libs/jpeg62.dll",
        "libs/libcrypto-3-x64.dll",
        "libs/libexpat.dll",
        "libs/liblzma.dll",
        "libs/libpng16.dll",
        "libs/libxml2.dll",
        "libs/tiff.dll",
        "libs/zlib1.dll"
    ]
    env.Install("pdf-editor/bin", dlls)
Default(library)
