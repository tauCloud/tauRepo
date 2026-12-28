package("tautide")
    set_homepage("https://github.com/tauCloud/tauTIDE")
    set_description("tauTIDE C++23 source distribution")
    set_license("GPL-3.0-only")
    -- The consumer specifies the full Git commit in add_requires.
    local root = os.getenv("TAUCLOUD_LOCAL")
    set_urls(root and path.join(root, "tauTIDE", ".git") or "https://github.com/tauCloud/tauTIDE.git")
    set_kind("library", {headeronly = true})

    on_install(function (package)
        local root = package:installdir("share/tauTIDE")
        os.mkdir(root)
        if os.isfile("RELEASE_NOTES.md") then
            os.cp("RELEASE_NOTES.md", root)
        end
        for _, file in ipairs({"tau_transfer", "tau_proxy", "tau_vpn", "LICENSE", "README.md", "xmake.lua", "LICENSING.md", "PORT-LINKING-LICENSE.md"}) do
            os.cp(file, root)
        end
    end)
    on_test(function (package)
        assert(os.isfile(package:installdir("share/tauTIDE/xmake.lua")))
    end)
