# 哑钟 · VALCOUR

第一人称恐怖推理游戏 · 简体中文 · macOS · 单人离线

**序章至第三章已开放**，预计游玩 30–40 分钟。

**[用 Git 下载与更新](#用-git-下载)**　·　**[直接下载 Mac 试玩版（ZIP，约 324 MB）](https://github.com/yunjiezou3-tech/valcour/releases/latest/download/Valcour-macOS.zip)**　·　[实机演示](#实机演示)　·　[章节进度](#章节进度)　·　[存档与备份](#存档与备份)

![《哑钟》的章节目录，门楼的烛光照亮一扇紧闭的木门](images/valcour.jpg)

> 那年我九岁。妈妈叫伊莉丝，是堡里的守钟人。总管韦伊说，她偷了银器，八点四十就走了。<br>
> 可九点过后，我躲在衣柜后面，贴着铜管敲了三下。过了一会儿，有人轻轻回了我一声。

一百三十年后，瓦尔库尔堡将在天亮时移交给市档案馆。你受雇来查清六箱无人认领的冬衣属于谁。门楼的柜台上，一封信正等着你。

收件人一栏写着「下一位来查档的人」。

## 游戏特色

- **举起手机**，对照旧照片和眼前的门楼。取景框里有些东西，放下手机就看不见了。
- 再次走过长廊时，**回头看看**。刚才经过的那扇门，还在原来的位置吗？
- 转动光源，辨认纸上的刮痕。把不同人留下的记录摆在一起，**找出证词里的矛盾**。

## 下载与安装

两种方式都能在**同一个应用里连续游玩**，无需安装 Godot 或 Blender。

| 下载方式 | 适合谁 | 如何更新 |
| --- | --- | --- |
| [Git 克隆](#用-git-下载) | 想跟进 `main` 最新改动的玩家。包含应用、源码和美术资源 | 在原目录拉取更新 |
| [发行版 ZIP](#下载-zip) | 只想下载应用、解压试玩的玩家 | 有新发行版时替换应用 |

### 用 Git 下载

先安装 [Git](https://git-scm.com/downloads/mac) 和 [Git LFS](https://git-lfs.com/)。在「终端」中运行以下命令，项目会下载到个人主目录的 `valcour` 文件夹。

```bash
git lfs install &&
git clone https://github.com/yunjiezou3-tech/valcour.git "$HOME/valcour" &&
cd "$HOME/valcour" &&
git lfs pull &&
open "./哑钟.app"
```

以后可在访达中打开 `~/valcour/哑钟.app`。**请把应用留在仓库目录里**，这样 [更新游戏](#更新游戏) 时就能直接用上新版本。

### 下载 ZIP

1. [下载 Valcour-macOS.zip](https://github.com/yunjiezou3-tech/valcour/releases/latest/download/Valcour-macOS.zip)，也可以在 [Releases](https://github.com/yunjiezou3-tech/valcour/releases/latest) 的 **Assets** 里选择同名文件。
2. 双击 ZIP 解压，把 `哑钟.app` 拖进「应用程序」，双击打开。

[发行版 v0.3.0](https://github.com/yunjiezou3-tech/valcour/releases/tag/v0.3.0) 包含序章和前三章。`main` 已更新为统一工程，发行版与 `main` 的构建时间不同。GitHub 的 **Code → Download ZIP** 和 **Source code** 是源码归档，可能缺少 Git LFS 管理的游戏文件。

## 第一次玩

在目录选中「序章 / 第一章」，按回车选择「从序章开始」。第一章和第二章结束时，按回车直接进入下一章。第三章结束后返回目录。

建议使用耳机、键盘和鼠标。游戏包含黑暗场景、突发声响、短暂闪光，以及涉及火灾与儿童失踪的文字描写。探索时可随时暂停。

## 实机演示

下面是序章与第一章的实机演示（约 1 分 47 秒），包含游戏画面与解谜过程，可能涉及轻微剧透。

https://github.com/user-attachments/assets/287f1f9a-a732-4699-b418-fcc6eebd227a

## 实机截图

| 礼拜堂 | 手机取景 |
| --- | --- |
| ![礼拜堂中殿的吊灯和玫瑰窗](images/chapel.jpg) | ![用勘查手机叠合门楼旧照](images/camera.jpg) |
| **雨廊** | **西寝室** |
| ![沿西库外墙延伸的雨廊](images/gallery.jpg) | ![梳妆镜和四柱床](images/bedroom.jpg) |

## 操作说明

| 动作 | 键位 |
| --- | --- |
| 移动 | W 前进，S 后退，A 左移，D 右移 |
| 环顾四周 | 移动鼠标 |
| 调查或操作物件 | E，或收起手机后点左键 |
| 举起或收起手机 | Q 或鼠标右键 |
| 拍照 | 举起手机后点左键或按空格 |
| 开关手电 | F |
| 查看照片、案卷和疑问 | Tab 打开或返回，左右方向键翻页 |
| 查看提示 | H |
| 显示或隐藏操作栏 | G |
| 暂停、调节音量和画质、返回目录 | Esc |
| 切换全屏 | F11，部分 Mac 键盘需同时按 Fn |

读完线索后，画面下方有时会浮出一句疑问。来不及看清时，可以在案卷最后一页回看。暖金色宋体标出人名，浅青色下划线标出值得对照的细节。

在章节目录按 **1、2、3** 选章，按回车进入。有进度时按 **R** 可重访本章，存档和证物照片都会保留。第三章解开衣钩后，在目录选中第三章按 **P** 可单独复盘。

## 更新游戏

**同一台 Mac、同一用户账户下，更新游戏会保留已有进度和证物照片。** 先退出游戏，再按原来的下载方式更新。

### 用 Git 更新

如果按上面的命令下载，在终端中运行以下命令即可。若下载到了其他位置，请将第一行的路径换成实际仓库目录。

```bash
cd "$HOME/valcour" &&
git pull --ff-only &&
git lfs pull &&
open "./哑钟.app"
```

### 用 ZIP 更新

从 [最新发行页](https://github.com/yunjiezou3-tech/valcour/releases/latest) 下载新版 `Valcour-macOS.zip`，解压后替换「应用程序」中的旧版 `哑钟.app`。

## 存档与备份

游戏会在关键节点自动保存。再次打开时，目录会优先选中最近还在调查的章节，按回车即可「继续调查」。原分章版的进度和照片也能沿用。**选择「重新开始本章」并确认会覆盖该章进度。**

存档保存在本机，GitHub 不会同步。需要备份或换 Mac 时，先退出游戏，在访达按 **Shift + Command + G**，粘贴以下路径。

```text
~/Library/Application Support/Valcour-Chapters/
```

复制整个 `Valcour-Chapters` 文件夹即可同时备份进度和照片。换机时把它放到新 Mac 的同一路径。若新 Mac 已有进度，请先单独备份。

## 章节进度

| 章节 | 状态 | 调查地点 | 你要查的第一件事 |
| --- | --- | --- | --- |
| 序章《无邮票的信》 | 已开放 | 门楼 | 旧照片上有什么东西，如今已看不见了？ |
| 第一章《哑钟》 | 已开放 | 礼拜堂、北钟室 | 失火那晚，守钟人去了哪里？ |
| 第二章《缺失的书页》 | 已开放 | 西库、雨廊、图书馆 | 从屋里和屋外数，窗户能对得上吗？ |
| 第三章《没有主人的卧室》 | 已开放 | 西寝室、高廊、儿童房 | 一张撕碎的纸，能不能找到另一半？ |
| 第四章及后续章节 | 计划中 | 待公布 | — |

## 系统要求与常见问题

**支持哪些电脑？**

当前提供 macOS 通用应用，包含 Apple 芯片和 Intel 两种架构。已在 Apple M4 上实测，Intel Mac 尚未实测。画面不流畅时，可在暂停菜单将画质调为「流畅」。

**macOS 提示无法验证开发者怎么办？**

应用使用本机临时签名，尚未经过 Apple 公证。确认应用来自本仓库或官方发行页且来源可信后，尝试打开一次，再到「系统设置 → 隐私与安全性」选择「仍要打开」。无需关闭系统安全保护。若系统提示文件已损坏或检测到恶意软件，请停止运行并核对来源。详见 [Apple 的说明](https://support.apple.com/zh-cn/guide/mac-help/mh40616/mac)。

**克隆后应用打不开，或模型文件只有几百字节？**

可能只下载到了 Git LFS 指针。安装 Git LFS 后，在仓库目录执行 `git lfs install` 和 `git lfs pull`。若用的是 GitHub 的源码 ZIP，请改用上面的[试玩版 ZIP](#下载-zip)。

遇到其他问题，欢迎在 [Issues](https://github.com/yunjiezou3-tech/valcour/issues) 留下下载方式、章节、所在房间、复现步骤、Mac 芯片和 macOS 版本。涉及解谜答案时，请在标题里标注「剧透」。

## 开发与素材授权

游戏使用 Blender 和 Godot 4.5.1 制作，采用 Forward+ 与 Metal 渲染。工程入口为 [game/project.godot](game/project.godot)，构建和测试步骤见[开发说明](DEVELOPMENT.md)。

引擎、字体、材质与音效的署名和许可见 [licenses](licenses/)。也可以在访达中右键点击应用，选择「显示包内容」，进入 `Contents/Resources/Licenses/` 查阅。
