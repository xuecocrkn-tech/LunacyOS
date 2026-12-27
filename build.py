#!/usr/bin/env python3
"""Packs layer/ into build/lunacyos-datapack.zip."""
import io, json, pathlib, zipfile

root = pathlib.Path(__file__).parent
# install.sh is self-contained: it embeds the tools from layer/bin
files = "".join(
    f"""cat > "$R/usr/bin/{n}" <<'LUNACY_EOF'\n{(root / "layer/bin" / n).read_text()}LUNACY_EOF\n"""
    for n in ("lunacy", "lscan"))
(root / "install.sh").write_text((root / "installer.in").read_text().replace("@FILES@\n", files), newline="\n")
(root / "layer/bin/lunacy-install").write_text((root / "install.sh").read_text(), newline="\n")

layer = io.BytesIO()
with zipfile.ZipFile(layer, "w") as z:
    for f in sorted((root / "layer").rglob("*")):
        if f.is_file():
            info = zipfile.ZipInfo(f.relative_to(root / "layer").as_posix())
            info.external_attr = 0o100755 << 16
            z.writestr(info, f.read_bytes().replace(b"\r\n", b"\n"))

(root / "build").mkdir(exist_ok=True)
with zipfile.ZipFile(root / "build" / "lunacyos-datapack.zip", "w") as z:
    z.writestr("pack.mcmeta", json.dumps({"pack": {"pack_format": 48, "description": "LunacyOS"}}))
    z.writestr("data/lunacyos/file_systems/lunacy.json", json.dumps({"order": 100}))
    z.writestr("data/lunacyos/file_systems/lunacy.zip", layer.getvalue())
print("build/lunacyos-datapack.zip")
