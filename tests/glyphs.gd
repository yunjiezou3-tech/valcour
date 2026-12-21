extends SceneTree

# Test the imported fonts, including the exact resources inside a release PCK.
func _initialize():
 var folder=OS.get_cmdline_user_args()[0]
 var chars={}
 var parts=[""]
 for dir in DirAccess.get_directories_at(folder):
  if dir.begins_with("part"):parts.append(dir)
 for id in parts:
  var base=folder.path_join(id)
  for source in DirAccess.get_files_at(base):
   if not source.ends_with(".gd") or source=="verify.gd":continue
   var text=FileAccess.get_file_as_string(base.path_join(source))
   for c in text:
    if c.unicode_at(0)>=32:chars[c]=true
 for i in range(32,127):chars[String.chr(i)]=true
 if chars.size()<400:
  push_error("No game source for checking fonts")
  quit(1)
  return
 print("Imported font verification ",chars.size()," characters in project")
 for f in ["Sans","Serif"]:
  var font=load("res://ui/"+f+".ttf")
  var available=font.get_supported_chars()
  var missing=""
  for c in chars:
   if c not in available:missing+=c
  print(f," glyphs missing ",missing.length()," ",missing)
  if not missing.is_empty():
   quit(1)
   return
 quit()
