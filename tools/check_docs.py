#!/usr/bin/env python3
# Copyright 2026 pennyMorant
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
"""Checks the kits' documentation.

- The KMP kit's API docs. In kmp/m3e-uikit's main source sets (outside the
  internal color/mcu/), every public declaration has a KDoc, every enum
  entry too, and every public function or constructor names each of its
  parameters in an `@param` (a constructor's properties may use
  `@property` instead). `override` and `actual` declarations take their
  docs from what they implement; companion objects need none. The Flutter
  kit needs nothing here: its analysis_options.yaml turns on
  `public_member_api_docs` and `comment_references`, so `flutter analyze`
  checks it.
- The guide's code. In the pages of docs/, a code block right after a
  `<!-- snippet: kmp/NAME -->`, `<!-- snippet: flutter/NAME -->` or
  `<!-- snippet: swift/NAME -->` line is the region `// [START NAME]` to
  `// [END NAME]` of a snippet file, word for word (less the region's
  common indent). The snippet files are tests:
  kmp/m3e-uikit/src/commonTest/kotlin/com/m3e/uikit/docs/,
  flutter/test/docs/ and swift/Tests/M3EUIKitTests/Docs/, so each example
  compiles and renders in CI. Every region is shown somewhere.
- The guide's pictures. The line after a `<!-- picture: NAME -->` shows what
  tools/guide_shots.py put into docs/images/ under that name, for the kits
  that have it; every component of docs/components/ has one, and every
  picture is shown somewhere.
- The table of the kits in docs/components.md. Each kit's column names every
  public component of that kit, as tools/check_examples.py finds them, and
  no `M3E` name that the kit does not have.
- Relative links in the pages of docs/ and the READMEs point at files that
  exist, and at a heading of theirs where they name one.

Run from anywhere: `python3 tools/check_docs.py`. Exits 0 when all is
documented and in step, 2 with a message for each problem otherwise.
`--fix` first rewrites the guide's code blocks from the snippet files, and
the lines that show its pictures.
"""

import re
import sys
from pathlib import Path

import check_examples

ROOT = Path(__file__).resolve().parent.parent
KMP_SRC = ROOT / "kmp/m3e-uikit/src"
KMP_MAIN_SETS = ("commonMain", "androidMain", "iosMain")
DOCS = ROOT / "docs"
SNIPPET_DIRS = {
    "kmp": (ROOT / "kmp/m3e-uikit/src/commonTest/kotlin/com/m3e/uikit/docs", ".kt", "kotlin"),
    "flutter": (ROOT / "flutter/test/docs", ".dart", "dart"),
    "swift": (ROOT / "swift/Tests/M3EUIKitTests/Docs", ".swift", "swift"),
}
READMES = (ROOT / "README.md", ROOT / "flutter/README.md", ROOT / "kmp/README.md")

# --------------------------------------------------------------------------
# KDoc

DECL_KEYWORDS = {"fun", "class", "interface", "object", "val", "var", "typealias", "constructor"}
MODIFIERS = {
    "public", "private", "internal", "protected", "open", "abstract", "sealed",
    "data", "enum", "value", "inline", "operator", "override", "suspend",
    "const", "lateinit", "expect", "actual", "annotation", "companion",
    "infix", "tailrec", "external", "inner", "fun",
}
HIDDEN = {"private", "internal", "protected", "override", "actual"}
PARAM_MODIFIERS = {"vararg", "noinline", "crossinline", "val", "var", "private",
                   "internal", "protected", "public", "override", "open"}


class Tok:
    __slots__ = ("kind", "text", "line")

    def __init__(self, kind, text, line):
        self.kind, self.text, self.line = kind, text, line

    def is_op(self, text):
        return self.kind == "op" and self.text == text

    def __repr__(self):
        return f"{self.kind}:{self.text}@{self.line}"


def _skip_string(src, i):
    """Returns the index just past the string literal that starts at i."""
    n = len(src)
    if src.startswith('"""', i):
        j = src.find('"""', i + 3)
        if j < 0:
            return n
        j += 3
        while j < n and src[j] == '"':
            j += 1
        return j
    j = i + 1
    while j < n:
        c = src[j]
        if c == "\\":
            j += 2
            continue
        if src.startswith("${", j):
            depth, j = 1, j + 2
            while j < n and depth:
                if src[j] == '"':
                    j = _skip_string(src, j)
                    continue
                if src[j] == "{":
                    depth += 1
                elif src[j] == "}":
                    depth -= 1
                j += 1
            continue
        if c == '"':
            return j + 1
        if c == "\n":
            return j
        j += 1
    return n


