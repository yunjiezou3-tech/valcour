# 《哑钟·第三章》所用的第三方素材

Valcour uses the Godot Engine 4.5.1 under the MIT license. See Godot-licenses.txt for the engine and bundled third-party license texts.

## 声音

保留下载的 Ogg 文件。游戏播放时调整了音量、音高、空间定位、混响和循环。各声音沿用下列许可。原作者、原始记录和链接另见随附的 default_credits.md、doors_credits.md 和 blanket_license.md。

- [Blanket](https://github.com/rafaelmardojai/blanket/tree/master/data/resources/sounds) 的 wind.ogg 来自 [felix.blume](https://freesound.org/people/felix.blume/sounds/217506/)，CC0。storm.ogg 来自 [Digifish music](https://freesound.org/people/digifishmusic/sounds/41739/)，CC BY。rain.ogg 来自 [alex36917](https://freesound.org/people/alex36917/sounds/524605/)，CC BY。三者均由 Porrumentzio 编辑。
- [Minetest Game / default](https://github.com/minetest/minetest_game/tree/master/mods/default/sounds) 的石面脚步 default_hard_footstep.1–3 为 [Erdie](https://freesound.org/people/Erdie/sounds/41579/) 录制，CC BY 3.0。木面脚步 default_wood_footstep.1–2 为 Mito551 录制，CC BY-SA 3.0。
- 同一来源的 default_furnace_active 来自 [iankath](https://freesound.org/people/iankath/sounds/173991/)，CC0。default_break_glass.2 来自 [Tomlija](https://freesound.org/people/Tomlija/sounds/97669/)，CC BY 3.0。default_dig_metal 来自 [yadronoff](https://freesound.org/people/yadronoff/sounds/320397/)，CC BY 3.0。default_dug_metal.1 来自 Iwan Gabovitch / qubodup，CC0。
- default_chest_open 与 default_chest_close 由 sofar 混合，原始采样为 Sevin7、Yoyodaman234（CC0），以及 Percy Duke、kingsamas、bulbastre（CC BY 3.0）。出处见 default_credits.md。
- [Minetest Game / doors](https://github.com/minetest/minetest_game/tree/master/mods/doors/sounds) 的 doors_door_open 来自 CGEffex，由 BlockMen 修改。doors_door_close 来自 bennstir，doors_steel_door_open 与 doors_steel_door_close 来自 HazMatt，均为 CC BY 3.0。
- 第三章新增了 Mito551 的 default_gravel_footstep.3（CC BY-SA 3.0）。另使用了同一来源的 doors_fencegate_open，由 [mhtaylor67](https://freesound.org/people/mhtaylor67/sounds/126041/) 录制，CC0。default_metal_footstep.1 来自 [mypantsfelldown](https://freesound.org/people/mypantsfelldown/sounds/398937/)，default_place_node_metal.1 来自 [Ogrebane](https://opengameart.org/content/wood-and-metal-sound-effects-volume-2)，均为 CC0。
- 快门和钟鸣采用本地波形合成，生成脚本为 source/foley.py。三根传讯铜管的敲击声由 source/tones.py 合成。

[CC0](https://creativecommons.org/publicdomain/zero/1.0/) · [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/) · [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)

## 图像、字体与材质

前章的门廊旧照由项目内三维场景拍摄。第二章的年册、水印、测绘图、衣食记录与装订纸等图案由 source/west_print.py 和游戏绘制代码生成。

界面使用 Google Fonts 提供的 Noto Sans SC 与 Noto Serif SC 文本子集。字体遵循 SIL Open Font License 1.1，见 Sans-OFL.txt、Serif-OFL.txt。

环境使用以下 [Poly Haven CC0](https://polyhaven.com/license) 扫描材质。游戏按需要调整了色调、平铺尺度、法线和粗糙度。

- [Brown Leather](https://polyhaven.com/a/brown_leather) — Rob Tuytel
- [Damaged Plaster](https://polyhaven.com/a/damaged_plaster) — Amal Kumar
- [Medieval Blocks 02](https://polyhaven.com/a/medieval_blocks_02) — Rob Tuytel
- [Monastery Stone Floor](https://polyhaven.com/a/monastery_stone_floor) — Amal Kumar
- [Old Sandstone 02](https://polyhaven.com/a/old_sandstone_02) — Dimitrios Savva
- [Old Wooden Floor 02](https://polyhaven.com/a/old_wooden_floor_02) — Charlotte Baglioni、Jenelle van Heerden
- [Quatrefoil Jacquard Fabric](https://polyhaven.com/a/quatrefoil_jacquard_fabric) — colormass、Rico Cilliers
- [Rusty Metal 03](https://polyhaven.com/a/rusty_metal_03) — Amal Kumar
- [Wood Cabinet Worn Long](https://polyhaven.com/a/wood_cabinet_worn_long) — Dimitrios Savva、Rico Cilliers
- [Wood Table Worn](https://polyhaven.com/a/wood_table_worn) — Dimitrios Savva、Rico Cilliers

第三章的可动窗板、床幔、秋千、衣钩、铜管和二层家具由 blender/part3/upper.py 建模。冠印、衣签、纸框和调阅界面由 Godot 绘制。卷轴、张弦与振动声在 source/suspension.py 内合成。下载的 default_gravel_footstep.3.ogg 原始文件随包提供，来源为 Minetest Game 的 [default/sounds](https://github.com/minetest/minetest_game/tree/master/mods/default/sounds)，作者 Mito551，CC BY-SA 3.0。游戏中调整播放速度、方向和响度。
