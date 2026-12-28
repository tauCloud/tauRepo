package("tauwave")
    set_homepage("https://github.com/tauCloud/tauWAVE")
    set_description("tauWAVE C++23 source distribution")
    set_license("AGPL-3.0-only")
    -- The consumer specifies the full Git commit in add_requires.
    local root = os.getenv("TAUCLOUD_LOCAL")
    set_urls(root and path.join(root, "tauWAVE", ".git") or "https://github.com/tauCloud/tauWAVE.git")
    set_kind("library", {headeronly = true})

    on_install(function (package)
        local root = package:installdir("share/tauWAVE")
        os.mkdir(root)
        if os.isfile("RELEASE_NOTES.md") then
            os.cp("RELEASE_NOTES.md", root)
        end
        for _, file in ipairs({"app", "examples", "cli", "runtime", "include", "src", "tests", "LICENSE", "README.md", "xmake.lua", "LICENSING.md"}) do
            os.cp(file, root)
        end
    end)
    on_test(function (package)
        assert(os.isfile(package:installdir("share/tauWAVE/xmake.lua")))
    end)