def tokenize(src):
    """Kotlin tokens, enough for finding declarations. KDoc is kept as a
    token; other comments, strings and numbers are not."""
    out, i, n, line = [], 0, len(src), 1
    while i < n:
        c = src[i]
        if c == "\n":
            line += 1
            i += 1
        elif c.isspace():
            i += 1
        elif src.startswith("/*", i):
            depth, j = 0, i
            while j < n:
                if src.startswith("/*", j):
                    depth, j = depth + 1, j + 2
                elif src.startswith("*/", j):
                    depth, j = depth - 1, j + 2
                    if depth == 0:
                        break
                else:
                    j += 1
            text = src[i:j]
            if text.startswith("/**") and text != "/**/":
                out.append(Tok("kdoc", text, line))
            line += text.count("\n")
            i = j
        elif src.startswith("//", i):
            j = src.find("\n", i)
            i = n if j < 0 else j
        elif c == '"':
            j = _skip_string(src, i)
            line += src.count("\n", i, j)
            out.append(Tok("str", "", line))
            i = j
        elif c == "'":
            j = i + 2 if src[i + 1] != "\\" else i + 3
            while j < n and src[j] != "'":
                j += 1
            out.append(Tok("str", "", line))
            i = j + 1
        elif c == "`":
            j = src.index("`", i + 1) + 1
            out.append(Tok("id", src[i + 1:j - 1], line))
            i = j
        elif c.isalpha() or c == "_":
            j = i
            while j < n and (src[j].isalnum() or src[j] == "_"):
                j += 1
            out.append(Tok("id", src[i:j], line))
            i = j
        elif c == "@":
            j = i + 1
            while j < n and (src[j].isalnum() or src[j] in "_.:"):
                j += 1
            out.append(Tok("ann", src[i:j], line))
            i = j
        elif c.isdigit():
            j = i
            while j < n and (src[j].isalnum() or src[j] in "._"):
                j += 1
            i = j
            out.append(Tok("num", "", line))
        elif src.startswith("->", i) or src.startswith("::", i):
            out.append(Tok("op", src[i:i + 2], line))
            i += 2
        else:
            out.append(Tok("op", c, line))
            i += 1
    return out


def _match_back(toks, j, open_, close):
    """toks[j] is `close`: returns the index of the matching `open_`."""
    depth = 0
    while j >= 0:
        if toks[j].is_op(close):
            depth += 1
        elif toks[j].is_op(open_):
            depth -= 1
            if depth == 0:
                return j
        j -= 1
    return -1


def _match_forward(toks, j, open_, close):
    depth = 0
    while j < len(toks):
        if toks[j].is_op(open_):
            depth += 1
        elif toks[j].is_op(close):
            depth -= 1
            if depth == 0:
                return j
        j += 1
    return len(toks) - 1


def _header(toks, k):
    """Walks back from the keyword at k over modifiers and annotations.
    Returns (modifiers, kdoc text or None)."""
    mods, j = set(), k - 1
    while j >= 0:
        t = toks[j]
        if t.kind == "id" and t.text in MODIFIERS:
            mods.add(t.text)
            j -= 1
        elif t.kind == "ann":
            j -= 1
        elif t.is_op(")"):
            start = _match_back(toks, j, "(", ")")
            if start > 0 and toks[start - 1].kind == "ann":
                j = start - 2
            else:
                break
        else:
            break
    kdoc = toks[j].text if j >= 0 and toks[j].kind == "kdoc" else None
    return mods, kdoc


