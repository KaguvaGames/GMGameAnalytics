// GMGameAnalytics: HTTPS POST with NSURLSession (macOS). Uses the system's TLS and proxy settings; nothing to ship.
#include "ga_http.h"

#import <Foundation/Foundation.h>

#include <mutex>

namespace gmga
{
    namespace
    {
        // Never destroyed: the SDK's static destructors call httpShutdown at process exit, possibly after this file's
        // statics are gone (a destroyed std::mutex throws "mutex lock failed" there).
        std::mutex& g_mutex = *new std::mutex;
        NSURLSession* g_session = nil;
    }

    bool httpStartup(std::string& error)
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        if (g_session) return true;
        NSURLSessionConfiguration* config = [NSURLSessionConfiguration ephemeralSessionConfiguration];
        config.HTTPAdditionalHeaders = @{ @"User-Agent" : @"GMGameAnalytics/1.0" };
        g_session = [NSURLSession sessionWithConfiguration:config];
        if (!g_session) {
            error = "NSURLSession could not be created";
            return false;
        }
        return true;
    }

    void httpShutdown()
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        [g_session finishTasksAndInvalidate];
        g_session = nil;
    }

    HttpResult httpPost(const std::string& url, const std::vector<std::string>& headers, const std::vector<uint8_t>& body,
                        int timeoutSeconds)
    {
        __block HttpResult result;
        NSURLSession* session;
        {
            std::lock_guard<std::mutex> lock(g_mutex);
            session = g_session;
        }
        if (!session) {
            result.error = "not started";
            return result;
        }
        @autoreleasepool {
            NSURL* nsurl = [NSURL URLWithString:[NSString stringWithUTF8String:url.c_str()]];
            if (!nsurl) {
                result.error = "bad URL";
                return result;
            }
            NSMutableURLRequest* request = [NSMutableURLRequest requestWithURL:nsurl
                                                                   cachePolicy:NSURLRequestReloadIgnoringLocalCacheData
                                                               timeoutInterval:timeoutSeconds];
            request.HTTPMethod = @"POST";
            for (const auto& line : headers) {
                const auto colon = line.find(':');
                if (colon == std::string::npos) continue;
                std::string name = line.substr(0, colon);
                std::string value = line.substr(colon + 1);
                while (!value.empty() && value.front() == ' ') value.erase(value.begin());
                [request setValue:[NSString stringWithUTF8String:value.c_str()]
                    forHTTPHeaderField:[NSString stringWithUTF8String:name.c_str()]];
            }
            request.HTTPBody = [NSData dataWithBytes:body.data() length:body.size()];

            dispatch_semaphore_t done = dispatch_semaphore_create(0);
            NSURLSessionDataTask* task =
                [session dataTaskWithRequest:request
                           completionHandler:^(NSData* data, NSURLResponse* response, NSError* error) {
                             if (error) {
                                 result.error = error.localizedDescription ? error.localizedDescription.UTF8String : "error";
                             } else {
                                 if ([response isKindOfClass:[NSHTTPURLResponse class]])
                                     result.status = static_cast<long>(((NSHTTPURLResponse*)response).statusCode);
                                 if (data.length) {
                                     const auto* p = static_cast<const uint8_t*>(data.bytes);
                                     result.body.assign(p, p + data.length);
                                 }
                             }
                             dispatch_semaphore_signal(done);
                           }];
            [task resume];
            const auto wait = dispatch_time(DISPATCH_TIME_NOW, static_cast<int64_t>(timeoutSeconds + 5) * NSEC_PER_SEC);
            if (dispatch_semaphore_wait(done, wait) != 0) {
                [task cancel];
                dispatch_semaphore_wait(done, DISPATCH_TIME_FOREVER); // the handler always runs after cancel
                result.status = -1;
                result.error = "timed out";
            }
        }
        return result;
    }
}
