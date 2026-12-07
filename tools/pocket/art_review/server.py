"""Serve the project's existing card-art comparison UI for one local batch."""
import argparse
import hashlib
import json
import mimetypes
import os
import re
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Lock
from urllib.parse import urlsplit


ROOT = Path(__file__).resolve().parents[3]
PAGE = Path(__file__).with_name("index.html")


def sha256(data):
    return hashlib.sha256(data).hexdigest()


class Batch:
    def __init__(self, directory):
        self.directory = directory.resolve(strict=True)
        self.picks = self.directory / "decisions.json"
        with (self.directory / "catalog.json").open() as catalog:
            manifest = json.load(catalog)
            self.catalog_version = os.fstat(catalog.fileno()).st_mtime_ns
        self.title = manifest["title"]
        self.cards = []
        self.images = {}
        self.candidates = {}
        for entry in manifest["cards"]:
            key = entry["id"]
            if key in self.candidates or not re.fullmatch(r"[A-Za-z0-9_-]+", key):
                raise ValueError(f"Invalid review card ID: {key}")
            self.candidates[key] = {}
            card = {field: entry[field] for field in ("id", "name", "note", "group")}
            for field in ("refs", "variants"):
                card[field] = []
                for version in entry[field]:
                    identifier = version["id"]
                    asset = f"{key}/{identifier}"
                    if not re.fullmatch(r"[A-Za-z0-9_-]+", identifier) or identifier == "redo" or asset in self.images:
                        raise ValueError(f"Invalid review version: {asset}")
                    path = (self.directory / version["path"]).resolve(strict=True)
                    if not path.is_relative_to(self.directory) or not path.is_file():
                        raise ValueError(f"Review image must be inside its batch: {asset}")
                    mime_type = mimetypes.guess_type(path)[0]
                    if mime_type not in {"image/png", "image/jpeg", "image/webp"}:
                        raise ValueError(f"Unsupported review image: {asset}")
                    self.images[asset] = (path, mime_type)
                    if field == "variants":
                        self.candidates[key][identifier] = (path, sha256(path.read_bytes()))
                    card[field].append({"id": identifier, "label": version["label"], "url": f"/image/{asset}"})
            self.cards.append(card)

    def read_picks(self):
        return json.loads(self.picks.read_text()) if self.picks.exists() else {}

    def export(self):
        results = []
        for key, pick in self.read_picks().items():
            if key not in self.candidates:
                continue
            choice = pick["choice"]
            if choice == "redo":
                results.append({"card": key, "choice": choice})
            elif candidate := self.candidates[key].get(choice):
                path, digest = candidate
                if pick["sha256"] == digest and path.is_file() and sha256(path.read_bytes()) == digest:
                    results.append({"card": key, "choice": choice,
                                    "path": str(path.relative_to(ROOT)), "sha256": digest})
        return results

    def catalog(self):
        return {"title": self.title, "cards": self.cards,
                "decisions": {r["card"]: r["choice"] for r in self.export()}}

    def save(self, card, choice):
        candidates = self.candidates[card]
        choices = self.read_picks()
        if choice is None:
            choices.pop(card, None)
        elif choice == "redo":
            choices[card] = {"choice": choice}
        else:
            path, digest = candidates[choice]
            if sha256(path.read_bytes()) != digest:
                raise ValueError("Candidate changed since the review service started")
            choices[card] = {"choice": choice, "sha256": digest}
        temp = self.picks.with_suffix(".tmp")
        temp.write_text(json.dumps(choices, ensure_ascii=False, indent=2) + "\n")
        temp.replace(self.picks)


class Handler(BaseHTTPRequestHandler):
    def payload(self, contents, content_type):
        self.send_response(200)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(contents)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(contents)

    def send_json(self, data):
        self.payload(json.dumps(data, ensure_ascii=False).encode(), "application/json; charset=utf-8")

    def valid_host(self):
        return self.headers.get("Host") == f"127.0.0.1:{self.server.server_port}"

    def current_batch(self):
        batch = self.server.batch
        if (batch.directory / "catalog.json").stat().st_mtime_ns != batch.catalog_version:
            batch = Batch(batch.directory)
            self.server.batch = batch
        return batch

    def do_GET(self):
        if not self.valid_host():
            self.send_error(403)
            return
        path = urlsplit(self.path).path
        with self.server.decision_lock:
            batch = self.current_batch()
        if path == "/":
            self.payload(PAGE.read_bytes(), "text/html; charset=utf-8")
        elif path == "/api/catalog":
            self.send_json(batch.catalog())
        elif path == "/api/export":
            self.send_json(batch.export())
        elif path.startswith("/image/") and (image := batch.images.get(path[7:])):
            try:
                data = image[0].read_bytes()
            except FileNotFoundError:
                self.send_error(404)
                return
            self.payload(data, image[1])
        elif path == "/favicon.ico":
            self.send_response(204)
            self.end_headers()
        else:
            self.send_error(404)

    def do_POST(self):
        port = self.server.server_port
        if (not self.valid_host() or self.path != "/api/decision"
                or self.headers.get("Origin") != f"http://127.0.0.1:{port}"
                or self.headers.get_content_type() != "application/json"):
            self.send_error(403)
            return
        try:
            size = int(self.headers["Content-Length"])
            if not 0 < size <= 1024:
                raise ValueError
            change = json.loads(self.rfile.read(size))
            with self.server.decision_lock:
                batch = self.current_batch()
                batch.save(change["card"], change["choice"])
                decisions = batch.catalog()["decisions"]
        except (KeyError, ValueError, TypeError):
            self.send_error(400)
            return
        except FileNotFoundError:
            self.send_error(409)
            return
        self.send_json(decisions)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--batch", type=Path, required=True)
    parser.add_argument("--port", type=int, default=8767)
    args = parser.parse_args()
    batch = Batch(args.batch)
    if not batch.directory.is_relative_to(ROOT / ".local/work"):
        parser.error("Review batches must be under .local/work")
    with ThreadingHTTPServer(("127.0.0.1", args.port), Handler) as server:
        server.batch = batch
        server.decision_lock = Lock()
        print(f"{batch.title}: http://127.0.0.1:{server.server_port}/", flush=True)
        server.serve_forever()


if __name__ == "__main__":
    main()
