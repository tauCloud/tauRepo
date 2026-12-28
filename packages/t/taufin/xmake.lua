package("taufin")
    set_homepage("https://github.com/tauCloud/tauFIN")
    set_description("tauFIN C++23 network libraries and source distribution")
    set_license("MIT")
    -- Optional local transport for unpublished pins. The commit remains fixed.
    local root = os.getenv("TAUCLOUD_LOCAL")
    set_urls(root and path.join(root, "tauFIN", ".git") or "https://github.com/tauCloud/tauFIN.git")
    add_versions("0.1.0-split.1", "fe2d24a016a29681fa49e022ce9177e6e8caffc8")
    add_versions("0.1.0-split.2", "fe2d24a016a29681fa49e022ce9177e6e8caffc8")
    add_versions("0.1.0-alpha.1", "91dd1a3dbfaee8a4a54d974e5d2426bc6163e69e")
    add_versions("0.1.0-alpha.1.1", "91dd1a3dbfaee8a4a54d974e5d2426bc6163e69e")
    add_versions("0.1.0-dev.1", "6950f265e0bb2b961fa30984b410c4a0d8733d66")
    add_versions("0.1.0-alpha.2", "dbf098b032a1e0f150466f2749dbf0070b69367d")
    add_versions("0.1.0-alpha.2.1", "d70aa094fdcb4401d7f848c3ceaffc6a7a54f060")
    add_versions("0.1.0-alpha.3", "d70aa094fdcb4401d7f848c3ceaffc6a7a54f060")
    add_versions("0.1.0-dev.2", "d70aa094fdcb4401d7f848c3ceaffc6a7a54f060")
    add_versions("0.1.0-dev.3", "d70aa094fdcb4401d7f848c3ceaffc6a7a54f060")
    add_versions("0.1.0-dev.4", "d70aa094fdcb4401d7f848c3ceaffc6a7a54f060")
    add_versions("0.1.0-dev.5", "d70aa094fdcb4401d7f848c3ceaffc6a7a54f060")
    add_versions("0.1.0-dev.6", "d70aa094fdcb4401d7f848c3ceaffc6a7a54f060")
    add_versions("0.1.0-dev.7", "d70aa094fdcb4401d7f848c3ceaffc6a7a54f060")
    add_versions("0.1.0-dev.8", "d70aa094fdcb4401d7f848c3ceaffc6a7a54f060")
    add_versions("0.1.0-dev.9", "d70aa094fdcb4401d7f848c3ceaffc6a7a54f060")
    add_versions("0.1.0-dev.10", "d70aa094fdcb4401d7f848c3ceaffc6a7a54f060")
    add_versions("0.1.0-dev.11", "d70aa094fdcb4401d7f848c3ceaffc6a7a54f060")
    add_configs("source_only", {description = "Install the source distribution without static archives", default = false, type = "boolean"})
    on_load(function (package)
        if not package:config("source_only") then
            package:add("links", "tau_tun", "tau_net", "tau_endpoint")
            if package:is_plat("windows", "mingw") then
                package:add("syslinks", "iphlpapi", "advapi32", "ws2_32")
            elseif package:is_plat("macosx") then
                package:add("frameworks", "SystemConfiguration", "CoreFoundation")
            end
        end
    end)

    on_install(function (package)
        if not package:config("source_only") then
            import("package.tools.xmake").install(package, {"--tests=n", "--fuzz=n"})
        end
        local root = package:installdir("share/tauFIN")
        os.mkdir(root)
        if os.isfile("RELEASE_NOTES.md") then
            os.cp("RELEASE_NOTES.md", root)
        end
        for _, file in ipairs({"net", "src", "bench", "tests", "include", "fuzz", "LICENSE", "README.md", "xmake.lua"}) do
            os.cp(file, root)
        end
    end)
    on_test(function (package)
        assert(os.isfile(package:installdir("share/tauFIN/xmake.lua")))
        if not package:config("source_only") then
            assert(package:check_cxxsnippets({test = [[
                #include <tau/net/listen.hpp>
                #include <tau/tun/stack.hpp>
                void test() { (void)tau::net::parse_listen("127.0.0.1:80"); }
            ]]}, {configs = {languages = "cxx23"}}))
        end
    end)
