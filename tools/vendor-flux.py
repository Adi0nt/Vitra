"""Rebuild Vitra's embedded MIT-licensed Flux subset from the verified release."""
import hashlib
import io
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import urllib.request
import zipfile

URL = "https://github.com/kohltastrophe/flux/releases/download/v0.6.0/Flux-0.6.0-package.zip"
SHA256 = "e94707876dd004ed91397ba749b9012650b440bd25f781979e3d7a5a7ebdffe5"
ROOT = Path(__file__).resolve().parents[1]
MODULES = ("Graph", "Compat", "Clock", "Clean", "Safe", "Context", "Flags", "Bind", "Edit")


def main():
    if len(sys.argv) > 1:
        data = Path(sys.argv[1]).read_bytes()
    else:
        with urllib.request.urlopen(URL, timeout=60) as response:
            data = response.read()
    if hashlib.sha256(data).hexdigest() != SHA256:
        raise ValueError("Unexpected Flux archive checksum")

    with zipfile.ZipFile(io.BytesIO(data)) as package, tempfile.TemporaryDirectory() as folder:
        stage = Path(folder)
        for name in MODULES:
            source = package.read(f"src/{name}.luau").decode()
            # Type-only dependency. Darklua 0.19 parses local declarations.
            source = source.replace('const Type = require("./Type")', "")
            source = re.sub(r"\bconst\b", "local", source)
            (stage / f"{name}.luau").write_bytes(source.encode())
        (stage / "main.luau").write_text(
            'local Graph=require("./Graph") local Edit=require("./Edit") '
            'return {scope=Graph.scope,createSignal=Graph.createSignal,'
            'createEffect=Graph.createEffect,flush=Graph.flush,new=Edit.new,edit=Edit.edit}'
        )
        (stage / "config.json").write_text(
            '{"bundle":{"require_mode":"path"},"generator":"dense","rules":'
            '["remove_types","remove_comments",{"rule":"rename_variables","include_functions":true}]}'
        )
        output = stage / "Flux.luau"
        subprocess.run(
            ["darklua", "process", "-c", stage / "config.json", stage / "main.luau", output],
            cwd=ROOT, check=True,
        )
        license_text = package.read("LICENSE.md").decode().replace("\r\n", "\n")
        source = (
            "--!nocheck\n--!nolint\n-- Generated Flux 0.6.0 runtime subset. See tools/vendor-flux.py.\n"
            f"--[[\n{license_text}\n]]\n{output.read_text(encoding='utf-8')}"
        )
        (ROOT / "src/Core/FluxRuntime.luau").write_bytes(source.encode())


if __name__ == "__main__":
    main()
