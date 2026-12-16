# Rex iOS 壳

原生壳 App:全屏 WKWebView 加载 https://rex.jane77u.gq/,
网页切主题时通知原生层,状态栏文字黑白同步切换(无 PWA 的 0.4 秒染色延迟)。
登录 cookie 持久保存;站外链接用系统浏览器打开。

## 云打包(GitHub Actions)

仓库里需要有 `.github/workflows/build-ipa.yml`(内容见同目录 `build-ipa.yml`,
该文件须由仓库主人在 GitHub 网页手动添加,App 集成无 workflow 写权限)。

添加后:仓库 Actions 页 → Build Rex Hub IPA → Run workflow,
跑完在该次运行页面底部下载 `RexHub-ipa` 产物,解压得 `RexHub.ipa`(未签名)。

## 安装

未签名 IPA 用 AltStore / SideStore 以自己的 Apple ID 签名安装;
免费账号签名 7 天过期,到期在 AltStore/SideStore 里续签。


