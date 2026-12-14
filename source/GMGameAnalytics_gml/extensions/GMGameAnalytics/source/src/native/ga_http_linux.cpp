// GMGameAnalytics: HTTPS POST on Linux through the system's libcurl (libcurl.so.4), loaded at run time.
// Every desktop Linux distribution (and the Steam runtime) has it; nothing is linked at build time, so the extension
// still loads without it (then GameAnalytics only stores events and gameanalytics_set_log_callback says why).
#if defined(__linux__) && !defined(__ANDROID__)

#include "ga_http.h"

#include <dlfcn.h>
#include <pthread.h>
#include <signal.h>
#include <time.h>

#include <mutex>

namespace gmga
{
    namespace
    {
        // The few libcurl declarations used (stable ABI since libcurl 7.x)
        using CURL = void;
        struct curl_slist;
        using CURLcode = int;
        using CURLoption = int;
        using CURLINFO = int;
        constexpr CURLoption CURLOPT_URL = 10002;
        constexpr CURLoption CURLOPT_POST = 47;
        constexpr CURLoption CURLOPT_POSTFIELDS = 10015;
        constexpr CURLoption CURLOPT_POSTFIELDSIZE = 60;
        constexpr CURLoption CURLOPT_HTTPHEADER = 10023;
        constexpr CURLoption CURLOPT_WRITEFUNCTION = 20011;
        constexpr CURLoption CURLOPT_WRITEDATA = 10001;
        constexpr CURLoption CURLOPT_TIMEOUT = 13;
        constexpr CURLoption CURLOPT_CONNECTTIMEOUT = 78;
        constexpr CURLoption CURLOPT_NOSIGNAL = 99;
        constexpr CURLoption CURLOPT_USERAGENT = 10018;
        constexpr CURLINFO CURLINFO_RESPONSE_CODE = 0x200000 + 2;
        constexpr long CURL_GLOBAL_DEFAULT = 3;

        struct Api
        {
            void* lib = nullptr;
            CURLcode (*global_init)(long) = nullptr;
            void (*global_cleanup)() = nullptr;
            CURL* (*easy_init)() = nullptr;
            CURLcode (*easy_setopt)(CURL*, CURLoption, ...) = nullptr;
            CURLcode (*easy_perform)(CURL*) = nullptr;
            CURLcode (*easy_getinfo)(CURL*, CURLINFO, ...) = nullptr;
            void (*easy_cleanup)(CURL*) = nullptr;
            const char* (*easy_strerror)(CURLcode) = nullptr;
            curl_slist* (*slist_append)(curl_slist*, const char*) = nullptr;
            void (*slist_free_all)(curl_slist*) = nullptr;
        };

        // Never destroyed: the SDK's static destructors call httpShutdown at process exit, possibly after this file's
        // statics are gone (a destroyed std::mutex throws "mutex lock failed" there).
        std::mutex& g_mutex = *new std::mutex;
        Api g_api;

        template <class T> bool load(T& fn, const char* name)
        {
            fn = reinterpret_cast<T>(dlsym(g_api.lib, name));
            return fn != nullptr;
        }

        size_t onWrite(char* data, size_t size, size_t count, void* user)
        {
            auto* body = static_cast<std::vector<uint8_t>*>(user);
            body->insert(body->end(), data, data + size * count);
            return size * count;
        }

        // Writing to a connection the server has closed raises SIGPIPE, which would end the game. libcurl only guards
        // against it without CURLOPT_NOSIGNAL (and that way isn't thread-safe), so it is blocked on this thread while a
        // request runs, and one raised meanwhile is taken off the queue.
        class SigPipeBlock
        {
        public:
            SigPipeBlock()
            {
                sigset_t pending;
                sigemptyset(&pending);
                sigpending(&pending);
                wasPending_ = sigismember(&pending, SIGPIPE) == 1;
                sigemptyset(&set_);
                sigaddset(&set_, SIGPIPE);
                blocked_ = pthread_sigmask(SIG_BLOCK, &set_, &old_) == 0;
            }
            ~SigPipeBlock()
            {
                if (!blocked_) return;
                if (!wasPending_) {
                    const timespec now = {0, 0};
                    sigtimedwait(&set_, nullptr, &now);
                }
                pthread_sigmask(SIG_SETMASK, &old_, nullptr);
            }
            SigPipeBlock(const SigPipeBlock&) = delete;
            SigPipeBlock& operator=(const SigPipeBlock&) = delete;

