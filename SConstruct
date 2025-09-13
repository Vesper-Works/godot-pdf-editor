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
env.Append(CPPPATH=["src/"])
env.Append(CCFLAGS=['-fexceptions'])
sources = Glob("src/*.cpp")

podofo_includes = os.environ.get("NIX_PODOFO_INCLUDE", "")
podofo_libs = os.environ.get("NIX_PODOFO_LIB", "")

if podofo_includes and podofo_libs:
    print(podofo_includes)
    print(podofo_libs)
    env.Append(CPPPATH=[podofo_includes])
    env.Append(LIBPATH=[podofo_libs])
    env.Append(LIBS=["podofo"])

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
    print("target is: pdf-editor/bin/libgdexample{}{}".format(env["suffix"], env["SHLIBSUFFIX"]))
    library = env.SharedLibrary(
        target="pdf-editor/bin/libgdexample{}{}".format(env["suffix"], env["SHLIBSUFFIX"]),
        source=sources,
    )

# Ensure the DLLs are copied to the target directory
# if env["platform"] == "windows":

Default(library)
