package("tauport")
    set_homepage("https://github.com/tauCloud/tauPORT")
    set_description("tauPORT C++23 source distribution")
    set_license("Apache-2.0")
    -- Optional local transport for unpublished pins. The commit remains fixed.
    local root = os.getenv("TAUCLOUD_LOCAL")
    set_urls(root and path.join(root, "tauPORT", ".git") or "https://github.com/tauCloud/tauPORT.git")
    add_versions("0.1.0-split.1", "dd48083c3f2eef5db1dd1bca6a3b81abfc2b34d6")
    add_versions("0.1.0-split.2", "dd48083c3f2eef5db1dd1bca6a3b81abfc2b34d6")
    add_versions("0.1.0-alpha.1", "d13f8fa4dffdb2cb7f29fa8a312d69ee69a9cec7")
    add_versions("0.1.0-alpha.1.1", "d13f8fa4dffdb2cb7f29fa8a312d69ee69a9cec7")
    add_versions("0.1.0-dev.1", "b402a4d61f993f7a1d6a8fa176d99bd3db9ed736")
    add_versions("0.1.0-alpha.2", "0d93a329a49fed58bb2c0a94fefddc7336154400")
    add_versions("0.1.0-alpha.2.1", "0d93a329a49fed58bb2c0a94fefddc7336154400")
    add_versions("0.1.0-alpha.3", "3882ac4519799d55bb5ab5f91110c796914872ad")
    add_versions("0.1.0-dev.2", "3882ac4519799d55bb5ab5f91110c796914872ad")
    add_versions("0.1.0-dev.3", "842f02e03c7616b7c46d8e4d5133cff803305dca")
    add_versions("0.1.0-dev.4", "842f02e03c7616b7c46d8e4d5133cff803305dca")
    add_versions("0.1.0-dev.5", "842f02e03c7616b7c46d8e4d5133cff803305dca")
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
