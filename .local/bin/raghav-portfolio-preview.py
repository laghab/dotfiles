#!/usr/bin/env python3
"""Static preview server for the exported Next site in ./out.

Resolves clean URLs the way Vercel does for `trailingSlash: false`:
`/resume` -> `resume.html`, `/projects/wisp-keyboard` -> its exported page,
instead of falling into directory listings created by Next's export.
"""
import http.server
import os
import posixpath
import sys
import urllib.parse

ROOT = os.path.abspath(sys.argv[2] if len(sys.argv) > 2 else "/home/raghav/work/raghav-portfolio/out")
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 4173


class CleanHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=ROOT, **kwargs)

    def translate_path(self, path):
        path = urllib.parse.urlsplit(path).path
        clean = posixpath.normpath(urllib.parse.unquote(path))
        parts = [p for p in clean.split("/") if p and p not in (".", "..")]
        fs = os.path.join(ROOT, *parts)
        if os.path.isfile(fs):
            return fs
        # Clean URL: /resume -> resume.html (Vercel trailingSlash: false)
        if not os.path.splitext(fs)[1] and os.path.isfile(fs + ".html"):
            return fs + ".html"
        if os.path.isdir(fs) and os.path.isfile(os.path.join(fs, "index.html")):
            return os.path.join(fs, "index.html")
        return fs


if __name__ == "__main__":
    os.chdir(ROOT)
    handler = CleanHandler
    with http.server.ThreadingHTTPServer(("127.0.0.1", PORT), handler) as httpd:
        httpd.serve_forever()
