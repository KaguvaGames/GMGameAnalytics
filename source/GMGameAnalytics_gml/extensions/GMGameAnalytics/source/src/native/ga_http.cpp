// GMGameAnalytics: the GAHttpClient given to the GameAnalytics C++ SDK (platform-independent part).
#include "ga_http.h"

#include <algorithm>

#include <utility>

namespace gmga
{
    namespace
    {
        // GameAnalytics' sandbox refuses the public sandbox keys on /remote_configs/v1/init (HTTP 401, which turns the
        // SDK off), but accepts the same request on its older /v2/<game key>/init. In sandbox mode only, the SDK's init
        // goes there; the sandbox has no remote configs anyway.
        std::string sandboxInitPath(const std::string& url)
        {
            const std::string from = "/remote_configs/v1/init?";
            const auto at = url.find(from);
            if (at == std::string::npos) return url;
            const auto k = url.find("game_key=", at);
            if (k == std::string::npos) return url;
            const auto kEnd = url.find('&', k);
            const std::string key = url.substr(k + 9, kEnd == std::string::npos ? std::string::npos : kEnd - (k + 9));
            return url.substr(0, at) + "/v2/" + key + "/init?" + url.substr(at + from.size());
        }

        // For an error answer, the first 300 characters of the server's reply (it says what was wrong)
        // (A 200 from /events can still carry a list of rejected events: that is shown too)
        std::string replyText(const HttpResult& r)
        {
            if (r.body.empty()) return {};
            const bool ok = r.status >= 200 && r.status < 300;
            const std::string all(reinterpret_cast<const char*>(r.body.data()), r.body.size());
            if (ok && (all == "{}" || all == "[]" || all.find("\"errors\"") == std::string::npos)) return {};
            std::string t = all.substr(0, 300);
            for (char& c : t)
                if (c == '\n' || c == '\r') c = ' ';
            return ": " + t;
        }
    }

    namespace
    {
        constexpr const char* kLiveHost = "://api.gameanalytics.com/";
        constexpr const char* kSandboxHost = "://sandbox-api.gameanalytics.com/";
        constexpr int kTimeoutSeconds = 30;

        class Client final : public gameanalytics::GAHttpClient
        {
        public:
            Client(std::function<bool()> sandbox, HttpLogFn log) : sandbox_(std::move(sandbox)), log_(std::move(log)) {}

            void initialize() override
            {
                std::string error;
                started_ = httpStartup(error);
                if (!started_ && log_) log_(0, "[GMGameAnalytics] HTTP client unavailable: " + error);
            }

            void cleanup() override
            {
                if (started_) httpShutdown();
                started_ = false;
            }

            Response sendRequest(std::string const& url, std::string const& auth, std::vector<uint8_t> const& payloadData,
                                 bool useGzip, void* /*userData*/) override
            {
                Response response;
                if (!started_) return response;

                std::string target = url;
                if (sandbox_ && sandbox_()) {
                    const auto at = target.find(kLiveHost);
                    if (at != std::string::npos) target.replace(at, std::char_traits<char>::length(kLiveHost), kSandboxHost);
                    target = sandboxInitPath(target);
                }

                std::vector<std::string> headers;
                // "Authorization: <base64 HMAC>". The SDK's string carries the base64 buffer's trailing NUL: cut it, or
                // WinHTTP (which reads the header block up to the first NUL) drops every header after it.
                std::string authHeader = auth.substr(0, auth.find('\0'));
                while (!authHeader.empty() && (authHeader.back() == ' ' || authHeader.back() == '\r' || authHeader.back() == '\n'))
                    authHeader.pop_back();
                headers.push_back(authHeader);
                headers.emplace_back("Content-Type: application/json");
                if (useGzip) headers.emplace_back("Content-Encoding: gzip");

                HttpResult r = httpPost(target, headers, payloadData, kTimeoutSeconds);
                response.code = r.status;
                response.packet = r.body;

                if (log_) {
                    std::string path = target;
                    const auto q = path.find('?');
                    if (q != std::string::npos) path.resize(q); // keep the game key out of the log
                    if (r.status < 0)
                        log_(1, "[GMGameAnalytics] POST " + path + " -> no response (" + r.error + ")");
                    else
                        log_(r.status >= 200 && r.status < 300 ? 2 : 1,
                             "[GMGameAnalytics] POST " + path + " -> " + std::to_string(r.status) + " (" +
                                 std::to_string(payloadData.size()) + " bytes sent, " +
                                 std::to_string(response.packet.size()) + " received)" + replyText(r));
                }
                return response;
            }

        private:
            std::function<bool()> sandbox_;
            HttpLogFn log_;
            bool started_ = false;
        };
    }

    std::unique_ptr<gameanalytics::GAHttpClient> makeHttpClient(std::function<bool()> sandbox, HttpLogFn log)
    {
        return std::make_unique<Client>(std::move(sandbox), std::move(log));
    }
}
