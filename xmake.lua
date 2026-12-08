add_rules("mode.debug", "mode.release")

target("grove")
    set_kind("binary")
    add_files("src/main.zig")
    set_toolchains("zig") -- Ensures Zig handles cross-compilation cleanly

    -- Normalize OS and CPU names for the output filename
    on_load(function (target)
        local os_map = {
            macosx = "macos",
            windows = "windows",
            linux = "linux"
        }
        local arch_map = {
            x64 = "x86_64",
            x86_64 = "x86_64",
            arm64 = "arm64",
            aarch64 = "arm64",
            x86 = "x86",
            i386 = "x86"
        }

        local os_name = os_map[target:plat()] or target:plat()
        local arch_name = arch_map[target:arch()] or target:arch()
        target:set("basename", string.format("grove-%s-%s", os_name, arch_name))
    end)

-- Custom task to build for all platforms/architectures into ./dist
task("dist")
    set_category("action")
    set_menu {
        usage = "xmake dist",
        description = "Build release binaries for all supported OS and CPU architectures"
    }
    on_run(function ()
        local matrix = {
            {plat = "windows", arch = "x64"},
            {plat = "windows", arch = "arm64"},
            {plat = "windows", arch = "x86"},
            {plat = "linux",   arch = "x86_64"},
            {plat = "linux",   arch = "arm64"},
            {plat = "macosx",  arch = "x86_64"},
            {plat = "macosx",  arch = "arm64"}
        }

        os.mkdir("dist")

        for _, m in ipairs(matrix) do
            print("==> Building for %s (%s)...", m.plat, m.arch)
            os.execv("xmake", {"f", "-p", m.plat, "-a", m.arch, "-m", "release", "-y"})
            os.execv("xmake", {"build", "grove"})
            os.execv("xmake", {"install", "-o", "dist", "grove"})
        end

        print("==> Done! All binaries saved in ./dist")
    end)
