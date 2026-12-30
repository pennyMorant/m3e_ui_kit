"""For mkdocs.yml, what the site shows otherwise than GitHub does:

- A page's links to files outside docs/, such as a kit's README, go to the
  repository on GitHub, as the site has only docs/.
- Each example says which kit it is for, over its code.
"""

import posixpath
import re

LINK = re.compile(r"\]\((\.\./[^)\s]+)\)")

SNIPPET = re.compile(r"^(<!-- snippet: (kmp|flutter|swift)/\w+ -->\n```\w+)$", re.MULTILINE)
KITS = {"kmp": "Compose", "flutter": "Flutter", "swift": "SwiftUI"}


def on_page_markdown(markdown, page, config, files):
    folder = posixpath.dirname("docs/" + page.file.src_uri)

    def link(match):
        path = posixpath.normpath(posixpath.join(folder, match.group(1)))
        if path.startswith("docs/"):
            return match.group(0)
        return f"]({config.repo_url}/blob/main/{path})"

    markdown = SNIPPET.sub(lambda m: f'{m.group(1)} title="{KITS[m.group(2)]}"', markdown)
    return LINK.sub(link, markdown)
