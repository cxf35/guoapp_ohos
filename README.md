<div align="center">

<img src="ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png" width="120" alt="小果影视图标">

# 小果影视 · 鸿蒙定制版

Flutter 多端短剧 / 影视应用，支持手机、平板、电脑、电视与 HarmonyOS

[![Release](https://img.shields.io/github/v/release/cxf35/guoapp_ohos?style=flat-square&color=3d4656)](https://github.com/cxf35/guoapp_ohos/releases)
[![License](https://img.shields.io/badge/license-GPL--3.0-3d4656?style=flat-square)](LICENSE)
![Flutter](https://img.shields.io/badge/Flutter-OHOS%20SDK-02569B?style=flat-square&logo=flutter&logoColor=white)
![Platforms](https://img.shields.io/badge/platform-HarmonyOS%20%7C%20Android%20%7C%20iOS%20%7C%20Windows%20%7C%20macOS-8fa3bc?style=flat-square)

[定制功能](#本仓库定制内容) · [安装](#安装) · [站源模块](#站源模块) · [使用说明](#使用说明) · [开发](#开发与构建)

</div>

---

本项目 fork 自 [XHXYT/guoapp_ohos](https://github.com/XHXYT/guoapp_ohos)，上游为 [Xanerix/guoapp](https://github.com/Xanerix/guoapp)（原作者 [fish2018](https://github.com/fish2018)）。当前在 `xiaoguo` 分支维护，已合并上游 v2.0.7+119 的鸿蒙适配与功能更新，并在此基础上加入了一批个人定制功能。

> [!WARNING]
> 本项目处于开发阶段，不对用户数据做担保，重要数据请自行备份。

## 本仓库定制内容

### 红果播放页增强

- **真实互动数据侧栏**：红果站源模块抓取真实点赞数、收藏数、评论数，竖屏播放页右侧竖排展示（自动格式化为万 / 亿）。
- **评论列表**：点击评论入口可打开评论面板查看评论。
- **单击 / 双击操作**：单击画面显示或隐藏播放控件，控件 3 秒后自动隐藏；双击画面播放 / 暂停。

### 播放手势与屏幕锁定

- **屏幕锁定**：播放页新增锁定按钮，锁定后屏蔽误触，点击解锁按钮恢复控制。
- **长按倍速**：长按画面在当前倍速基础上升一档加速：`1.0× → 2.0×`、`1.5× → 2.5×`、`2.0× → 3.0×`。
- **滑动调节长按倍速**：长按后左右滑动，可在 `1.5× / 2.0× / 2.5× / 3.0× / 4.0×` 之间切换长按加速倍率，松手恢复原倍速。

### 横版封面站源适配

- 站源模块可在 `manifest.json` 中声明封面方向，例如糖心 Vlog 声明 `"coverAspect": "landscape"`。
- 横版封面按 16:9 比例显示，竖版封面保持 2:3，互不影响。
- 手机首页横版封面源调整为一排 2 个海报，竖版封面源仍是一排 3 个。
- 首页顶部「继续观看」横幅与详情页在横版封面源下改为上下排布：大封面在上、标题与信息在下，避免海报过小和顶部留白。
- 推荐、搜索、榜单、追剧 / 历史 / 下载、迷你播放条等卡片比例同步适配。

## 安装

在 [Releases](https://github.com/cxf35/guoapp_ohos/releases) 下载对应安装包，或自行构建。

| 平台 | 说明 |
| --- | --- |
| HarmonyOS 5+（arm64） | 使用 DevEco Studio 打开 `ohos` 工程并配置调试签名后构建 HAP；未签名 HAP 无法直接安装，需先签名 |
| Android / iOS / Windows / macOS | 沿用上游多端源码；其他平台可参考上游构建方式，本分支重点维护鸿蒙端 |

## 站源模块

应用本体不内置站源，站源以模块（`.zip`）形式在 **我的 › 模块** 中安装、更新和卸载，修改站源不需要重新发版。

- **在线仓库**：发现页提示没有站源时，可在 **我的 › 模块 › 在线仓库** 安装红果等站源。
- **手动安装**：在 **我的 › 模块 › 手动** 选择本地 `.zip` 模块，或填写模块 zip 下载地址。
- **配套模块**：本分支的定制功能需要配套新版模块，例如红果互动数据模块 `hongguo-1.0.14`、横版封面模块 `tangxin-1.0.1`（糖心 Vlog），按需单独安装。
- **HGhubX 订阅源**：糖心 Vlog、黄果等 HGhubX 订阅源已按小果 JS 模块格式适配，可作为普通模块安装。

### `coverAspect` 字段

站源模块的 `manifest.json` 可选声明封面方向：

```json
{
  "id": "tangxin",
  "name": "糖心Vlog",
  "version": "1.0.1",
  "coverAspect": "landscape"
}
```

- `"landscape"` / `"horizontal"`：横版 16:9 封面。
- `"portrait"` / `"vertical"` 或省略：竖版 2:3 封面。
- 传入其他非法值会在安装模块时报错。

## 使用说明

### 手机播放页手势

| 操作 | 效果 |
| --- | --- |
| 单击画面 | 显示 / 隐藏播放控件，3 秒后自动隐藏 |
| 双击画面 | 播放 / 暂停（红果播放页） |
| 长按画面 | 在当前倍速基础上加速 1 档（1.0×→2.0×、1.5×→2.5×、2.0×→3.0×） |
| 长按后左右滑动 | 切换长按加速倍率（1.5×、2.0×、2.5×、3.0×、4.0×） |
| 点击锁定按钮 | 锁定屏幕防止误触，再次点击解锁 |
| 点击右侧互动栏 | 红果播放页显示真实点赞、收藏、评论数据，点击评论查看评论列表 |

### 首次打开

1. 逐条勾选使用条款，等待 15 秒后继续。
2. 默认只有「管理员」用户，不设密码。
3. 打开 **发现**，按提示到 **我的 › 模块** 安装站源模块后开始使用。

### 备份与常见问题

- **备份**：**设置 › 诊断** 可导出 / 恢复用户、追剧、观看记录、偏好设置和已安装站源列表；已下载视频需单独备份。
- **站源加载失败**：下拉刷新，或在 **设置 › 代理** 切换直连 / 手动代理后重试；也可检查模块是否有更新。
- **有声音没画面**：在 **设置 › 播放 › 解码方式** 切换兼容模式。
- **反馈问题**：请注明应用版本（**设置 › 关于**）、设备、站源和复现步骤；播放问题附上 **设置 › 诊断 › 播放调试日记** 中的日志。

## 开发与构建

构建、测试、架构说明见 [DEVELOPMENT.md](DEVELOPMENT.md)，站源模块编写见 [CONTRIBUTING.md](CONTRIBUTING.md)。

### 鸿蒙构建

依赖：

- [OpenHarmony SIG 鸿蒙 Flutter SDK](https://gitcode.com/openharmony-sig/flutter_flutter)
- DevEco Studio（含 ohos SDK、hvigor、ohpm）
- Go、Python 3.10+

首次使用 DevEco Studio 打开 `ohos` 工程，在 **File › Project Structure › Signing Configs** 勾选 **Automatically generate signature** 生成调试签名；仓库中的 `ohos/build-profile.json5` 不包含签名材料，签名文件不要提交入库。

```sh
# 一键编译 Go 核心并构建鸿蒙 HAP（产物在 dist/ohos/）
python scripts/build_ohos.py
```

常用检查：

```sh
flutter analyze --no-pub
flutter test --no-pub test/cover_aspect_test.dart test/explore_page_test.dart
```

## 致谢与许可

- 原项目：[fish2018](https://github.com/fish2018)
- 上游项目：[Xanerix/guoapp](https://github.com/Xanerix/guoapp)
- 鸿蒙适配：[XHXYT/guoapp_ohos](https://github.com/XHXYT/guoapp_ohos)

本项目以 [GNU GPL v3.0](https://www.gnu.org/licenses/gpl-3.0.html) 发布，全文见 [LICENSE](LICENSE)。第三方依赖遵循各自许可证。

## 免责声明

- 本项目仅供个人学习与技术研究，不收费、不提供任何付费服务，与红果短剧及其他站源运营方无任何关联。
- 应用本身不存储、不上传、不分发任何影视内容，所有内容均来自第三方站点，版权归原权利人所有。
- 站源模块由使用者自行安装，模块会访问第三方站点；请只安装可信来源的模块，由此产生的后果由使用者自行承担。
- 观看或下载的内容仅供试看与个人学习交流，请于下载后 24 小时内删除；如喜欢相关作品，请支持正版。
- 不得在任何公开平台宣传、分享本应用及其安装包、下载链接或通过本应用获取的内容。
- 站源内容中的广告、链接、二维码等均由第三方提供，请自行鉴别真伪；因使用本项目产生的一切后果由使用者自行承担。
- 如不同意以上条款，请立即停止使用并卸载本应用。