def _params(toks, open_idx):
    """The parameters of the list that opens at toks[open_idx] `(`: a list of
    (name, is_property, inline_kdoc)."""
    close = _match_forward(toks, open_idx, "(", ")")
    params, seg, depth = [], [], 0
    for t in toks[open_idx + 1:close]:
        if t.kind == "op" and t.text in "([{<":
            depth += 1
        elif t.kind == "op" and t.text in ")]}>":
            depth -= 1
        if depth == 0 and t.is_op(","):
            params.append(seg)
            seg = []
        else:
            seg.append(t)
    params.append(seg)
    out = []
    for seg in params:
        if not seg:
            continue
        kdoc = None
        i, is_prop = 0, False
        while i < len(seg):
            t = seg[i]
            if t.kind == "kdoc":
                kdoc = t.text
            elif t.kind == "ann":
                if i + 1 < len(seg) and seg[i + 1].is_op("("):
                    depth, i = 0, i + 1
                    while i < len(seg):
                        if seg[i].is_op("("):
                            depth += 1
                        elif seg[i].is_op(")"):
                            depth -= 1
                            if depth == 0:
                                break
                        i += 1
            elif t.kind == "id" and t.text in PARAM_MODIFIERS and not (
                    i + 1 < len(seg) and seg[i + 1].is_op(":")):
                is_prop = is_prop or t.text in ("val", "var")
            elif t.kind == "id":
                out.append((t.text, is_prop, kdoc))
                break
            i += 1
    return out, close


def _names_param(kdoc, name, tags):
    return kdoc is not None and re.search(
        r"@(?:%s)\s+\[?%s\]?(?![\w])" % ("|".join(tags), re.escape(name)), kdoc) is not None


def audit_kotlin(path, rel):
    toks = tokenize(path.read_text(encoding="utf-8"))
    problems = []
    # Scopes: ("file"|"class"|"other", public, is_enum, enum_entries_open)
    stack = [["file", True, False, False]]
    paren = 0          # depth of ( and [ within the current scope
    pending_class = None  # (public, is_enum) of a class header awaiting `{`
    k = 0
    while k < len(toks):
        t = toks[k]
        scope = stack[-1]
        if t.kind == "op" and t.text in "([":
            paren += 1
        elif t.kind == "op" and t.text in ")]":
            paren -= 1
        elif t.is_op("{"):
            if pending_class is not None and paren == 0:
                stack.append(["class", pending_class[0], pending_class[1], pending_class[1]])
                pending_class = None
                k += 1
                if stack[-1][2]:
                    k = _enum_entries(toks, k, stack[-1][1], rel, problems)
                continue
            stack.append(["other", False, False, False])
        elif t.is_op("}"):
            if len(stack) > 1:
                stack.pop()
        elif (t.kind == "id" and t.text in DECL_KEYWORDS and paren == 0
              and scope[0] in ("file", "class")
              and not (k > 0 and (toks[k - 1].is_op("::") or toks[k - 1].is_op(".")))):
            kw = t.text
            if kw == "fun" and k + 1 < len(toks) and toks[k + 1].text == "interface":
                k += 1
                continue
            if kw == "constructor" and pending_class is not None:
                k += 1  # a primary constructor; its class's header handles it
                continue
            mods, kdoc = _header(toks, k)
            public = scope[1] and not (mods & HIDDEN)
            is_class = kw in ("class", "interface", "object")
            if is_class:
                pending_class = (public, "enum" in mods)
            else:
                pending_class = None
            exempt = "companion" in mods
            if public and not exempt:
                name = _decl_name(toks, k)
                where = f"{rel}:{t.line}: {kw} {name}"
                if kdoc is None:
                    problems.append(f"{where}: no KDoc")
                if kw in ("fun", "constructor") or kw == "class":
                    open_idx = _param_list(toks, k, kw)
                    if open_idx is not None:
                        params, _ = _params(toks, open_idx)
                        tags = ("param",) if kw != "class" else ("param", "property")
                        for pname, is_prop, inline in params:
                            if inline is None and not _names_param(kdoc, pname, tags):
                                tag = "@property" if is_prop else "@param"
                                problems.append(f"{where}: no {tag} {pname}")
        k += 1
    return problems


def _decl_name(toks, k):
    j = k + 1
    if j < len(toks) and toks[j].is_op("<"):
        j = _match_forward(toks, j, "<", ">") + 1
    # a receiver: `Type.name`
    while j + 2 < len(toks) and toks[j].kind == "id" and toks[j + 1].is_op("."):
        j += 2
    return toks[j].text if j < len(toks) else "?"


