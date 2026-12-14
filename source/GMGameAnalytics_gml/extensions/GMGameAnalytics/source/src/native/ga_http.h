// GMGameAnalytics: the HTTP client the extension gives the GameAnalytics C++ SDK (instead of curl + OpenSSL).
// One small POST function per OS: WinHTTP (ga_http_win.cpp), NSURLSession (ga_http_apple.mm), the system's
// libcurl loaded at run time (ga_http_linux.cpp).
#pragma once

#include <cstdint>
#include <functional>
#include <memory>
#include <string>
#include <vector>

#include "GameAnalytics/GAHttpClient.h"

namespace gmga
{
    struct HttpResult
    {
        long status = -1;           // HTTP status, -1 = no response (no network, DNS, TLS, timeout)
        std::vector<uint8_t> body;  // response body
        std::string error;          // why there was no response
    };

    // Platform part: one blocking HTTPS POST. `headers` are full header lines ("Authorization: ...").
    HttpResult httpPost(const std::string& url, const std::vector<std::string>& headers, const std::vector<uint8_t>& body,
                        int timeoutSeconds);

    // Called before the first request / after the last one (load or unload the platform library).
    bool httpStartup(std::string& error);
    void httpShutdown();

    // How the client reports each request (it goes to the GML log callback).
    using HttpLogFn = std::function<void(int level, const std::string& message)>;

    // The GAHttpClient the SDK uses. `sandbox()` is read on every request: true sends to sandbox-api.gameanalytics.com.
    std::unique_ptr<gameanalytics::GAHttpClient> makeHttpClient(std::function<bool()> sandbox, HttpLogFn log);
}
