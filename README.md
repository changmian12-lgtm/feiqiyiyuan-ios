# 废弃医院（iOS）

手绘风恐怖探索小游戏，SwiftUI 原生开发。

- 系统要求：iOS 16.0 及以上，iPhone / iPad 都能装
- 版本：1.0（build 1）
- 包名（Bundle ID）：`com.man.feiqiyiyuan`

## 先说清楚：这条路是怎么走的

自己没有 Mac，也能装到自己 iPhone 上，分三步：

1. **把代码放到 GitHub**（免费，手机浏览器就能建仓库）；
2. **GitHub Actions 用它的 Mac 机器免费帮你编译**，产出一个 IPA 文件；
3. **在电脑上用 Sideloadly（或爱思助手）拿你自己的 Apple ID 给这个 IPA 签名，再装进 iPhone。**

几个实话，动手前先知道：

- GitHub 编译出来的 IPA 是**未签名**的。苹果不允许未签名的 App 直接安装，所以**不能**在 iPhone 上点一下就装，必须经过第 3 步签名。
- 第 3 步**需要一台电脑**（Windows 就行，不用 Mac）+ 数据线。只有手机、没有电脑，这条路走不完。
- 免费 Apple ID 签的名**只有 7 天**。7 天后 App 打不开（图标变灰或提示不可用），连电脑重新签一次就好，**存档不会丢**（前提是别把 App 删掉、用同一个 Apple ID）。这是苹果对免费账号的限制，绕不开；想一年不用管，要么付费开发者账号 99 美元/年，要么买别人的证书（不推荐，随时被苹果封）。
- 全程不用越狱，不用付费，不用上架 App Store。

---

## 文件结构

上传到 GitHub 后，仓库根目录应该长这样（**最外层直接就是这些，不要再多套一层文件夹**）：

```
.github/
  workflows/
    build-ipa.yml                  ← 自动编译的配置，少了它 Actions 里什么都没有
.gitignore
README.md
FeiQiYiYuan.xcodeproj/
  project.pbxproj
  xcshareddata/
    xcschemes/
      FeiQiYiYuan.xcscheme         ← 共享 scheme，少了它会报找不到 scheme
FeiQiYiYuan/
  FeiQiYiYuanApp.swift
  ContentView.swift
  Assets.xcassets/
    Contents.json
    AppIcon.appiconset/
      Contents.json
      icon-1024.png
```

---

## 第一步：建一个 GitHub 私有仓库（手机就能做）

1. 手机浏览器打开 `github.com`，登录（没有账号就先注册，免费，不用绑卡）。
2. 右上角点 **＋** → **New repository**。
3. **Repository name** 填 `feiqi-yiyuan`（随便起，英文和连字符就行）。
4. 选 **Private**（私有，别人看不到你的代码）。
5. 下面的 “Add a README file” 等选项**都不要勾**，保持空仓库，后面上传才不会冲突。
6. 点 **Create repository**。

### 私有仓库的免费额度够不够？

够。GitHub 免费账号的私有仓库每月有 **2000 分钟** Actions 额度，但要注意 **Mac 机器按 10 倍扣**：实际跑 1 分钟，扣 10 分钟。这个项目编译一次大约 3～6 分钟，也就是扣 30～60 分钟，一个月编译几十次没问题，偶尔改改代码完全够用。编译产物（IPA）保留 30 天自动删除，也占不了多少空间。具体额度以 GitHub 的 Settings → Billing 页面显示为准。

> 顺带一提：**公开仓库**的 Actions 是免费不限量的，但代码谁都能看。代码不介意公开的话可以选 Public，省得算额度；介意就 Private，额度也够。

---

## 第二步：把文件传上去

⚠️ **最大的坑在这里：`.github` 是以点开头的隐藏文件夹。** 在 Mac 的访达、手机的文件 App 里它默认看不见，拖拽上传时很容易漏掉。漏了它，Actions 页面就是空的，什么都不会编译。另一个坑：**GitHub 不会自动解压 zip**，把整个压缩包传上去是没用的，必须先解压、传里面的文件。

三种方法，推荐从上往下选：

### 方法 A：电脑上用 git（最稳，隐藏文件夹不会漏）

电脑装好 git（git-scm.com 下载），把项目文件夹解压好，在这个文件夹里打开终端 / 命令提示符，依次执行（把地址换成你自己的仓库地址，仓库页面绿色的 **Code** 按钮里能复制）：

```bash
git init
git add .
git commit -m "废弃医院 v1.0"
git branch -M main
git remote add origin https://github.com/你的用户名/feiqi-yiyuan.git
git push -u origin main
```

第一次 push 会让你登录 GitHub（浏览器弹窗授权，或填用户名 + Personal Access Token，注意不是登录密码）。`git add .` 会把 `.github` 一起带上，不用操心隐藏文件。以后改了代码，重复 `git add .`、`git commit -m "改了啥"`、`git push` 三行就行，每次 push 都会自动重新编译。

