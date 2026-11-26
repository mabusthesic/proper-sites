"""Serve a folder the way a careless single-page-app server does.

Any path that is not a file gets index.html with status 200. That is the
"soft 404" fault the bad fixture demonstrates: robots.txt, unknown paths and
everything else answer 200 with the app page.

Usage: python3 serve-spa-fallback.py PORT FOLDER
Test helper only. It binds to 127.0.0.1. Licence: MIT (see LICENSE).
"""
import functools
import http.server
import os
import sys


class SpaFallback(http.server.SimpleHTTPRequestHandler):
    def send_head(self):
        path = self.translate_path(self.path)
        if not os.path.isfile(path) and not os.path.isdir(path):
            self.path = "/index.html"
        return super().send_head()


def main():
    port = int(sys.argv[1])
    folder = sys.argv[2]
    handler = functools.partial(SpaFallback, directory=folder)
    with http.server.ThreadingHTTPServer(("127.0.0.1", port), handler) as httpd:
        httpd.serve_forever()


if __name__ == "__main__":
    main()
