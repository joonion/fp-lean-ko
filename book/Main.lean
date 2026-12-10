import VersoManual
import VersoServe.Static
import FPLean

open Verso.Genre Manual
open Verso Code External

private def analytics := html%{
  <script id="book-analytics">{.raw r#"
    if (location.hostname === "fp-lean-ko.joonion.com") {
      window.dataLayer = window.dataLayer || [];
      window.dataLayer.push({"gtm.start": Date.now(), event: "gtm.js"});
      const tag = document.createElement("script");
      tag.async = true;
      tag.src = "https://www.googletagmanager.com/gtm.js?id=GTM-MLPJL5VL";
      document.head.appendChild(tag);
    }
  "#}</script>
}

private def naverVerificationFile := "naver46a4b05ced11c23ee03dbdb69ce6f50f.html"

def config : RenderConfig where
  emitTeX := false
  emitHtmlSingle := .no
  emitHtmlMulti := .immediately
  htmlDepth := 2
  extraFiles := [("static", "static"), (naverVerificationFile, naverVerificationFile)]
  extraCss := [
    r#"main .titlepage .authors > .author { display: block; }
       main .titlepage .authors > .author::after { content: none; }"#
  ]
  extraHead := #[html%{
    <link rel="stylesheet" href="static/theme.css"/>
    <link rel="stylesheet" href="static/typography.css"/>
  }]
  logo := some "/static/lean_logo.svg"
  sourceLink := some "https://github.com/joonion/fp-lean-ko/tree/korean"
  issueLink := some "https://github.com/joonion/fp-lean-ko/issues"

/--
A script for redirecting a page to its canonical URL.

The Web host rewrites URLs to recover from 404s, so a URL like `monads.html` matches
`Monads/index.html` on disk and that content is served, which breaks relative URLs. This script
sends such a rewritten URL to the page's canonical address.

`canonical` is the page's path relative to the root of the generated site, ending in a slash. A URL
whose final segments reach the page by another route is rewritten to `canonical`: it may name the
page as a file ending in `.html` or `/index.html`, spell those segments in another case, or omit the
trailing slash. Any other URL is left alone.
-/
private def canonicalRedirectScript (canonical : String) : String :=
r#"<script>
(function () {
  const canonical = "# ++ canonical.quote ++ r#";
  const loc = window.location;
  const path = loc.pathname;

  // Normalize the path by which the page was accessed to the directory form
  // that canonical URLs use
  let dir = path;
  if (dir.endsWith("/index.html")) {
    dir = dir.slice(0, -"index.html".length);
  } else if (dir.endsWith(".html")) {
    dir = dir.slice(0, -".html".length) + "/";
  } else if (!dir.endsWith("/")) {
    dir = dir + "/";
  }

  // The prefix depends on where the site is served from, so compare only the
  // final segments, modulo case. Leave any other URL as it is.
  if (dir.slice(-canonical.length).toLowerCase() !== canonical.toLowerCase()) return;

  // The final segments did match, so redirect to the correct location,
  // taking into account that we might be served from a different root.
  const target = dir.slice(0, -canonical.length) + canonical;
  if (target !== path) {
    loc.replace(target + loc.search + loc.hash);
  }
})();
</script>"#

private def siteUrl := "https://fp-lean-ko.joonion.com/"

/--
Adds canonical metadata and the existing path redirect during the multi-page build.

A host that serves a page from a URL other than the one it was generated for leaves the page's
`base` element pointing at the wrong directory, so its stylesheets, scripts, and links resolve
against the wrong prefix. The script goes first in the `head`, ahead of those references.

The page's own path is the part that varies, so each page gets its own copy of the script.
-/
private partial def addPageMetadata (descriptions : Lean.Json)
    (dir : System.FilePath) (path url parentTitle : String) : IO (List String) := do
  let page := dir / "index.html"
  let mut sitemapUrls := []
  let mut childParent := parentTitle
  if ← page.pathExists then
    let html ← IO.FS.readFile page
    let [head, body] := html.splitOn "</head>"
      | throw <| IO.userError s!"Missing or ambiguous head in {page}"
    let [before, rest] := head.splitOn "<title>"
      | throw <| IO.userError s!"Missing or ambiguous title in {page}"
    let [shortTitle, afterTitle] := rest.splitOn "</title>"
      | throw <| IO.userError s!"Malformed title in {page}"
    -- Verso has already escaped this title for HTML text. Keep entities intact.
    let shortTitle := " ".intercalate ((shortTitle.splitOn " ").filter (!·.isEmpty))
    let title := if parentTitle.isEmpty then shortTitle else shortTitle ++ " | " ++ parentTitle
    childParent := title
    let redirect := if path.isEmpty then "" else canonicalRedirectScript path
    let mut metadata := s!"<link rel=\"canonical\" href=\"{url}\"><meta property=\"og:url\" content=\"{url}\">"
    if path == "find/" || path == "search/" then
      metadata := metadata ++ "<meta name=\"robots\" content=\"noindex\">"
    else
      sitemapUrls := [url]
      -- Custom preview depths may split sections that have no publication description.
      if let .ok desc := descriptions.getObjValAs? String ("/" ++ path) then
        let tags := html%{
          <meta name="description" content={desc}/>
          <meta property="og:description" content={desc}/>
          <meta property="og:locale" content="ko_KR"/>
          <meta property="og:site_name" content="Lean 함수형 프로그래밍"/>
        }
        metadata := metadata ++ tags.render
      let attrTitle := title.replace "\"" "&quot;"
      metadata := metadata ++ s!"<meta property=\"og:title\" content=\"{attrTitle}\">"
    -- Keep the encoding declaration inside the first 1024 bytes, before inline scripts.
    let charset := "<meta charset=\"utf-8\"/>"
    let before := (before.replace charset "").replace "<html><head>"
      ("<html lang=\"ko\"><head>" ++ charset ++ redirect ++ metadata)
    let tracking := if sitemapUrls.isEmpty then "" else analytics.render
    IO.FS.writeFile page (before ++ "<title>" ++ title ++ "</title>" ++ afterTitle ++ tracking ++ "</head>" ++ body)
  for entry in ← dir.readDir do
    if ← entry.path.isDir then
      let childPath := path ++ entry.fileName ++ "/"
      let childUrl := url ++ VersoServe.percentEncode entry.fileName ++ "/"
      sitemapUrls := (← addPageMetadata descriptions entry.path childPath childUrl childParent) ++ sitemapUrls
  return sitemapUrls

open Verso.Genre.Manual in
private def publishMetadata : ExtraStep := fun mode config _ _ =>
  match mode with
  | .multi => do
    let output := config.destination / "html-multi"
    let descriptions ← IO.ofExcept (Lean.Json.parse (include_str "descriptions.json"))
    let urls ← addPageMetadata descriptions output "" siteUrl ""
    let entries := urls.mergeSort (· ≤ ·) |>.map fun url => s!"  <url><loc>{url}</loc></url>"
    IO.FS.writeFile (output / "sitemap.xml") <|
      "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" ++
      "<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">\n" ++
      String.intercalate "\n" entries ++ "\n</urlset>\n"
    IO.FS.writeFile (output / "robots.txt") s!"User-agent: *\nAllow: /\nSitemap: {siteUrl}sitemap.xml\n"
    IO.FS.writeFile (output / "404.html") (include_str "404.html")
  | .single => pure ()

def main := manualMain (%doc FPLean) (config := config) (extraSteps := [publishMetadata])