def _param_list(toks, k, kw):
    """The index of the `(` that opens the parameters of the declaration at k,
    or None. For a class: its primary constructor's, unless private."""
    j = k + 1
    if kw == "constructor":
        return j if j < len(toks) and toks[j].is_op("(") else None
    if j < len(toks) and toks[j].is_op("<"):
        j = _match_forward(toks, j, "<", ">") + 1
    while j + 2 < len(toks) and toks[j].kind == "id" and toks[j + 1].is_op("."):
        j += 2
    j += 1  # the name
    if j < len(toks) and toks[j].is_op("<"):
        j = _match_forward(toks, j, "<", ">") + 1
    if kw == "class":
        start = j
        while j < len(toks) and (toks[j].kind == "ann" or (
                toks[j].kind == "id" and toks[j].text in MODIFIERS | {"constructor"})):
            j += 1
        hidden = any(toks[x].kind == "id" and toks[x].text in HIDDEN for x in range(start, j))
        if hidden:
            return None
    return j if j < len(toks) and toks[j].is_op("(") else None


def _enum_entries(toks, k, public, rel, problems):
    """Checks the entries of an enum body that starts at k; returns the index
    of the `;` or `}` that ends them (left for the caller to process)."""
    expect_entry = True
    while k < len(toks):
        t = toks[k]
        if t.is_op(";") or t.is_op("}"):
            return k
        if t.is_op("("):
            k = _match_forward(toks, k, "(", ")")
        elif t.is_op("{"):
            k = _match_forward(toks, k, "{", "}")
        elif t.is_op(","):
            expect_entry = True
        elif t.kind == "id" and expect_entry:
            expect_entry = False
            if public:
                _, kdoc = _header(toks, k)
                if kdoc is None:
                    problems.append(f"{rel}:{t.line}: enum entry {t.text}: no KDoc")
        k += 1
    return k


def check_kdoc():
    problems = []
    for name in KMP_MAIN_SETS:
        for path in sorted((KMP_SRC / name).rglob("*.kt")):
            rel = path.relative_to(ROOT).as_posix()
            if "/color/mcu/" in rel:
                continue
            problems += audit_kotlin(path, rel)
    return problems


# --------------------------------------------------------------------------
# Snippets

START = re.compile(r"^\s*// \[START ([\w-]+)\]\s*$")
END = re.compile(r"^\s*// \[END ([\w-]+)\]\s*$")
MARKER = re.compile(r"^<!-- snippet: (%s)/([\w-]+) -->$" % "|".join(SNIPPET_DIRS))


def _dedent(lines):
    indents = [len(l) - len(l.lstrip()) for l in lines if l.strip()]
    cut = min(indents) if indents else 0
    return [l[cut:] if l.strip() else "" for l in lines]


def read_regions(problems):
    regions = {}
    for kit, (folder, ext, _) in SNIPPET_DIRS.items():
        for path in sorted(folder.glob(f"*{ext}")):
            rel = path.relative_to(ROOT).as_posix()
            open_ = {}
            for n, line in enumerate(path.read_text(encoding="utf-8").split("\n"), 1):
                if m := START.match(line):
                    open_[m.group(1)] = (n, [])
                    continue
                if m := END.match(line):
                    name = m.group(1)
                    if name not in open_:
                        problems.append(f"{rel}:{n}: [END {name}] without [START {name}]")
                        continue
                    start, body = open_.pop(name)
                    key = (kit, name)
                    if key in regions:
                        problems.append(f"{rel}:{start}: region {kit}/{name} is defined twice")
                    regions[key] = ("\n".join(_dedent(body)).strip("\n"), f"{rel}:{start}")
                    continue
                for _, body in open_.values():
                    if not START.match(line) and not END.match(line):
                        body.append(line)
            for name, (start, _) in open_.items():
                problems.append(f"{rel}:{start}: [START {name}] without [END {name}]")
    return regions


