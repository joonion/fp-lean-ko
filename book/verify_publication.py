"""Check the deployable Verso output with the Python standard library."""

import json
from collections import defaultdict
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import quote
from xml.etree import ElementTree

BOOK = Path(__file__).resolve().parent
OUTPUT = BOOK / "_out/html-multi"
BASE = "https://fp-lean-ko.joonion.com"
UTILITY = {"/search/", "/find/", "/404.html"}


class Head(HTMLParser):
    def __init__(self, page):
        super().__init__()
        self.values = defaultdict(list)
        self.title = None
        self.source = page.read_text(encoding="utf-8").split("</head>", 1)[0]
        self.feed(self.source)
        self.close()

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "html":
            self.values["lang"].append(attrs.get("lang"))
        elif tag == "title":
            self.title = ""
        elif tag == "link" and "canonical" in attrs.get("rel", "").split():
            self.values["canonical"].append(attrs.get("href"))
        elif tag == "meta":
            key = attrs.get("name") or attrs.get("property")
            self.values[key].append(attrs.get("content"))

    def handle_data(self, data):
        if self.title is not None:
            self.title += data

    def handle_endtag(self, tag):
        if tag == "title":
            self.values["title"].append(self.title)
            self.title = None


def check(condition, message):
    if not condition:
        raise ValueError(message)


def main():
    descriptions = json.loads((BOOK / "descriptions.json").read_text(encoding="utf-8"))
    locations = set()
    titles = set()
    seen_descriptions = set()
    pages = {"/404.html": OUTPUT / "404.html"}
    for page in OUTPUT.rglob("index.html"):
        path = page.parent.relative_to(OUTPUT).as_posix()
        pages["/" if path == "." else f"/{path}/"] = page
    check(pages.keys() == descriptions.keys() | UTILITY, "Unexpected or missing pages")
    for path, page in pages.items():
        head = Head(page)
        values = head.values
        check(values["lang"] == ["ko"], f"{path}: HTML language")
        check("plausible.io/" not in head.source, f"{path}: legacy analytics")
        loader_count = head.source.count("GTM-MLPJL5VL")
        if path in UTILITY:
            check(values["robots"] == ["noindex"], f"{path}: noindex")
            check(loader_count == 0, f"{path}: utility page analytics")
            continue
        description = descriptions[path]
        url = BASE + quote(path)
        expected = {
            "canonical": url,
            "og:url": url,
            "description": description,
            "og:description": description,
            "og:locale": "ko_KR",
            "og:site_name": "Lean 함수형 프로그래밍",
        }
        for key, value in expected.items():
            check(values[key] == [value], f"{path}: {key}")
        check(not values["robots"], f"{path}: unexpected robots directive")
        check(loader_count == 1, f"{path}: GTM loader count")
        check(
            len(values["title"]) == 1 and values["og:title"] == values["title"],
            f"{path}: title",
        )
        title = values["title"][0]
        check(title.strip() and title not in titles, f"{path}: empty or repeated title")
        check(
            description.strip() and description not in seen_descriptions,
            f"{path}: empty or repeated description",
        )
        locations.add(url)
        titles.add(title)
        seen_descriptions.add(description)
    sitemap = ElementTree.parse(OUTPUT / "sitemap.xml")
    ns = {"sm": "http://www.sitemaps.org/schemas/sitemap/0.9"}
    urls = [loc.text for loc in sitemap.findall("sm:url/sm:loc", ns)]
    check(sorted(urls) == sorted(locations), "Sitemap differs from book URLs")
    robots = (OUTPUT / "robots.txt").read_text().splitlines()
    check(f"Sitemap: {BASE}/sitemap.xml" in robots, "Missing sitemap in robots.txt")
    print(f"Verified {len(locations)} book pages and {len(UTILITY)} utility pages")


if __name__ == "__main__":
    main()