### 方法 B：GitHub 网页上传 + 手动补建 workflow 文件（不用装 git）

1. 电脑浏览器打开仓库页面 → **Add file** → **Upload files**。
2. 把解压出来的 `FeiQiYiYuan.xcodeproj`、`FeiQiYiYuan`、`README.md` 等**拖进去**（拖文件夹可以保持内部结构；一次拖不完可以分几次）。注意是拖这些东西本身，不要拖它们外面那层总文件夹，否则会多套一层。
   - Windows 上 `.github` 一般是看得见的（点开头在 Windows 不算隐藏），能拖就一起拖。
   - Mac 上先在访达按 **Cmd + Shift + .** 显示隐藏文件，再拖。
3. 点 **Commit changes**。
4. 如果 `.github` 没传上去，手动补建，很简单：
   - 仓库页面 → **Add file** → **Create new file**；
   - 文件名框里直接输入 `.github/workflows/build-ipa.yml`（输入斜杠时 GitHub 会自动建好文件夹）；
   - 把本项目 `.github/workflows/build-ipa.yml` 的内容整段粘贴进去；
   - 点 **Commit changes**。
5. 同理检查一下 `FeiQiYiYuan.xcodeproj/xcshareddata/xcschemes/FeiQiYiYuan.xcscheme` 在不在。网页拖拽一般不会漏它，但如果编译报 scheme 的错，先查这个文件。

手机浏览器也能上传文件，但手机上选文件夹、保持目录结构很折腾，隐藏文件夹基本选不到。**建仓库用手机，上传尽量用电脑。** 实在只有手机，就用方法 B 的第 4 步思路：一个一个文件 Create new file、输入完整路径再粘贴内容（图标 png 是二进制，粘贴不了，还得靠 Upload files）——能做，但很磨人。

### 方法 C：GitHub Desktop（不想敲命令）

电脑装 GitHub Desktop（desktop.github.com），登录 → **File → Add local repository** 选项目文件夹 → 按提示 create repository → **Publish repository**（记得勾上 Keep this code private）。隐藏文件夹同样不会漏。

---

## 第三步：在 Actions 里编译，下载 IPA

1. 仓库页面顶部点 **Actions**。
2. 左边应该能看到 **Build IPA**。如果文件是刚传上去的，它多半已经自动开始跑了（配置里写了每次 push 自动编译）；没跑的话，点 **Build IPA** → 右边 **Run workflow** → 再点绿色的 **Run workflow**。
3. 等几分钟。黄圈是正在跑，**绿勾是成功**，红叉是失败（看下面排错）。
4. 点进这次运行记录，拉到最下面 **Artifacts**，点 **FeiQiYiYuan-unsigned-ipa** 下载。
5. 下载到的是一个 **zip**，解压后里面才是 `FeiQiYiYuan-unsigned.ipa`。这一步手机上也能下载，但下一步签名在电脑上做，所以最后把 IPA 弄到电脑上（直接在电脑上下载最省事）。

---

## 第四步：用 Sideloadly 签名安装（电脑 + 数据线）

Sideloadly 是免费工具，Windows 和 Mac 都有，官网 `sideloadly.io`。

**准备（Windows 特别注意）：**

- 先装苹果官网版的 **iTunes**（和 iCloud）。**不要用微软商店（Microsoft Store）里的 iTunes**，Sideloadly 认不出来；要去苹果官网下载桌面版安装包。已经装了商店版的，先卸载再装官网版。
- 数据线把 iPhone 连上电脑，手机弹窗点**信任**，输锁屏密码。

**安装：**

1. 打开 Sideloadly，最上面应该已经识别出你的 iPhone（没识别到，先查数据线、信任弹窗、iTunes 能不能看到手机）。
2. 把 `FeiQiYiYuan-unsigned.ipa` 拖进 Sideloadly 窗口（或点图标选文件）。
3. **Apple ID** 一栏填你自己的 Apple ID 邮箱，点 **Start**。
4. 按提示输 Apple ID 密码；开了双重认证的，手机上会收到 6 位验证码，填进去。
   - 密码是交给苹果的服务器验证、用来申请你自己的免费开发者证书。介意的话，可以专门注册一个小号 Apple ID 来签名，手机本身登录的账号不用换。**不要**把密码发给任何“代签名”的人或网站。
5. 等进度走完，显示 Done，iPhone 桌面上就出现《废弃医院》了。

**手机上还要开两个开关，第一次装必做：**

