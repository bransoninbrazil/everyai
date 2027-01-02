# EVERYAI（Mac 版）

让每一个输入框都能和 AI 对话：五指转动选功能，按下说话，结果直接写回光标处。菜单栏软件，要 macOS 14 以上、Apple 芯片。

当前版本 0.4.4。

| 文件 | 是什么 |
|---|---|
| `Sources/` | 源码（Swift） |
| `Sources/CreaDuckKit*.swift` | CDK 1.15.2（账号、积分、选模型、调用 AI），原样复制，不在这里改 |
| `Sources/Induction.swift` | Induction 1.1.2（登记到 CREADUCK-API、程序坞归纳、更新提示） |
| `Sources/Charter.swift` | Charter 1.2.3（署名、许可、第一次打开时同意法律文件），内容写在 `charter.json` |
| `Sources/Adslot.swift` | Adslot 1.2.2（广告位，由本机 `ads.json` 总开关控制，没有这个文件就不联网；只有设置首页最下面的 `settings.banner`） |
| `charter.json`、`LICENSE`、`NOTICE`、`legal/` | 章程、AGPL-3.0 许可证、署名、法律文件，会打进安装包 |
| `creaduck-ai.json` | 软件用到哪几类 AI。改了 AI 调用要重新核对 |
| `tools/charter-check.js` | 出厂检查，编译前自动跑，不合规就停 |
| `install.sh` | 编译并装到 `/Applications`（会替换并关掉已装的 EVERYAI） |
| `make_dmg.sh` | 只打安装包，默认写到 `dist/EVERYAI.dmg`；用 `OUT=文件夹 DMG_NAME=文件名` 可以换位置 |

版本号要同时改 `charter.json` 和 `install.sh` 里的 Info.plist，出厂检查会对照。

## 数据存在哪里

- 设置：UserDefaults，`com.creaduck.everyai`（0.4.2 及以前是 `local.everyai`，第一次打开时自动接过来）
- Key、词库：`~/Library/Application Support/EVERYAI/`，Key 文件只有本人可读，不用钥匙串
- 日志：`~/Library/Logs/EVERYAI.log`

## 更新记录

- **0.4.4**（2027-01-01）：设置里加「界面全屏模式」开关（在「我的词库」下面），选「是」换回改版前的整屏竖条样式，默认「否」；首页账号卡片下面一行「AI 技术方案与模型选择」，点进去是完整的版本和每一步模型选择（和 0.4.3 同样的选项）；账号卡片加「用另一个账号登录」；在邮件里用润色、翻译、自定义档、自由档或智能推荐，结果都排成邮件格式（称呼、分段、祝语、署名），署名在「旋钮档位」页的「写邮件」里填，空着用 Mac 用户名。
- **0.4.3**（2027-01-01）：软件标识改为 com.creaduck.everyai，旧设置自动接过来（系统权限要重新给一次）；CDK 升到 1.15.2、Charter 升到 1.2.3；账号和 AI 模型整套直接放在设置首页；去掉手动粘贴 CreaDuck 密钥，只留一键登录。
- **0.4.2**（2026-12-27）：CDK 升到 1.13.0（修偶发闪退，设置页显示订阅状态，自己断开后不自动登录），Induction 升到 1.1.2；接入 Charter 1.2.2（首次打开先同意法律文件，菜单里有「关于」）和 Adslot 1.2.1（默认关闭）；加了出厂检查。 Adslot 升到 1.2.2，关掉设置窗口再打开也会重新出广告。断网、断线、连不上服务器时，用界面语言提示再试一次，不自动重发。出厂第二档从「译成葡语」改成「译成日语」，以前用过的人保留葡语档。
