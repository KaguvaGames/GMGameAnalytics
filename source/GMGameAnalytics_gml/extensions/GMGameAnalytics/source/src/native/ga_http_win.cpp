// GMGameAnalytics: HTTPS POST with WinHTTP (Windows). Uses the system's TLS and proxy settings; nothing to ship.
#ifdef _WIN32

#include "ga_http.h"

#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <winhttp.h>

#include <mutex>

namespace gmga
{
    namespace
    {
        // Never destroyed: the SDK's static destructors call httpShutdown at process exit, possibly after this file's
        // statics are gone (a destroyed std::mutex throws "mutex lock failed" there).
        std::mutex& g_mutex = *new std::mutex;
        HINTERNET g_session = nullptr;

        std::wstring widen(const std::string& s)
        {
            if (s.empty()) return {};
            const int n = MultiByteToWideChar(CP_UTF8, 0, s.data(), static_cast<int>(s.size()), nullptr, 0);
            std::wstring w(static_cast<size_t>(n), L'\0');
            MultiByteToWideChar(CP_UTF8, 0, s.data(), static_cast<int>(s.size()), w.data(), n);
            return w;
        }

        std::string lastErrorText(const char* what)
        {
            return std::string(what) + " failed, error " + std::to_string(GetLastError());
        }

        struct Handle
        {
            HINTERNET h = nullptr;
            ~Handle()
            {
                if (h) WinHttpCloseHandle(h);
            }
        };
    }

    bool httpStartup(std::string& error)
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        if (g_session) return true;
        g_session = WinHttpOpen(L"GMGameAnalytics/1.0", WINHTTP_ACCESS_TYPE_AUTOMATIC_PROXY, WINHTTP_NO_PROXY_NAME,
                                WINHTTP_NO_PROXY_BYPASS, 0);
        if (!g_session) // WINHTTP_ACCESS_TYPE_AUTOMATIC_PROXY needs Windows 8.1
            g_session = WinHttpOpen(L"GMGameAnalytics/1.0", WINHTTP_ACCESS_TYPE_DEFAULT_PROXY, WINHTTP_NO_PROXY_NAME,
                                    WINHTTP_NO_PROXY_BYPASS, 0);
        if (!g_session) {
            error = lastErrorText("WinHttpOpen");
            return false;
        }
        return true;
    }

    void httpShutdown()
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        if (g_session) WinHttpCloseHandle(g_session);
        g_session = nullptr;
    }

    HttpResult httpPost(const std::string& url, const std::vector<std::string>& headers, const std::vector<uint8_t>& body,
                        int timeoutSeconds)
    {
        HttpResult result;
        HINTERNET session;
        {
            std::lock_guard<std::mutex> lock(g_mutex);
            session = g_session;
        }
        if (!session) {
            result.error = "not started";
            return result;
        }

        const std::wstring wurl = widen(url);
        URL_COMPONENTS parts{};
        parts.dwStructSize = sizeof(parts);
        wchar_t host[256] = {};
        wchar_t path[2048] = {};
        parts.lpszHostName = host;
        parts.dwHostNameLength = static_cast<DWORD>(std::size(host));
        parts.lpszUrlPath = path;
        parts.dwUrlPathLength = static_cast<DWORD>(std::size(path));
        wchar_t extra[2048] = {};
        parts.lpszExtraInfo = extra;
        parts.dwExtraInfoLength = static_cast<DWORD>(std::size(extra));
        if (!WinHttpCrackUrl(wurl.c_str(), 0, 0, &parts)) {
            result.error = lastErrorText("WinHttpCrackUrl");
            return result;
        }
        const bool secure = parts.nScheme == INTERNET_SCHEME_HTTPS;

        const int ms = timeoutSeconds * 1000;
        Handle connect{WinHttpConnect(session, host, parts.nPort, 0)};
        if (!connect.h) {
            result.error = lastErrorText("WinHttpConnect");
            return result;
        }
        std::wstring object = std::wstring(path) + extra;
        Handle request{WinHttpOpenRequest(connect.h, L"POST", object.c_str(), nullptr, WINHTTP_NO_REFERER,
                                          WINHTTP_DEFAULT_ACCEPT_TYPES, secure ? WINHTTP_FLAG_SECURE : 0)};
        if (!request.h) {
            result.error = lastErrorText("WinHttpOpenRequest");
            return result;
        }
        WinHttpSetTimeouts(request.h, ms, ms, ms, ms);

        std::wstring headerBlock;
        for (const auto& h : headers) headerBlock += widen(h) + L"\r\n";

        if (!WinHttpSendRequest(request.h, headerBlock.c_str(), static_cast<DWORD>(-1L),
                                body.empty() ? WINHTTP_NO_REQUEST_DATA : const_cast<uint8_t*>(body.data()),
                                static_cast<DWORD>(body.size()), static_cast<DWORD>(body.size()), 0)) {
            result.error = lastErrorText("WinHttpSendRequest");
            return result;
        }
        if (!WinHttpReceiveResponse(request.h, nullptr)) {
            result.error = lastErrorText("WinHttpReceiveResponse");
            return result;
        }

        DWORD status = 0;
        DWORD size = sizeof(status);
        if (!WinHttpQueryHeaders(request.h, WINHTTP_QUERY_STATUS_CODE | WINHTTP_QUERY_FLAG_NUMBER,
                                 WINHTTP_HEADER_NAME_BY_INDEX, &status, &size, WINHTTP_NO_HEADER_INDEX)) {
            result.error = lastErrorText("WinHttpQueryHeaders");
            return result;
        }

        for (int guard = 0; guard < 16384; ++guard) { // at most 16384 chunks (the server's answers are tiny)
            DWORD available = 0;
            if (!WinHttpQueryDataAvailable(request.h, &available) || available == 0) break;
            const size_t at = result.body.size();
            result.body.resize(at + available);
            DWORD read = 0;
            if (!WinHttpReadData(request.h, result.body.data() + at, available, &read)) {
                result.body.resize(at);
                break;
            }
            result.body.resize(at + read);
            if (read == 0) break;
        }
        result.status = static_cast<long>(status);
        return result;
    }
}

#endif // _WIN32
