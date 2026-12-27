// 编译前的出厂检查：重新生成 NOTICE、章程指纹和法律文件，核对各处版本号，再跑 Charter 的检查，不通过就停。
// 用法：node tools/charter-check.js（install.sh 和 make_dmg.sh 会自动先跑）
// 法律文件从 CREADUCK-API 的 Resources/legal 取；放在别处时用环境变量 LEGAL_DIR 指定
const fs = require('fs'), path = require('path');
const root = path.join(__dirname, '..'), at = (...p) => path.join(root, ...p);
const charter = require('./charter.js');
const legalDir = process.env.LEGAL_DIR || at('../CreaDuckAPI/Resources/legal');
const cdk = process.env.CDK_AI || at('../CreaDuckKit/js/creaduck-ai.js');

const c = JSON.parse(fs.readFileSync(at('charter.json'), 'utf8'));
fs.writeFileSync(at('NOTICE'), charter.notice(c));
fs.rmSync(at('legal'), { recursive: true, force: true });
charter.bundleLegal(c, legalDir, at('legal'));

// Info.plist 写在 install.sh 里，指纹自动写进去
const sha = charter.fingerprint(c), file = at('install.sh');
let sh = fs.readFileSync(file, 'utf8');
const plist = (k) => (sh.match(new RegExp(`<key>${k}</key><string>([^<]*)</string>`)) || [])[1];
if (plist('CreaDuckCharterSHA256') !== sha) {
  sh = sh.replace(/(<key>CreaDuckCharterSHA256<\/key><string>)[^<]*/, `$1${sha}`);
  fs.writeFileSync(file, sh);
}
const warnings = [], errors = charter.validate(c, { root, legalDir, cdk, warnings });
if (plist('CreaDuckCharterSHA256') !== sha) errors.push({ message: 'install.sh 的 Info.plist 里没有 CreaDuckCharterSHA256' });
if (plist('CFBundleIdentifier') !== c.app.id) errors.push({ message: `charter.json 的软件编号 ${c.app.id} 和 Info.plist 的不一致` });
if (plist('CFBundleShortVersionString') !== c.app.version) errors.push({ message: `charter.json 的版本 ${c.app.version} 和 Info.plist 的 ${plist('CFBundleShortVersionString')} 不一致` });
for (const [key, src] of [['CreaDuckKit', 'CreaDuckKit'], ['CreaDuckInduction', 'Induction'], ['CreaDuckCharter', 'Charter'], ['CreaDuckAdslot', 'Adslot']]) {
  const v = (fs.readFileSync(at('Sources', src + '.swift'), 'utf8').match(/static let version = "([^"]+)"/) || [])[1];
  if (!v || plist(key) !== v) errors.push({ message: `Info.plist 的 ${key} 写的是 ${plist(key)}，实际是 ${v}` });
}
if (charter.VERSION !== plist('CreaDuckCharter')) errors.push({ message: `tools/charter.js 是 ${charter.VERSION}，和 Charter.swift 不一致` });
warnings.forEach((w) => console.warn('! ' + w.message));
errors.forEach((e) => console.error('✗ ' + e.message));
if (errors.length) process.exit(1);
console.log(`✓ ${c.app.name} ${c.app.version} 出厂检查通过，章程指纹 ${sha}`);
