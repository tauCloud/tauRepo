package("tauwave")
    set_homepage("https://github.com/tauCloud/tauWAVE")
    set_description("tauWAVE C++23 source distribution")
    set_license("AGPL-3.0-only")
    set_urls("https://github.com/tauCloud/tauWAVE.git")
    add_versions("0.1.0-split.1", "c2d8629e43293c30bc9e4899ffab2b05b3f2f93b")
    add_versions("0.1.0-split.2", "47e435275138ce605831f885cedf889bbe329d60")
    set_kind("library", {headeronly = true})

    on_install(function (package)
        local root = package:installdir("share/tauWAVE")
        os.mkdir(root)
        for _, file in ipairs({"app", "examples", "cli", "runtime", "include", "src", "tests", "LICENSE", "README.md", "xmake.lua", "LICENSING.md"}) do
            os.cp(file, root)
        end
    end)
    on_test(function (package)
        assert(os.isfile(package:installdir("share/tauWAVE/xmake.lua")))
    end)
