#include <tau/net/listen.hpp>
#include <tau/tun/stack.hpp>

int main()
{
    auto addr = tau::net::parse_listen("127.0.0.1:8080");
    if (!addr || addr->port != 8080)
    {
        return 1;
    }
    tau::tun::stack stack;
    return tau::tun::ip_address::parse("::1") ? 0 : 1;
}
