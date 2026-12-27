package("tautide")
    set_homepage("https://github.com/tauCloud/tauTIDE")
    set_description("tauTIDE C++23 source distribution")
    set_license("GPL-3.0-only")
    -- Optional local transport for unpublished pins. The commit remains fixed.
    local root = os.getenv("TAUCLOUD_LOCAL")
    set_urls(root and path.join(root, "tauTIDE", ".git") or "https://github.com/tauCloud/tauTIDE.git")
    add_versions("0.1.0-split.1", "35b8224cd2221fb4ec081b54378c74ebd05fc41a")
    add_versions("0.1.0-split.2", "35b8224cd2221fb4ec081b54378c74ebd05fc41a")
    add_versions("0.1.0-alpha.1", "5b449064da0d08081899b63c72353a81dd5e8709")
    add_versions("0.1.0-alpha.1.1", "5b449064da0d08081899b63c72353a81dd5e8709")
    add_versions("0.1.0-dev.1", "5bf2e09cf496e0859f29a48a8d617337e33a7b97")
    add_versions("0.1.0-alpha.2", "cc2fa70a82bf77faad75a2e42cd22704f1fcfe49")
    add_versions("0.1.0-alpha.2.1", "cc2fa70a82bf77faad75a2e42cd22704f1fcfe49")
    add_versions("0.1.0-alpha.3", "cc2fa70a82bf77faad75a2e42cd22704f1fcfe49")
    add_versions("0.1.0-dev.2", "cc2fa70a82bf77faad75a2e42cd22704f1fcfe49")
    add_versions("0.1.0-dev.3", "703338b3350e56af208cb3a05ccd699f4def84b5")
    add_versions("0.1.0-dev.4", "f325711d5c86c297d7b473a2d6de5c21214a9542")
    add_versions("0.1.0-dev.5", "bce5725bc55e16dc7d790526b32802e2dcfb91d6")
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
