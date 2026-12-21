# 哑钟 · 开发与验证

## 打开工程

仓库只有一个运行入口 [game/project.godot](game/project.godot)。使用 Godot 4.5.1 打开，等待首次导入后按 F5 进入章节目录。已有应用时可直接运行根目录的哑钟.app。通过 Git 取得完整工程需要先安装 Git LFS 并执行 `git lfs install`。若资源显示为小型文本指针，执行 `git lfs pull` 并确认下载完成。

## 章节组织

- [chapters.gd](game/chapters.gd) 登记编号、名称、章节图和照片前缀。编号从 1 开始，0 表示目录。新章节追加登记，保留已发布条目的顺序和文件名。
- [collection.gd](game/collection.gd) 扫描旧进度，负责单窗口加载、续玩、重访、保护未知格式的存档和下一章切换。每次只加载一个现场。[catalog.gd](game/catalog.gd) 绘制章节目录，最多同时显示三行，可用方向键选择。
- [chapter.gd](game/chapter.gd) 是所有现场的基类。它装配场景和界面，处理手机取景、照片、前章证物、存档写入和环境声音。各章保留独立的机关、推理和位置恢复逻辑。共享素材位于 game/audio、game/pbr、game/ui 和 game/atlas。
- [part1](game/part1/) 包含序章和第一章。后续章节使用同级的 part2、part3 等文件夹。每章 main.tscn 挂载继承 chapter.gd 的 main.gd。chapel.gd 放置现场物件，case.gd 存放线索，interface.gd 负责交互界面。直接修改这些源文件即可。

## 开发一章

1. 从当前验收通过的提交新建本地分支，例如 `git switch -c chapter-4`。开发和试玩都使用这一套完整工程。目录中可以直接选中正在制作的章节。
2. 添加 game/partN/main.tscn 和章节脚本，在 main.gd 的构造方法中调用父类构造方法，传入稳定编号、场景脚本和界面脚本。实现 pick_target、is_read_only、notice 和章节交互。按照第二章的接口提供开始、继续、重访和重开确认。不要复制旧章的存档编号。
3. 在 chapters.gd 追加条目，添加目录图和 licenses/Chapter-N.md。章末使用 next_caption 和 advance_chapter()，从最后一章返回目录。只有新章节自己的状态需要新增存储字段。新字段给旧档提供默认值，保留以前的证物编号。
4. 在 tests/partN.gd 增加可连续执行的调查路线。新章改变照片数量时更新全流程的继承断言。运行下方的完整检查，再交付试玩。获得认可后再合并到稳定分支。

## 构建与测试

macOS 需要 Python 3.9 以上、Godot 4.5.1 和对应版本的 macOS 导出模板。脚本优先使用环境变量 GODOT（可执行文件路径）和 VALCOUR_TEMPLATE（macos.zip 路径）。也支持本机 .tools 下的 Godot.app、macos.zip，或标准应用和 Godot 用户模板目录。只测试源码时不需要模板。

在项目根目录按需运行下列命令。

| 命令 | 作用 |
| --- | --- |
| `./source/release.sh --check` | 在空缓存下检查字体、旧档保护、章节切换并无窗口跑完主线，保留现有应用 |
| `./source/release.sh --check --full` | 开启图形窗口，从序章走完所有现场，检查拍照和继承 |
| `./source/release.sh` | 导出通用 Mac 应用，附加授权、本机签名、检查内置资源和启动，成功后替换根目录应用 |
| `./source/release.sh --render --zip` | 增加实际渲染切换测试，同时将校验过的 ZIP 和 SHA256SUMS.txt 放入 build/ |

构建使用临时 HOME 和临时工程副本，日志保存在 build/logs/。脚本不上传文件。应用为本机临时签名，尚未公证。直接从编辑器按 F5 运行时会读写玩家的真实存档，检查已通关的章节时可在目录按 R 只读重访。

## 存档兼容

保持 project.godot 的 custom_user_dir_name 为 Valcour-Chapters。macOS 在同一账户下使用 `~/Library/Application Support/Valcour-Chapters/`。各章独立保存 file01.cfg、file02.cfg、file03.cfg，照片前缀依次为 exhibit、west、iii。配置先写到临时文件，再在同一目录中替换。读取旧档不能丢失已获得的物证。tests/upgrade.gd 使用合成档案检查旧格式、未知格式保护及前章传递。

## 美术与声音

[blender](blender/) 下各章都有独立的 Valcour.blend 和生成脚本。使用 Blender 5.2.3，1 单位等于 1 米。正常开发直接使用已提交的 GLB 和材质即可。仅在确实需要重新生成模型时，先保存手工编辑，再运行例如 `/Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup --python-exit-code 1 --python blender/part2/castle.py`。它会覆盖本章的 Valcour.blend、palette.json、game/part2/Valcour.glb 和 palette.gd。手工调整的模型可以直接另行导出到对应的 GLB 路径。

source 下的图案、声音和取景脚本供美术维护。随包的素材来源与使用许可见 [licenses](licenses/)。
