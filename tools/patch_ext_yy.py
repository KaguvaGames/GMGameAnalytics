"""Fills in the parts of GMGameAnalytics.yy that extgen does not write. Run it after every extgen run.

- description, Android Maven repo + dependency, permissions, iOS CocoaPod
- the .ext file goes to every target except HTML5
- two HTML5 files: GameAnalytics.js (GameAnalytics' JS SDK) and GMGameAnalytics.js (our glue), which mirrors every
  function of the .ext, with externalName = gmga_js_<function name>.
"""
import json, sys, copy
p = sys.argv[1]
d = json.load(open(p, encoding="utf-8"))
ALL_TARGETS = 3035426181059969262   # GameMaker's "every target" mask (as in ExtensionCore.yy)
HTML5 = 32
d["description"] = "GameAnalytics for GameMaker: one GML API over GameAnalytics' C++ SDK (Windows, macOS, Linux), Android SDK, iOS SDK and JavaScript SDK (HTML5)"
d["license"] = "MIT"
d["androidPermissions"] = ["android.permission.INTERNET", "android.permission.ACCESS_NETWORK_STATE"]
d["androidcodeinjection"] = (
    "<YYAndroidTopLevelGradleAllprojectsRepositories>\n"
    "        maven { url 'https://maven.gameanalytics.com/release' }\n"
    "</YYAndroidTopLevelGradleAllprojectsRepositories>\n"
    "<YYAndroidGradleDependencies>\n"
    "    implementation 'com.gameanalytics.sdk:gameanalytics-android:7.2.2'\n"
    "</YYAndroidGradleDependencies>\n")
d["iosCocoaPods"] = "pod 'GA-SDK-IOS', '5.2.0'"
d["html5Props"] = True
ext = next(f for f in d["files"] if f["filename"] == "GMGameAnalytics.ext")
ext["copyToTargets"] = ALL_TARGETS & ~HTML5
d["files"] = [ext]

def js_file(name, functions, init="", final=""):
    return {"$GMExtensionFile": "v1", "%Name": "", "constants": [], "copyToTargets": HTML5, "filename": name,
            "final": final, "functions": functions, "init": init, "kind": 5, "name": "", "origname": "",
            "ProxyFiles": [], "resourceType": "GMExtensionFile", "resourceVersion": "2.0", "uncompress": False,
            "usesRunnerInterface": False}
funcs = []
for f in ext["functions"]:
    g = copy.deepcopy(f)
    g["externalName"] = "gmga_js_" + f["name"].lstrip("_")
    g["kind"] = 5
    funcs.append(g)
# the generated dispatcher handler (not in the function list of the .ext when extgen adds it elsewhere)
names = {f["name"] for f in funcs}
assert "__GMGameAnalytics_invocation_handler" in names, "invocation handler missing"
d["files"].append(js_file("GameAnalytics.js", []))
d["files"].append(js_file("GMGameAnalytics.js", funcs, final="gmga_js_gameanalytics_on_quit" if ext.get("final") else ""))
json.dump(d, open(p, "w", encoding="utf-8", newline="\n"), indent=2, ensure_ascii=False)
print("ok", len(funcs), "functions mirrored")
