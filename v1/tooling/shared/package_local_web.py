"""Inline Godot's single-threaded export for browsers opening a local file."""
import base64
import re
import sys
import tempfile
import zipfile
from pathlib import Path


def package(source, destination):
    def text(name):
        return (source / name).read_text(encoding="utf-8")

    def encoded(name):
        data = (source / name).read_bytes()
        if not data:
            raise ValueError(f"Empty web export file {name}")
        return base64.b64encode(data).decode("ascii")

    html = text("index.html")
    loader = text("index.js")
    if ("const GODOT_THREADS_ENABLED = false;" not in html
            or '<script src="index.js"></script>' not in html
            or "return fetch(file).then(" not in loader):
        raise ValueError("Expected a single-threaded Godot 4.8 web export")
    loader = loader.replace("return fetch(file).then(", "return readGameAsset(file).then(")
    loader = loader.replace('if("serviceWorker"in navigator',
                            'if(location.protocol!=="file:"&&"serviceWorker"in navigator')
    for suffix in ("audio.worklet.js", "audio.position.worklet.js"):
        path = "`${loadPath}." + suffix + "`"
        if path not in loader:
            raise ValueError(f"Missing Godot worklet path for {suffix}")
        loader = loader.replace(path, "'data:text/javascript;base64," + encoded("index." + suffix) + "'")
    for name in ("index.png", "index.icon.png", "index.apple-touch-icon.png"):
        html = html.replace(f'"{name}"', f'"data:image/png;base64,{encoded(name)}"')
    css = text("startup.css").replace("Downloading game", "Loading game")
    html = html.replace('<link rel="stylesheet" href="startup.css">', f"<style>{css}</style>")
    for name in ("room-code.js", "pointer.js", "index.js"):
        tag = f'<script src="{name}"></script>'
        if tag in html:
            script = loader if name == "index.js" else text(name)
            if "</script" in script.lower():
                raise ValueError(f"Cannot inline {name} safely")
            html = html.replace(tag, f"<script>\n{script}\n</script>")
    if re.search(r'<script\s+src=|<link rel="stylesheet" href="startup.css">', html, re.I):
        raise ValueError("Unexpected external script or stylesheet")
    position = html.index("</head>")
    reader = Path(__file__).with_name("read-game-asset.js").read_text(encoding="utf-8")
    with tempfile.TemporaryDirectory(dir=destination.parent) as tmp:
        archive = Path(tmp) / "local.zip"
        with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED) as output:
            output.write(source / "Godot-Licenses.txt", "Godot-Licenses.txt")
            with output.open("index.html", "w") as page:
                page.write((html[:position] + f"<script>\n{reader}</script>").encode())
                for name in ("index.wasm", "index.pck"):
                    page.write(f'<script type="application/octet-stream" id="{name}">'.encode())
                    page.write(encoded(name).encode("ascii"))
                    page.write(b"</script>")
                page.write(html[position:].encode())
        archive.replace(destination)


if __name__ == "__main__":
    package(Path(sys.argv[1]), Path(sys.argv[2]))
