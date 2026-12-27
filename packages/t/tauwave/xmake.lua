package("tauwave")
    set_homepage("https://github.com/tauCloud/tauWAVE")
    set_description("tauWAVE C++23 source distribution")
    set_license("AGPL-3.0-only")
    -- Optional local transport for unpublished pins. The commit remains fixed.
    local root = os.getenv("TAUCLOUD_LOCAL")
    set_urls(root and path.join(root, "tauWAVE", ".git") or "https://github.com/tauCloud/tauWAVE.git")
    add_versions("0.1.0-split.1", "c2d8629e43293c30bc9e4899ffab2b05b3f2f93b")
    add_versions("0.1.0-split.2", "47e435275138ce605831f885cedf889bbe329d60")
    add_versions("0.1.0-alpha.1", "b55dfbe128f327ac1f258794d0f7e7bdd18db344")
    add_versions("0.1.0-alpha.1.1", "e9151c4fe63a109c9de1def4ff4e04fa3f64fd1d")
    add_versions("0.1.0-dev.1", "74868b975d4195eeac889ac8dfed96dd54ab2379")
    add_versions("0.1.0-alpha.2", "b5236ba22fa94b642f12c7dcb832d7407f782c3b")
    add_versions("0.1.0-alpha.2.1", "b5236ba22fa94b642f12c7dcb832d7407f782c3b")
    add_versions("0.1.0-alpha.3", "af11ad6e568d1338adb27849a49c78733442463e")
    add_versions("0.1.0-dev.2", "23c1e17d16c2ac13c937dba66385cb5fea2d95ee")
    add_versions("0.1.0-dev.3", "657ee80d3596ab8fe688cdaabfa8db8db7d660e7")
    add_versions("0.1.0-dev.4", "657ee80d3596ab8fe688cdaabfa8db8db7d660e7")
    add_versions("0.1.0-dev.5", "657ee80d3596ab8fe688cdaabfa8db8db7d660e7")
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