def check_snippets(fix):
    problems = []
    regions = read_regions(problems)
    used = set()
    for doc in sorted(DOCS.rglob("*.md")):
        rel = doc.relative_to(ROOT).as_posix()
        lines = doc.read_text(encoding="utf-8").split("\n")
        out, i, changed = [], 0, False
        while i < len(lines):
            line = lines[i]
            out.append(line)
            m = MARKER.match(line)
            i += 1
            if not m:
                continue
            key = (m.group(1), m.group(2))
            lang = SNIPPET_DIRS[key[0]][2]
            if i >= len(lines) or lines[i] != f"```{lang}":
                problems.append(f"{rel}:{i}: snippet {key[0]}/{key[1]}: the next line must be ```{lang}")
                continue
            end = i + 1
            while end < len(lines) and lines[end] != "```":
                end += 1
            shown = "\n".join(lines[i + 1:end])
            used.add(key)
            if key not in regions:
                problems.append(f"{rel}:{i}: snippet {key[0]}/{key[1]}: no such region")
                out += lines[i:end + 1]
            elif shown != regions[key][0]:
                if fix:
                    out += [lines[i]] + regions[key][0].split("\n") + ["```"]
                    changed = True
                else:
                    problems.append(
                        f"{rel}:{i}: snippet {key[0]}/{key[1]} differs from {regions[key][1]} "
                        "(python3 tools/check_docs.py --fix copies it over)")
                    out += lines[i:end + 1]
            else:
                out += lines[i:end + 1]
            i = end + 1
        if changed:
            doc.write_text("\n".join(out), encoding="utf-8")
    for key, (_, where) in sorted(regions.items()):
        if key not in used:
            problems.append(f"{where}: region {key[0]}/{key[1]} is shown in no page of docs/")
    return problems


# --------------------------------------------------------------------------
# Pictures

PICTURE = re.compile(r"^<!-- picture: (\w+) -->$")
IMAGES = DOCS / "images"
LOOKS = (("material", "Flutter and Compose"), ("ios", "SwiftUI"))
# A section that has nothing of its own to see.
UNSEEN = {"Tab stack", "Snack bar host", "Staggered entrance"}


def picture_html(name, title, doc):
    """The line that shows picture `name`, or None without its files."""
    up = "../" * len(doc.relative_to(DOCS).parent.parts)
    cells = []
    for look, kits in LOOKS:
        if not (IMAGES / f"{name}-{look}-light.webp").exists():
            continue
        path = f"{up}images/{name}-{look}"
        cells.append(
            f'<td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="{path}-dark.webp">'
            f'<img src="{path}-light.webp" width="360" alt="{title}, {kits}"></picture><br><sub>{kits}</sub></td>')
    return f"<table><tr>{''.join(cells)}</tr></table>" if cells else None


def check_pictures(fix):
    problems, used = [], set()
    for doc in sorted(DOCS.rglob("*.md")):
        rel = doc.relative_to(ROOT).as_posix()
        lines = doc.read_text(encoding="utf-8").split("\n")
        out, in_code, section, seen, changed, i = [], False, None, True, False, 0
        level = "## " if doc.parent.name == "components" else None

        def close(n):
            if section and not seen and section not in UNSEEN:
                problems.append(f"{rel}:{n}: {section} has no `<!-- picture: NAME -->`")

        while i < len(lines):
            line = lines[i]
            i += 1
            out.append(line)
            if line.startswith("```"):
                in_code = not in_code
            if in_code:
                continue
            if level and line.startswith(level):
                close(i)
                section, seen = line[len(level):], False
            m = PICTURE.match(line)
            if not m:
                continue
            seen = True
            used.add(m.group(1))
            title = section or next(l[2:] for l in lines if l.startswith("# "))
            html = picture_html(m.group(1), title, doc)
            if html is None:
                problems.append(f"{rel}:{i}: picture {m.group(1)} is not in docs/images/ (tools/guide_shots.py)")
                continue
            shown = lines[i] if i < len(lines) else ""
            if shown != html:
                if fix:
                    out.append(html)
                    changed = True
                    i += shown.startswith("<table>")
                else:
                    problems.append(f"{rel}:{i}: picture {m.group(1)}: python3 tools/check_docs.py --fix writes its line")
        close(len(lines))
        if changed:
            doc.write_text("\n".join(out), encoding="utf-8")
    for image in sorted(IMAGES.glob("*.webp")):
        name, look, scheme = image.stem.split("-")
        if name not in used:
            problems.append(f"docs/images/{image.name} is shown in no page of docs/")
        other = {"light": "dark", "dark": "light"}[scheme]
        if not (IMAGES / f"{name}-{look}-{other}.webp").exists():
            problems.append(f"docs/images/{image.name} has no {other} counterpart")
    return problems


# --------------------------------------------------------------------------
# The table of the kits

