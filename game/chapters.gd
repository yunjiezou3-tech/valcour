extends RefCounted

# Index zero is the directory. Published IDs, filenames and photo prefixes are stable.
# Append new chapters here. Scenes stay lazy so only one floor is loaded at a time.
const ENTRIES = [
 null,
 {"number":"一", "roman":"I", "name":"哑钟", "subtitle":"THE SILENT BELL",
  "photo":"exhibit", "plate":preload("res://atlas/1.jpg")},
 {"number":"二", "roman":"II", "name":"缺失的书页", "subtitle":"THE MISSING LEAVES",
  "photo":"west", "plate":preload("res://atlas/2.jpg")},
 {"number":"三", "roman":"III", "name":"没有主人的卧室", "subtitle":"THE VACANT ROOM",
  "photo":"iii", "plate":preload("res://atlas/3.jpg")}
]
static func total() -> int:
 return ENTRIES.size()-1

static func ids():
 return range(1,total()+1)

static func following(id):
 return id+1 if id<total() else 0

static func scene_path(id):
 return "res://part%d/main.tscn"%id

static func label(id):
 return "第"+ENTRIES[id].number+"章"

static func profile(folder,id):
 return folder.path_join("file%02d.cfg"%id)

static func photo_prefix(folder,id):
 return folder.path_join(ENTRIES[id].photo)

static func read_case(folder,id):
 var cfg=ConfigFile.new()
 if cfg.load(profile(folder,id))!=OK or not cfg.has_section("case"):return null
 # The earliest first and second chapter files predate the schema marker.
 if cfg.get_value("case","schema",id if id<3 else -1)!=id:return null
 return cfg
