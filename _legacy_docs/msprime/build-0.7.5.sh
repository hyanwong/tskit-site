#!/usr/bin/env bash
# Rebuild the static msprime 0.7.5 docs served at tskit.dev/msprime/docs/0.7.5/
#
# These docs are frozen: the output is committed to this repo and copied into
# the site at deploy time, so this script only needs re-running if the pages
# must be regenerated. It uses Sphinx and theme versions from mid-2020, when
# 0.7.5 was released. The C extension is mocked by the docs' own conf.py, so
# nothing needs compiling. Requires git and uv.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$HERE/0.7.5"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

git clone --quiet --depth 1 --branch 0.7.5 https://github.com/tskit-dev/msprime.git "$TMP/msprime"
uv venv --quiet --python 3.8 "$TMP/venv"
uv pip install --quiet --python "$TMP/venv/bin/python" \
    "sphinx==3.0.4" "sphinx_rtd_theme==0.4.3" "sphinx-argparse==0.2.5" \
    "sphinx-issues==1.2.0" "tskit==0.2.3" "numpy>=1.21,<1.25" \
    "setuptools_scm<7" "jinja2<3.1" "markupsafe<2.1" "docutils<0.17" \
    "alabaster<0.7.13" "sphinxcontrib-applehelp<1.0.5" \
    "sphinxcontrib-devhelp<1.0.3" "sphinxcontrib-htmlhelp<2.0.2" \
    "sphinxcontrib-serializinghtml<1.1.6" "sphinxcontrib-qthelp<1.0.4" \
    newick svgwrite attrs

(cd "$TMP/msprime/docs" && "$TMP/venv/bin/sphinx-build" -W -q -b html -d "$TMP/doctrees" . "$TMP/html")

rm -rf "$OUT"
mv "$TMP/html" "$OUT"
rm -f "$OUT/.buildinfo"

# Keep only the woff2/woff fonts referenced by the theme CSS (saves ~8 MB)
find "$OUT/_static/fonts" -type f ! -name "*.woff2" ! -name "*.woff" -delete

# Add a "legacy version" banner, and keep these pages out of search results
"$TMP/venv/bin/python" - "$OUT" <<'EOF'
import pathlib, sys

BANNER = (
    '<div style="background:#fff3cd;border:1px solid #e0c46c;border-radius:4px;'
    'padding:0.75em 1em;margin-bottom:1.5em;color:#5c4400">'
    "<strong>Legacy documentation.</strong> These pages are for msprime 0.7.5, "
    "released in 2020. The API changed substantially in msprime 1.0: see the "
    '<a href="/msprime/docs/stable/">current documentation</a>.</div>\n'
)
ROBOTS = '<meta name="robots" content="noindex">\n'
MAIN = '<div role="main" class="document"'

for path in pathlib.Path(sys.argv[1]).rglob("*.html"):
    html = path.read_text()
    assert html.count("</head>") == 1, path
    html = html.replace("</head>", ROBOTS + "</head>")
    if MAIN in html:
        start = html.index(">", html.index(MAIN)) + 1
        html = html[:start] + "\n" + BANNER + html[start:]
    path.write_text(html)
EOF

du -sh "$OUT"
