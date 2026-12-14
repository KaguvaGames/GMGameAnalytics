cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: the GameAnalytics SDKs.
#
#  - gameanalytics-sdk-cpp/: GameAnalytics C++ SDK 5.4.4 (MIT), https://github.com/GameAnalytics/gameanalytics-sdk-cpp
#    (include/, source/, LICENSE, CHANGELOG.md of tag v5.4.4; source/gameanalytics/Http/GAHttpCurl.* removed).
#    Desktop only (Windows, macOS, Linux). Built WITHOUT curl/OpenSSL: the extension gives the SDK its own HTTP client
#    (src/native/ga_http_*.cpp: WinHTTP on Windows, NSURLSession on macOS, the system libcurl loaded at run time on
#    Linux), so nothing else has to ship next to the extension.
#    Compiled as an OBJECT library whose objects go straight into our shared library (no separate .a/.lib).
#    Two Linux fixes of ours, marked "GMGameAnalytics patch" (put them back after an update unless the SDK has them):
#      dependencies/crossguid/guid.cpp: random ids are real version 4 UUIDs
#      gameanalytics/Platform/GALinux.cpp: connection_type is "lan" on a wired machine, not "offline"
#    To update: copy include/ and source/ of a new tag over it, delete Http/GAHttpCurl.*, change GA_CPP_SDK_VERSION
#    here and in src/native/GMGameAnalytics_native.cpp.
#  - GA-SDK-IOS/Headers: the headers of GameAnalytics iOS SDK 5.2.0 (MIT), only to compile src/ios. The library
#    itself comes from CocoaPods (pod 'GA-SDK-IOS', '5.2.0') when GameMaker builds the game.
#  - Android: no native code (the extension is Java; the SDK comes from Gradle). HTML5: GameAnalytics.js (JS SDK 5.1.0)
#    sits in the extension folder.
# =============================================================================

add_library(ext_third_party INTERFACE)
set(GA_CPP_SDK_VERSION "5.4.4")

if(ANDROID)
  return()
endif()

if(APPLE AND (CMAKE_OSX_SYSROOT MATCHES "iphone" OR CMAKE_OSX_SYSROOT MATCHES "appletv"))
  set(GA_IOS_HEADERS "${CMAKE_CURRENT_LIST_DIR}/GA-SDK-IOS/Headers")
  if(NOT EXISTS "${GA_IOS_HEADERS}/GameAnalytics.h")
    message(FATAL_ERROR "[third_party] GameAnalytics iOS headers not found. Searched: ${GA_IOS_HEADERS}/GameAnalytics.h")
  endif()
  target_include_directories(ext_third_party INTERFACE "${GA_IOS_HEADERS}")
  return()
endif()

# ----------------------------------------------------------------------------- desktop: the C++ SDK
enable_language(C)
set(GA_ROOT "${CMAKE_CURRENT_LIST_DIR}/gameanalytics-sdk-cpp")
set(GA_SRC "${GA_ROOT}/source/gameanalytics")
set(GA_DEPS "${GA_ROOT}/source/dependencies")
if(NOT EXISTS "${GA_ROOT}/include/GameAnalytics/GameAnalytics.h" OR NOT EXISTS "${GA_SRC}/GameAnalytics.cpp")
  message(FATAL_ERROR "[third_party] GameAnalytics C++ SDK not found. Searched: ${GA_ROOT}/include/GameAnalytics/GameAnalytics.h, "
                      "${GA_SRC}/GameAnalytics.cpp")
endif()

file(GLOB _GA_CORE CONFIGURE_DEPENDS "${GA_SRC}/*.cpp" "${GA_SRC}/Platform/*.cpp" "${GA_SRC}/Http/*.cpp")
set(_GA_SOURCES
    ${_GA_CORE}
    "${GA_DEPS}/crossguid/guid.cpp"
    "${GA_DEPS}/crypto/aes.cpp"
    "${GA_DEPS}/crypto/md5.cpp"
    "${GA_DEPS}/crypto/hmac_sha2.c"
    "${GA_DEPS}/crypto/sha2.c"
    "${GA_DEPS}/miniz/GA_Zip.cpp"
    "${GA_DEPS}/sqlite/sqlite3.c"
    "${GA_DEPS}/zf_log/zf_log.c")
if(WIN32)
  list(APPEND _GA_SOURCES "${GA_DEPS}/stacktrace/stacktrace/call_stack_msvc.cpp" "${GA_DEPS}/stackwalker/StackWalker.cpp")
else()
  list(APPEND _GA_SOURCES "${GA_DEPS}/stacktrace/stacktrace/call_stack_gcc.cpp")
endif()
if(APPLE)
  enable_language(OBJCXX)
  list(APPEND _GA_SOURCES "${GA_SRC}/Platform/GADeviceOSX.mm")
endif()

add_library(tp_gameanalytics OBJECT ${_GA_SOURCES})
set_target_properties(tp_gameanalytics PROPERTIES
    POSITION_INDEPENDENT_CODE ON C_VISIBILITY_PRESET hidden CXX_VISIBILITY_PRESET hidden VISIBILITY_INLINES_HIDDEN ON
    CXX_STANDARD 17 CXX_STANDARD_REQUIRED ON CXX_EXTENSIONS OFF)
target_include_directories(tp_gameanalytics PUBLIC
    "${GA_ROOT}/include" "${GA_SRC}" "${GA_DEPS}" "${GA_DEPS}/crossguid" "${GA_DEPS}/nlohmann" "${GA_DEPS}/stacktrace"
    "${GA_DEPS}/zf_log" "${GA_DEPS}/sqlite" "${GA_DEPS}/crypto" "${GA_DEPS}/miniz")
# SQLite as the SDK uses it: one connection used from the SDK's own thread
target_compile_definitions(tp_gameanalytics PRIVATE SQLITE_OMIT_LOAD_EXTENSION SQLITE_DQS=0)

if(WIN32)
  target_compile_definitions(tp_gameanalytics PRIVATE GUID_WINDOWS _CRT_SECURE_NO_WARNINGS _CRT_NONSTDC_NO_DEPRECATE
                                                      WIN32_LEAN_AND_MEAN NOMINMAX)
  # third-party code: keep its warnings out of our /W4 build
  target_compile_options(tp_gameanalytics PRIVATE /W1 /utf-8 /bigobj)
  target_link_libraries(ext_third_party INTERFACE wininet winhttp dbghelp psapi ws2_32 iphlpapi ole32 oleaut32 wbemuuid)
elseif(APPLE)
  target_compile_definitions(tp_gameanalytics PRIVATE GUID_CFUUID)
  target_compile_options(tp_gameanalytics PRIVATE -w $<$<COMPILE_LANGUAGE:OBJCXX>:-fobjc-arc>)
  target_link_libraries(ext_third_party INTERFACE "-framework CoreFoundation" "-framework Foundation"
                        "-framework CoreServices" "-framework SystemConfiguration" "-framework Metal" "-framework MetalKit")
else()
  target_compile_definitions(tp_gameanalytics PRIVATE GUID_STDLIB)
  target_compile_options(tp_gameanalytics PRIVATE -w)
  target_link_libraries(ext_third_party INTERFACE pthread dl)
endif()

# the SDK's objects go straight into our library; its include dirs are usage requirements of ext_third_party
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_gameanalytics>)
target_include_directories(ext_third_party INTERFACE "${GA_ROOT}/include" "${GA_SRC}" "${GA_DEPS}" "${GA_DEPS}/nlohmann")
target_compile_definitions(ext_third_party INTERFACE GA_CPP_SDK_VERSION="${GA_CPP_SDK_VERSION}")
