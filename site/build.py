"""Build the CV website: cv.json -> dist/

Run:  python3 site/build.py
"""

import json
import shutil
from datetime import datetime
from html import escape
from pathlib import Path

SITE = Path(__file__).resolve().parent
DIST = SITE / "dist"


def month(value):
    """2024-06 -> Jun 2024. An empty end date means the job is ongoing."""
    return datetime.strptime(value, "%Y-%m").strftime("%b %Y") if value else "Present"


def row(side, heading, org="", text="", tools=()):
    org_html = f' <span class="org">· {escape(org)}</span>' if org else ""
    text_html = f"<p>{escape(text)}</p>" if text else ""
    tools_html = f'<p class="tools">{escape(", ".join(tools))}</p>' if tools else ""
    return (
        f'<div class="row"><div class="side">{escape(side)}</div>'
        f"<div><h3>{escape(heading)}{org_html}</h3>{text_html}{tools_html}</div></div>"
    )


def dated(item, heading, org):
    side = f"{month(item['start'])} – {month(item.get('end'))}"
    return row(side, item[heading], item[org], item["description"], item.get("skills", ()))


def section(title, rows):
    return f"<section><h2>{escape(title)}</h2>{''.join(rows)}</section>"


def page(cv):
    p = cv["profile"]
    sections = [
        section("Experience", [dated(x, "role", "company") for x in cv["experiences"]]),
        section("Skills", [
            f'<div class="row"><div class="side">{escape(s["category"])}</div>'
            f'<div>{escape(", ".join(s["items"]))}</div></div>'
            for s in cv["skills"]
        ]),
        section("Projects", [
            row(x["category"], x["name"], text=x["description"]) for x in cv["projects"]
        ]),
        section("Positions of responsibility",
                [dated(x, "role", "company") for x in cv["responsibilities"]]),
        section("Education", [dated(x, "program", "school") for x in cv["education"]]),
        section("Languages", [
            f'<div class="row"><div class="side">{escape(x["name"])}</div>'
            f'<div>{escape(x["level"])}</div></div>'
            for x in cv["languages"]
        ]),
    ]
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="color-scheme" content="light dark">
<title>{escape(p["name"])} – {escape(p["title"])}</title>
<meta name="description" content="CV of {escape(p["name"])}, {escape(p["title"])} in {escape(p["location"])}.">
<link rel="stylesheet" href="/cv/style.css">
</head>
<body>
<main>
<header>
<h1>{escape(p["name"])}</h1>
<p class="title">{escape(p["title"])}</p>
<ul class="contact">
<li>{escape(p["location"])}</li>
<li><a href="mailto:{escape(p["email"])}">{escape(p["email"])}</a></li>
<li><a href="{escape(p["linkedin"])}">LinkedIn</a></li>
<li><a href="{escape(p["github"])}">GitHub</a></li>
</ul>
<p class="summary">{escape(p["summary"])}</p>
</header>
{chr(10).join(sections)}
</main>
</body>
</html>
"""


HOME = """<!DOCTYPE html>
<html lang="en">
<head><meta charset="utf-8"><title>Can Muslu</title>
<meta http-equiv="refresh" content="0; url=/cv"></head>
<body><a href="/cv">Open my CV</a></body>
</html>
"""


def main():
    cv = json.loads((SITE / "cv.json").read_text(encoding="utf-8"))
    shutil.rmtree(DIST, ignore_errors=True)
    (DIST / "cv").mkdir(parents=True)
    (DIST / "cv" / "index.html").write_text(page(cv), encoding="utf-8")
    (DIST / "index.html").write_text(HOME, encoding="utf-8")
    shutil.copy(SITE / "style.css", DIST / "cv" / "style.css")
    shutil.copy(SITE / "staticwebapp.config.json", DIST)
    print("Built site/dist")


if __name__ == "__main__":
    main()
