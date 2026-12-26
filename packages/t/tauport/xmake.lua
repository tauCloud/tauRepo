package("tauport")
    set_homepage("https://github.com/tauCloud/tauPORT")
    set_description("tauPORT C++23 source distribution")
    set_license("Apache-2.0")
    set_urls("https://github.com/tauCloud/tauPORT.git")
    add_versions("0.1.0-split.1", "dd48083c3f2eef5db1dd1bca6a3b81abfc2b34d6")
    add_versions("0.1.0-split.2", "dd48083c3f2eef5db1dd1bca6a3b81abfc2b34d6")
    set_kind("library", {headeronly = true})

    on_install(function (package)
        local root = package:installdir("share/tauPORT")
        os.mkdir(root)
        for _, file in ipairs({"app", "examples", "include", "src", "tests", "LICENSE", "README.md", "xmake.lua", "NOTICE"}) do
            os.cp(file, root)
        end
    end)
    on_test(function (package)
        assert(os.isfile(package:installdir("share/tauPORT/xmake.lua")))
    end)