# Components the table leaves out: no component to look for, or part of one.
NOT_IN_TABLE = {
    "KMP": {"M3ETheme"},
    "Flutter": {
        "M3ELegacyMaterialBridge",
        # Parts of the component whose name they start with.
        "M3EAppBarOverflowIndicator", "M3EDropdownMenuItem", "M3EDropdownMenuLabel", "M3EFabMenuItem",
        "M3EFloatingToolbarFab", "M3EFloatingToolbarVerticalNestedScroll", "M3EShortNavigationBarItem",
        "M3ESplitButtonLeadingButton", "M3ESplitButtonTrailingButton", "M3ESplitButtonTrailingIcon",
        "M3EWideNavigationRailItem",
    },
    "SwiftUI": {"m3eTheme"},
    "NSH": {"M3EIcon", "M3EText"},
}
# The table's columns in order: how to list the kit's components, and where
# everything else it declares is.
COLUMNS = {
    "KMP": (check_examples.kmp, ("kmp/m3e-uikit/src/commonMain", ".kt")),
    "Flutter": (check_examples.flutter, ("flutter/api", ".api")),
    "SwiftUI": (check_examples.swiftui, ("swift/Sources", ".swift")),
    "NSH": (check_examples.nsh, ("nsh/src", ".ts", ".tsx")),
}


def check_table():
    page = "docs/components.md"
    lines = (ROOT / page).read_text(encoding="utf-8").split("\n")
    rows = [line.strip("| ").split(" | ") for line in lines if line.startswith("| ")][1:]
    problems = [f"{page}: the row {row[0]} has {len(row)} cells, not 5" for row in rows if len(row) != 5]
    if problems or len(rows) < 40:
        return problems or [f"{page}: found only {len(rows)} rows of the table of the kits"]
    for column, (kit, (read, source)) in enumerate(COLUMNS.items(), 1):
        components, _ = read()
        named = set(re.findall(r"\b(?:M3E|m3e|showM3E)\w+", " ".join(row[column] for row in rows)))
        source = check_examples.text(*source)
        declared = {name for name in named if re.search(rf"\b(?:class|enum|object|struct) {name}\b|\b{name}[(<]", source)}
        for name in sorted(components - named - NOT_IN_TABLE[kit]):
            problems.append(f"{page}: the table does not name {kit}'s {name}")
        for name in sorted(named - components - declared):
            problems.append(f"{page}: the table names {name}, which {kit} does not have")
        for name in sorted(NOT_IN_TABLE[kit] - components):
            problems.append(f"tools/check_docs.py: NOT_IN_TABLE lists {name}, which {kit} does not have")
    return problems


# --------------------------------------------------------------------------
# Links

LINK = re.compile(r"\]\(([^)\s]+)\)")


def anchors(path):
    """The anchors GitHub gives a page's headings."""
    found, in_code = set(), False
    for line in path.read_text(encoding="utf-8").split("\n"):
        if line.startswith("```"):
            in_code = not in_code
        elif not in_code and (m := re.match(r"#+ (.*)", line)):
            found.add(re.sub(r"[^\w\- ]", "", m.group(1).strip().lower()).replace(" ", "-"))
    return found


def check_links():
    problems = []
    for doc in sorted(DOCS.rglob("*.md")) + [p for p in READMES if p.exists()]:
        rel = doc.relative_to(ROOT).as_posix()
        in_code = False
        for n, line in enumerate(doc.read_text(encoding="utf-8").split("\n"), 1):
            if line.startswith("```"):
                in_code = not in_code
            if in_code:
                continue
            for target in LINK.findall(line):
                if re.match(r"[a-z]+:", target):
                    continue
                file, _, anchor = target.partition("#")
                path = (doc.parent / file).resolve() if file else doc
                if not path.exists():
                    problems.append(f"{rel}:{n}: link to {target}: no such file")
                elif anchor and path.suffix == ".md" and anchor not in anchors(path):
                    problems.append(f"{rel}:{n}: link to {target}: no such heading")
    return problems


def main(argv):
    fix = "--fix" in argv
    problems = check_kdoc() + check_snippets(fix) + check_pictures(fix) + check_table() + check_links()
    for p in problems:
        print(p)
    if problems:
        print(f"{len(problems)} documentation problem(s)", file=sys.stderr)
        return 2
    print("docs OK: KMP KDoc complete, guide snippets match their sources, pictures are there, the table of the kits is complete, links resolve")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
