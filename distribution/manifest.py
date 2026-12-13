from pathlib import Path
import hashlib
out=Path("changes")
for algo in ["md5","sha256"]:
    lines={}
    for row in Path("base."+algo).read_text().splitlines():
        digest,name=row.split(maxsplit=1)
        lines[name.lstrip("*").removeprefix("./")]=digest
    for item in out.rglob("*"):
        if item.is_file() and item.name not in ("md5sum.txt","sha256sum.txt"):
            with item.open("rb") as f:
                lines[str(item.relative_to(out))]=hashlib.file_digest(f,algo).hexdigest()
    for name in ("isolinux/boot.cat","isolinux/isolinux.bin","md5sum.txt","sha256sum.txt"):
        lines.pop(name,None)
    (out/(algo+"sum.txt")).write_text("".join(f"{digest}  ./{name}\n" for name,digest in sorted(lines.items())))
    
