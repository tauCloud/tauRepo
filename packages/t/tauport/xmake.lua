package("tauport")
    set_homepage("https://github.com/tauCloud/tauPORT")
    set_description("tauPORT C++23 source distribution")
    set_license("Apache-2.0")
    -- The consumer specifies the full Git commit in add_requires.
    local root = os.getenv("TAUCLOUD_LOCAL")
    set_urls(root and path.join(root, "tauPORT", ".git") or "https://github.com/tauCloud/tauPORT.git")
    set_kind("library", {headeronly = true})

    on_install(function (package)
        local root = package:installdir("share/tauPORT")
        os.mkdir(root)
        if os.isfile("RELEASE_NOTES.md") then
            os.cp("RELEASE_NOTES.md", root)
        end
        for _, file in ipairs({"app", "examples", "include", "src", "tests", "LICENSE", "README.md", "xmake.lua", "NOTICE"}) do
            os.cp(file, root)
        end
    end)
    on_test(function (package)
        assert(os.isfile(package:installdir("share/tauPORT/xmake.lua")))
    end)