1. **信任开发者**：设置 → 通用 → **VPN 与设备管理** → 在“开发者 App”下面点你的 Apple ID → **信任**。不信任的话点开 App 会提示“未受信任的开发者”。
2. **开发者模式**（iOS 16 及以上）：设置 → 隐私与安全性 → 拉到最下面 **开发者模式** → 打开 → 按提示重启手机 → 重启后弹窗点**打开**，输锁屏密码。
   - 如果设置里根本看不到“开发者模式”这一项，是正常的：先按上面装一次 App（或点一次打不开的 App），这一项才会出现，再回来打开。

然后就能玩了。

### 7 天到期了怎么办

免费签名 7 天到期后 App 打不开，但**数据还在**。处理办法：电脑连上手机，打开 Sideloadly，把同一个 IPA 再 Start 一次（**同一个 Apple ID**），签名刷新，存档保留。关键是**不要先删 App 再装**，删了存档就没了。到期前一两天顺手刷一下最省心；电脑和手机在同一 WiFi 下，Sideloadly 有时也能无线识别到手机，但不稳定，数据线最靠谱。

### 备选：爱思助手

电脑装爱思助手（i4.cn），数据线连手机，在它的**工具箱**里找 **IPA 签名**（菜单名称随版本略有不同），选“使用 Apple ID 签名”，添加你的 Apple ID 和这个 IPA，签名后安装。同样是免费 Apple ID 的 7 天签名，到期重新签，信任开发者和开发者模式那两个开关一样要开。注意只用**自己 Apple ID 签名**这个选项，别用它或别处提供的共享证书——共享证书随时被苹果吊销，还可能连累手机。

---

## 常见问题

**Actions 页面是空的 / 没有 Build IPA**
`.github/workflows/build-ipa.yml` 没传上去，或者路径不对（比如多套了一层文件夹，变成了 `项目名/.github/...`）。检查仓库根目录下有没有 `.github` 文件夹，没有就按第二步方法 B 的第 4 步手动建。workflow 文件必须在默认分支（一般是 main）上，Actions 里才看得见手动运行按钮。

**编译报 `scheme "FeiQiYiYuan" does not exist` 之类的错**
共享 scheme 没传上去。检查 `FeiQiYiYuan.xcodeproj/xcshareddata/xcschemes/FeiQiYiYuan.xcscheme` 在不在，缺了就补传这个文件。

**编译报找不到某个 .swift 文件**
文件没传全，或多套了一层文件夹。对着上面的“文件结构”逐个核对，特别注意仓库根目录直接就是 `FeiQiYiYuan.xcodeproj` 和 `FeiQiYiYuan`，中间没有别的层。

**编译报签名的错（code signing / provisioning profile）**
正常情况下不该出现：workflow 里写了 `CODE_SIGNING_ALLOWED=NO`，GitHub 上是故意不签名的。出现这种错，多半是 workflow 文件内容被改过或粘贴时丢了行，重新用本项目里的 `build-ipa.yml` 原文覆盖。

**编译失败但看不懂日志**
点进失败的那次运行 → 点红叉的那一步 → 往上翻找第一行 `error:`。把那几行复制出来发给 Muse 看，比自己猜快。

**下载的 Artifacts 是 zip，Sideloadly 不认**
先解压，拖进去的是里面的 `FeiQiYiYuan-unsigned.ipa`。

**Sideloadly 看不到手机**
换根能传数据的线（有些线只能充电）；手机上点“信任”；Windows 确认 iTunes 是苹果官网版不是商店版；重启一下 Sideloadly 和手机。

**装的时候提示 App 数量超限（3 个）**
免费 Apple ID 在一台设备上最多同时装 **3 个**自签名 App。装不下就先删掉一个不玩的自签名 App，或者换一个 Apple ID 签这个。另有每 7 天最多注册 10 个 App ID 的限制，频繁改包名重装才会碰到，正常用碰不到。

**装好了点开闪退 / 提示不可用**
先查三个开关：信任开发者、开发者模式、签名是不是过期了（超过 7 天重新签）。都不是的话，看手机系统是不是低于 iOS 16。

**Apple ID 被要求验证 / 锁定**
在手机或 icloud.com 上按苹果提示解锁，解锁后再签。别短时间内反复输错密码。

**能装到别人的 iPhone 上吗？**
能，但要用对方的电脑和对方的 Apple ID 走一遍第四步，同样 7 天一续。IPA 文件本身可以随便发，它没签名、不含你的账号信息。别把自己的 Apple ID 密码给别人。

**改了代码想更新**
新代码 push 上去（或网页上改文件后 Commit），Actions 会自动编译；下载新 IPA，用 Sideloadly 同一个 Apple ID 再装一次，覆盖安装，存档保留（包名没变就行）。

---

## 本地有 Mac 的话

直接双击 `FeiQiYiYuan.xcodeproj` 用 Xcode 打开，Signing & Capabilities 里选你自己的 Team，连手机运行即可，上面 GitHub 那几步都可以跳过。免费账号同样是 7 天。
