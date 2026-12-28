package("taufin")
    set_homepage("https://github.com/tauCloud/tauFIN")
    set_description("tauFIN C++23 network libraries and source distribution")
    set_license("MIT")
    -- The consumer specifies the full Git commit in add_requires.
    local root = os.getenv("TAUCLOUD_LOCAL")
    set_urls(root and path.join(root, "tauFIN", ".git") or "https://github.com/tauCloud/tauFIN.git")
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
