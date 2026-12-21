extends RefCounted
const MATERIALS = {
 "Block": [
  "medieval_blocks_02",
  "aab5bc",
  2.25,
  0,
  0.86,
  1,
  0
 ],
 "Flag": [
  "monastery_stone_floor",
  "b3bec7",
  2.65,
  0,
  0.58,
  1.1,
  0
 ],
 "Lime": [
  "damaged_plaster",
  "69686a",
  2.8,
  0,
  0.86,
  1,
  0
 ],
 "Char": [
  "damaged_plaster",
  "2b2828",
  1.8,
  0,
  0.86,
  1,
  0
 ],
 "Stone": [
  "old_sandstone_02",
  "b4aca2",
  1.62,
  0,
  0.86,
  1,
  0
 ],
 "Ash": [
  "old_sandstone_02",
  "675f58",
  1.3,
  0,
  0.86,
  1,
  0
 ],
 "Oak": [
  "wood_table_worn",
  "8b694d",
  0.93,
  0,
  0.86,
  1,
  0
 ],
 "Dark": [
  "wood_cabinet_worn_long",
  "7e6250",
  1.2,
  0,
  0.86,
  1,
  0
 ],
 "Burn": [
  "wood_table_worn",
  "473d38",
  1.1,
  0,
  0.86,
  1,
  0
 ],
 "Plank": [
  "old_wooden_floor_02",
  "8d7965",
  2.3,
  0,
  0.86,
  1,
  0
 ],
 "Iron": [
  "rusty_metal_03",
  "696468",
  0.8,
  0.75,
  0.73,
  1,
  0
 ],
 "Bronze": [
  "rusty_metal_03",
  "f7c165",
  0.65,
  0.75,
  0.54,
  0.5,
  0
 ],
 "Gilt": [
  "brown_leather",
  "ffe19c",
  0.75,
  0.76,
  0.46,
  0.38,
  0
 ],
 "Claret": [
  "brown_leather",
  "b33d34",
  0.35,
  0,
  0.86,
  1,
  0
 ],
 "Hide": [
  "brown_leather",
  "8b7459",
  0.45,
  0,
  0.86,
  1,
  0
 ],
 "Indigo": [
  "quatrefoil_jacquard_fabric",
  "567f98",
  0.3,
  0,
  0.86,
  1,
  0
 ],
 "Velvet": [
  "quatrefoil_jacquard_fabric",
  "962b27",
  0.38,
  0,
  0.86,
  1,
  0
 ],
 "Wire": [
  "wood_table_worn",
  "ad9571",
  0.22,
  0,
  0.86,
  1,
  0
 ],
 "Vellum": [
  "damaged_plaster",
  "f8dd9d",
  0.45,
  0,
  0.86,
  1,
  0
 ],
 "Wax": [
  "damaged_plaster",
  "ffe7bb",
  0.36,
  0,
  0.55,
  0.18,
  0
 ],
 "Glow": [
  "",
  "ffc663",
  1,
  0,
  0.9,
  0,
  6.5
 ],
 "Fire": [
  "",
  "fff4c3",
  1,
  0,
  0.9,
  0,
  9
 ],
 "Moss": [
  "damaged_plaster",
  "374234",
  0.52,
  0,
  0.78,
  1.2,
  0
 ],
 "Sea": [
  "brown_leather",
  "275457",
  0.31,
  0,
  0.51,
  0.51,
  0
 ],
 "Wine": [
  "brown_leather",
  "873128",
  0.34,
  0,
  0.46,
  0.69,
  0
 ],
 "Tan": [
  "brown_leather",
  "bf8457",
  0.26,
  0,
  0.61,
  0.45,
  0
 ],
 "Slate": [
  "old_sandstone_02",
  "444e5c",
  0.91,
  0,
  0.22,
  0.4,
  0
 ],
 "Bone": [
  "damaged_plaster",
  "fffbe0",
  0.6,
  0,
  0.59,
  0.38,
  1.25
 ],
 "Mirror": [
  "rusty_metal_03",
  "bdcbd2",
  1.2,
  0.88,
  0.16,
  0.049,
  0
 ],
 "Linen": [
  "quatrefoil_jacquard_fabric",
  "bba083",
  0.33,
  0,
  0.86,
  1,
  0
 ],
 "Woad": [
  "quatrefoil_jacquard_fabric",
  "4d797f",
  0.38,
  0,
  0.86,
  1,
  0
 ],
 "Pale": [
  "damaged_plaster",
  "988370",
  1.9,
  0,
  0.86,
  1,
  0
 ],
 "Sky": [
  "",
  "2d445d",
  1,
  0,
  0.9,
  0,
  1.4
 ],
 "Ration": [
  "Ration",
  "ffffff",
  1,
  0,
  0.78,
  0.32,
  0
 ],
 "Count": [
  "Count",
  "ffffff",
  1,
  0,
  0.78,
  0.32,
  0
 ],
 "Survey": [
  "Survey",
  "ffffff",
  1,
  0,
  0.78,
  0.32,
  0
 ],
 "Plate": [
  "Plate",
  "ffffff",
  1,
  0,
  0.78,
  0.32,
  0
 ],
 "Atlas": [
  "Atlas",
  "ffffff",
  1,
  0,
  0.78,
  0.32,
  0
 ],
 "Ticket": [
  "Ticket",
  "ffffff",
  1,
  0,
  0.78,
  0.32,
  0
 ],
 "Quire": [
  "Quire",
  "ffffff",
  1,
  0,
  0.78,
  0.32,
  0
 ],
 "Louise": [
  "Louise",
  "ffffff",
  1,
  0,
  0.78,
  0.32,
  0
 ],
 "Elise": [
  "Elise",
  "ffffff",
  1,
  0,
  0.78,
  0.32,
  0
 ],
 "Return": [
  "Return",
  "ffffff",
  1,
  0,
  0.78,
  0.32,
  0
 ],
 "Herald": [
  "Herald",
  "ffffff",
  1,
  0,
  0.78,
  0.32,
  0
 ],
 "Ledger": [
  "Ledger",
  "ffffff",
  1,
  0,
  0.78,
  0.32,
  0
 ],
 "Note": [
  "Note",
  "ffffff",
  1,
  0,
  0.78,
  0.32,
  0
 ],
 "Dial": [
  "Dial",
  "ffffff",
  1,
  0.24,
  0.78,
  0.32,
  0
 ],
 "Tablet": [
  "Tablet",
  "ffffff",
  1,
  0.24,
  0.78,
  0.32,
  0
 ],
 "Carpet": [
  "Carpet",
  "ffffff",
  1,
  0,
  0.78,
  0.32,
  0
 ],
 "Pane": [
  "Pane",
  "ffffff",
  1,
  0,
  0.78,
  0.32,
  1.3
 ],
 "Rose": [
  "Rose",
  "ffffff",
  1,
  0,
  0.78,
  0.32,
  1.85
 ]
}
