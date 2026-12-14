# Writes docs/FUNCTIONS.md (the function reference) from the extension's spec.gmidl, so the two never disagree.
#   python tools/gen_reference.py
# Run it again after every change to spec.gmidl.
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPEC = os.path.join(ROOT, "source", "GMGameAnalytics_gml", "extensions", "GMGameAnalytics", "source", "spec.gmidl")
OUT = os.path.join(ROOT, "docs", "FUNCTIONS.md")

GML_TYPES = {"int32": "Real", "real": "Real", "bool": "Bool", "string": "String", "func": "Function"}


def gml_type(t):
    return GML_TYPES.get(t.strip(), t.strip())


def main():
    lines = open(SPEC, encoding="utf-8").read().split("\n")
    out = [
        "# GMGameAnalytics function reference",
        "",
        "Generated from `spec.gmidl` by `tools/gen_reference.py`: edit the spec, not this file.",
        "Every function returns a `GameAnalyticsResult` (`Ok` = 0) unless it says otherwise;",
        "`gameanalytics_last_error()` explains the last result that was not `Ok`. Which platform supports what:",
        "[README](../README.md#platform-support).",
        "",
    ]
    comment = []
    section = None
    i = 0
    while i < len(lines):
        line = lines[i].rstrip()
        stripped = line.strip()
        # section titles: a "// ----" line, the title, another "// ----" line
        if stripped.startswith("// ---") and i + 2 < len(lines) and lines[i + 2].strip().startswith("// ---"):
            section = lines[i + 1].strip()[2:].strip()
            out += ["## " + section, ""]
            comment = []
            i += 3
            continue
        if stripped.startswith("//"):
            comment.append(stripped[2:].strip())
        elif stripped.startswith("[") or stripped == "":
            if stripped == "":
                comment = [] if section else comment
        elif stripped.startswith("enum "):
            name = stripped.split()[1]
            body = []
            i += 1
            while not lines[i].strip().startswith("}"):
                m = re.match(r"\s*(\w+)\s*=\s*(-?\d+),?\s*(?://\s*(.*))?", lines[i])
                if m:
                    body.append((m.group(1), m.group(2), m.group(3) or ""))
                i += 1
            out += ["### `" + name + "`", ""]
            if comment:
                out += [" ".join(comment), ""]
            out += ["| Member | Value | Notes |", "|---|---|---|"]
            out += ["| `{}.{}` | {} | {} |".format(name, n, v, note) for n, v, note in body]
            out.append("")
            comment = []
        elif stripped.startswith("function "):
            m = re.match(r"function\s+(\w+)\((.*)\)\s*:\s*(\w+);", stripped)
            if m:
                name, args, ret = m.groups()
                params = []
                for a in [x.strip() for x in args.split(",") if x.strip()]:
                    pn, pt = [x.strip() for x in a.split(":")]
                    params.append((pn, gml_type(pt)))
                sig = "{}({})".format(name, ", ".join(p for p, _ in params))
                out += ["### `" + sig + "`", ""]
                if comment:
                    out += [" ".join(comment), ""]
                if params:
                    out.append("Arguments: " + ", ".join("`{}` ({})".format(p, t) for p, t in params) + ".")
                out += ["Returns: " + ("`GameAnalyticsResult`" if ret == "int32" else gml_type(ret)) + ".", ""]
            comment = []
        i += 1
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out).rstrip() + "\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
