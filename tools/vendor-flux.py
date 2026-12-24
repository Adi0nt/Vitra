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
MODULES = ("Graph", "Compat", "Clock", "Clean", "Safe", "Context")
# The functions src/Core/Flux.luau calls, and the local each one has in Graph.
EXPORTS = {
    "scope": "scopeImpl",
    "createSignal": "createSignal",
    "createEffect": "createEffect",
    "flush": "flush",
}

# Graph's numeric constants. The names are declared nowhere else in the module.
NUMBER = r"(?:-?\d+(?: \^ \d+)?|math\.huge)"
CONSTANTS = re.compile(
    rf"^const ([A-Z][A-Z0-9_]*(?:, [A-Z][A-Z0-9_]*)*) = ({NUMBER}(?:, {NUMBER})*)$", re.M
)


def inline_constants(source):
    """Write Graph's numeric constants in place.

    Luau gives folded constants a register each at debug level 2, which takes the module past
    the limit of 200 locals. Some executors compile at that level.
    """
    values = {}

    def declare(match):
        kept = []
        for name, value in zip(match[1].split(", "), match[2].split(", "), strict=True):
            if value == "math.huge":
                kept.append(f"const {name} = {value}")
                continue
            base, _, power = value.partition(" ^ ")
            number = int(base) ** int(power or 1)
            values[name] = f"({number})" if number < 0 else str(number)
        return " ".join(kept)

    source = CONSTANTS.sub(declare, source)
    if len(values) != 29:
        raise ValueError(f"Expected 29 Graph constants, found {len(values)}")
    return re.sub(rf"\b(?:{'|'.join(values)})\b", lambda match: values[match[0]], source)


def trim_exports(source):
    """Return only EXPORTS from Graph, so Darklua can drop the code nothing else uses."""
    head, found, _ = source.partition("\nconst Graph = {\n")
    if not found:
        raise ValueError("Graph's export table was not found")
    fields = ", ".join(f"{name} = {local}" for name, local in EXPORTS.items())
    return f"{head}\nreturn {{ {fields} }}\n"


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
            if name == "Graph":
                source = trim_exports(inline_constants(source))
            source = re.sub(r"\bconst\b", "local", source)
            (stage / f"{name}.luau").write_bytes(source.encode())
        (stage / "main.luau").write_text(
            'local Graph=require("./Graph") return {'
            + ",".join(f"{name}=Graph.{name}" for name in EXPORTS)
            + "}"
        )
        (stage / "config.json").write_text(
            '{"bundle":{"require_mode":"path"},"generator":"dense","rules":'
            '["remove_types","remove_comments","remove_unused_variable",{"rule":"rename_variables","include_functions":true}]}'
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
