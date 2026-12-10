# Mankai iOS 16 开发交接

## 开发起点

直接在 fork 的默认分支 `master` 开发并推送到 `origin`（itsumore/mankai）。原项目对应 `upstream`（mankai-app/mankai）。最初的真机验证基于 v0.10.0（build 218）。`13fb37d` 包含 iOS 16.0 兼容改动，包括主应用、缩略图扩展、SwiftUI 兼容层，以及 SmartGrouping 和 Upscaling 的 Core ML 模型。两个模型在迁移前用同一组测试输入做过输出比对。导航修复提交为 `37b5864`。当前分支已整合上游 v0.10.1（build 223）。

使用 Xcode 26.6，在项目根目录运行以下命令。签名沿用 13 mini 的开发团队和 bundle ID，执行构建的 Mac 需要可用的开发证书和描述文件。脚本使用仓库锁定的 Swift 包版本。

```sh
./scripts/build-ios16.sh
./scripts/package-ios16.sh
```

新打包的 IPA 输出到 `build/Mankai-0.10.1-iOS16.ipa`。迁移前在真机上验证过的 IPA、对应 dSYM、校验和及测量记录，存放在本机的 [build/verified-ios16](../build/verified-ios16/) 下。

需要向已配对的 13 mini 无线安装时，在已安装 `pymobiledevice3==11.69.1` 的 Python 环境运行 `python scripts/install-mini-wifi.py`。设备标识通过环境变量 `MANKAI_DEVICE_UDID` 或本地 Git 配置 `mankai.deviceUDID` 指定。默认安装新构建的 IPA，也可传入指定的 IPA 路径。脚本会核对设备后安装并启动应用。

## 已修复的目录导航卡死

在 iPhone 13 mini / iOS 16.0 上，进入 SMB 共享后点击 `ACGN/Comics` 会在发起子目录枚举前卡死。原版进程内存 9 秒内从 23.3 MiB 涨到 208.4 MiB。进入手机本地的空文件夹也能复现。触发点是 `FilesScreen.fileRows` 把另一个 `FilesScreen` 直接传给文件夹行的 `NavigationLink(destination:)`。修复让文件夹行传递稳定的路由值，由 `FilesTab` 的导航栈创建目标页。修复版实测能以列表和网格打开目录，连续进出后约为 26 MiB，并可逐层返回。无线 LLDB 确认子目录命中 SMB 枚举。iPhone X / iOS 15.3 的记录来自独立的 SMB 测试程序，正式应用的实机验证设备是 13 mini。[对照数据](../build/verified-ios16/evidence/mini-ab/comparison.tsv) · [断点记录](../build/verified-ios16/evidence/mini-ab/verified-lldb/debug.log)

## 下一步需求：把解压的图片目录直接当作一话阅读

用户在 NAS 上按“一话一个文件夹”保存原图，希望直接打开并翻页，保留已有的目录和文件。当前本地与 SMB 浏览支持 CBZ、CBR、EPUB、PDF、MMA。`GenericBrowsablePlugin.getEntities` 会列出子目录，并跳过没有书籍解析器的普通文件。散放的 JPG、PNG 因此不会出现在阅读器里。这项功能待开发。

建议的交互是在含图片的目录内提供“阅读本目录图片”入口。这样 `ACGN/Comics` 一类同时有图片与子目录的目录仍可继续向下浏览，也可以只读当前层的图片。按钮文案、入口位置和混合目录的最终交互可在实现时调整。

建议按以下场景验收：

- NAS 的一话含 `1.jpg`、`2.png`、`10.jpg` 时，在 iOS 16 上可直接进阅读器，按 1、2、10 的顺序翻页，不要求用户重新打包图片。手机本地的同类目录也走一遍。
- 同层的子目录仍可独立进入。数据库、隐藏文件和 macOS 元数据不计入页数；空目录能正常退出。以已有 CBZ 图片扩展名清单和自然排序作为实现参考。
- 浏览大目录时只枚举当前层文件，打开阅读器后按需读取图片。用 13 mini 验证进出、来回翻页和返回时的内存，并回归混合目录、列表/网格和原有 CBZ 阅读。

实现可先检查 [目录枚举和章节/图片读取](../mankai/Services/BrowseService/GenericBrowsablePlugin.swift)、[归档图片过滤](../mankai/Services/BrowseService/Parsers/ComicArchiveSupport.swift) 和 [CBZ 页序](../mankai/Services/BrowseService/Parsers/CbzParser.swift)。目录导航沿用现有 [FilesTab 值路由](../mankai/Views/Tabs/FilesTab.swift)。