        private:
            sigset_t set_;
            sigset_t old_;
            bool wasPending_ = false;
            bool blocked_ = false;
        };
    }

    bool httpStartup(std::string& error)
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        if (g_api.lib) return true;
        for (const char* name : {"libcurl.so.4", "libcurl-gnutls.so.4", "libcurl-nss.so.4", "libcurl.so"}) {
            g_api.lib = dlopen(name, RTLD_NOW | RTLD_LOCAL);
            if (g_api.lib) break;
        }
        if (!g_api.lib) {
            error = "libcurl.so.4 not found (install the libcurl4 package)";
            return false;
        }
        const bool ok = load(g_api.global_init, "curl_global_init") && load(g_api.global_cleanup, "curl_global_cleanup") &&
                        load(g_api.easy_init, "curl_easy_init") && load(g_api.easy_setopt, "curl_easy_setopt") &&
                        load(g_api.easy_perform, "curl_easy_perform") && load(g_api.easy_getinfo, "curl_easy_getinfo") &&
                        load(g_api.easy_cleanup, "curl_easy_cleanup") && load(g_api.easy_strerror, "curl_easy_strerror") &&
                        load(g_api.slist_append, "curl_slist_append") && load(g_api.slist_free_all, "curl_slist_free_all");
        if (!ok) {
            error = "libcurl is missing functions";
            dlclose(g_api.lib);
            g_api = Api{};
            return false;
        }
        g_api.global_init(CURL_GLOBAL_DEFAULT);
        return true;
    }

    void httpShutdown()
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        if (!g_api.lib) return;
        g_api.global_cleanup();
        // libcurl stays loaded: its TLS library may have registered atexit handlers
    }

    HttpResult httpPost(const std::string& url, const std::vector<std::string>& headers, const std::vector<uint8_t>& body,
                        int timeoutSeconds)
    {
        HttpResult result;
        Api api;
        {
            std::lock_guard<std::mutex> lock(g_mutex);
            api = g_api;
        }
        if (!api.lib) {
            result.error = "libcurl not loaded";
            return result;
        }
        const SigPipeBlock noSigPipe; // until after easy_cleanup, which can also write (TLS close)
        CURL* curl = api.easy_init();
        if (!curl) {
            result.error = "curl_easy_init failed";
            return result;
        }
        curl_slist* list = nullptr;
        for (const auto& h : headers) list = api.slist_append(list, h.c_str());

        api.easy_setopt(curl, CURLOPT_URL, url.c_str());
        api.easy_setopt(curl, CURLOPT_POST, 1L);
        api.easy_setopt(curl, CURLOPT_POSTFIELDS, body.data());
        api.easy_setopt(curl, CURLOPT_POSTFIELDSIZE, static_cast<long>(body.size()));
        api.easy_setopt(curl, CURLOPT_HTTPHEADER, list);
        api.easy_setopt(curl, CURLOPT_WRITEFUNCTION, &onWrite);
        api.easy_setopt(curl, CURLOPT_WRITEDATA, &result.body);
        api.easy_setopt(curl, CURLOPT_TIMEOUT, static_cast<long>(timeoutSeconds));
        api.easy_setopt(curl, CURLOPT_CONNECTTIMEOUT, static_cast<long>(timeoutSeconds));
        api.easy_setopt(curl, CURLOPT_NOSIGNAL, 1L);
        api.easy_setopt(curl, CURLOPT_USERAGENT, "GMGameAnalytics/1.0");

        const CURLcode rc = api.easy_perform(curl);
        if (rc != 0) {
            result.error = api.easy_strerror(rc);
            result.body.clear();
        } else {
            long status = 0;
            api.easy_getinfo(curl, CURLINFO_RESPONSE_CODE, &status);
            result.status = status;
        }
        api.slist_free_all(list);
        api.easy_cleanup(curl);
        return result;
    }
}

#endif
