"""ZIP the standalone .app with UTF-8 filenames and POSIX executable permissions."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import sys
bundle=Path(sys.argv[1]).parent/'哑钟.app'
assert bundle.is_dir()
output=Path(sys.argv[1])
with ZipFile(output,'w',compression=ZIP_DEFLATED,compresslevel=6) as z:
    for item in [bundle]+sorted(bundle.rglob('*')):
        if item.name=='.DS_Store':continue
        if item.is_symlink():raise ValueError(item)
        z.write(item,arcname=str(item.relative_to(bundle.parent)))
with ZipFile(output) as z:
    assert all(x.filename.startswith('哑钟.app/') and (x.flag_bits & 0x800) for x in z.infolist())
    assert z.getinfo('哑钟.app/Contents/MacOS/哑钟').external_attr >> 16 & 0o111
    assert z.testzip() is None
    print(z.namelist()[0],len(z.namelist()),"entries")
