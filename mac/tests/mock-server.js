// 合成数据的假中转站，只用于测试（不连真实服务器、不含真实账号）
// 用法：node tests/mock-server.js 8790
const http = require('http');

const KEY = 'sk-test-0000';
const MODELS = {
  chat: [
    { id: 'demo-chat-pro', vendor: 'demo', vendor_name: '示例厂商', recommended: false },
    { id: 'demo-chat-flash', vendor: 'demo', vendor_name: '示例厂商', recommended: true, pick: { chat: 'balanced' } },
    { id: 'deepseek-demo-flash', vendor: 'deepseek', vendor_name: 'DeepSeek' },
    { id: 'other-lite', vendor: 'other2', vendor_name: '厂商二' },
    { id: 'other-max', vendor: 'other2', vendor_name: '厂商二' },
    { id: 'other-flash', vendor: 'other2', vendor_name: '厂商二' },
    { id: 'rank-a', vendor: 'ranked', vendor_name: '排第一', rank: { chat: 1 }, pick: { chat: 'quality' } },
    { id: 'rank-b', vendor: 'ranked', vendor_name: '排第一', rank: 1, pick: { chat: 'cheap' } },
  ],
  stt: [
    { id: 'demo-asr-realtime', vendor: 'demo', vendor_name: '示例厂商' },
    { id: 'demo-asr-async', vendor: 'demo', vendor_name: '示例厂商' },
    { id: 'demo-asr-file', vendor: 'demo', vendor_name: '示例厂商' },
    { id: 'demo-asr-tagged', vendor: 'demo', vendor_name: '示例厂商', solutions: ['sttRealtime'] },
  ],
  stt_rt: [{ id: 'demo-rt-v1', vendor: 'demo', vendor_name: '示例厂商', solutions: ['sttRealtime'], recommended: true }],
  omni: [{ id: 'demo-vl-plus', vendor: 'demo', vendor_name: '示例厂商', solutions: ['omni'] }, { id: 'demo-omni-flash', vendor: 'demo', vendor_name: '示例厂商', solutions: ['omni'] },
    { id: 'demo-omni-plus', vendor: 'demo', vendor_name: '示例厂商', solutions: ['omni', 'chat'], pick: { omni: 'quality', chat: 'cheap' } },
    { id: 'demo-omni-mid', vendor: 'demo', vendor_name: '示例厂商', solutions: ['omni'], pick: { omni: 'balanced' } },
    { id: 'demo-omni-flash-realtime', vendor: 'demo', vendor_name: '示例厂商', solutions: ['omni'] }],   // 老中转站：实时对话模型混在 omni 里
  realtime: [{ id: 'demo-voice-realtime', vendor: 'qwen', vendor_name: '千问', solutions: ['voiceChat'], pick: { voiceChat: 'balanced' } }],   // 新中转站
  image: [{ id: 'demo-seedream-flash', vendor: 'doubao', vendor_name: '豆包', type: 'image' }, { id: 'demo-seedream-pro', vendor: 'doubao', vendor_name: '豆包', type: 'image' }],
  tts: [{ id: 'demo-tts', vendor: 'demo', vendor_name: '示例厂商', recommended: true, voices: ['v1', { id: 'v2' }], default_voice: 'v1' }],
};

let polls = 0, SUB = true;
let lastStart = {};
let revoked = false;
let spent = 0;
// CREADUCK-API 联动：hub 密钥（client = CREADUCK-API）和它换发的软件密钥
const emails = { 'sk-hub-a': 'a@example.com', 'sk-hub-b': 'b@example.com', 'sk-own': 'other@example.com', 'sk-own-2': 'other@example.com', 'sk-hub-404': 'c@example.com', 'sk-voice': 'voice@example.com' };
const hubKeys = new Set(['sk-hub-a', 'sk-hub-b', 'sk-hub-404']);
const dead = new Set();
let issued = 0;
const lastIssued = {};   // email|client|scene → key（同一用户 + client + scene 再签发时停用旧的）   // 每次经中转站调用模型扣 0.5，用来测试调用后自动刷新积分
const seen = [];

function json(res, code, obj) { res.writeHead(code, { 'Content-Type': 'application/json' }); res.end(JSON.stringify(obj)); }

const server = http.createServer((req, res) => {
  res.setHeader('Connection', 'close');   // 每次回应后断开：很多请求一起发时，系统网络库复用连接偶尔会丢请求（-1005），和软件无关
  let body = [];
  req.on('data', (c) => body.push(c));
  req.on('end', () => {
    body = Buffer.concat(body);
    const url = new URL(req.url, 'http://x');
    const bearer = (req.headers.authorization || '').replace(/^Bearer /, '');
    const auth = (bearer === KEY && !revoked) || (!!emails[bearer] && !dead.has(bearer));
    seen.push(`${req.method} ${url.pathname}`);
    if (url.pathname === '/_sub') { SUB = url.searchParams.get('on') === '1'; return json(res, 200, { on: SUB }); }   // EVERYAI 测试用：切换订阅
    if (url.pathname === '/_seen') return json(res, 200, { seen });
    if (url.pathname === '/_voice') return json(res, 200, { sessions: voiceSeen });   // 测试用：实时对话收到的事件
    if (url.pathname === '/_dead') return json(res, 200, { dead: [...dead] });   // 测试用：被作废的联动密钥
    if (url.pathname === '/_start') return json(res, 200, lastStart);   // 测试用：看 connect 发给 /device/start 的内容
    if (url.pathname === '/device/start') {
      const b = JSON.parse(body.toString() || '{}');
      if (b.return_url && !/^[a-z][a-z0-9+.-]*:\/\/connected$/.test(b.return_url)) return json(res, 400, { detail: 'bad return_url' });
      polls = 0; revoked = false; spent = 0; lastStart = b;
      return json(res, 200, { device_code: 'dev-1', user_code: 'ABCD-1234', verify_url: 'http://127.0.0.1/verify?c=ABCD-1234', interval: 1, expires_in: 30 });
    }
    if (url.pathname === '/device/poll') {
      polls += 1;
      if (polls < 2) return json(res, 200, { status: 'pending' });
      return json(res, 200, { status: 'ok', api_key: KEY, email: 'tester@example.com', topup_url: 'http://127.0.0.1/topup',
        ...(lastStart.plans ? { plan: lastStart.default_plan || lastStart.plans[0].id, models: { chat: 'demo-chat-pro', sttFile: 'custom' } } : { model: '' }) });   // 新中转站：没传 plans 时 model 为空
    }
    if (url.pathname.startsWith('/custom/')) {
      if (req.headers.authorization !== 'Bearer custom-key' && req.headers['x-api-key'] !== 'custom-key') return json(res, 401, { error: { message: 'bad custom key' } });
      if (url.pathname.endsWith('/models')) return json(res, 200, { data: [{ id: 'c-1' }, { id: 'c-2' }] });
      if (url.pathname.endsWith('/messages')) { const b = JSON.parse(body.toString()); return json(res, 200, { content: [{ type: 'text', text: `anthropic:${b.model}:${b.system}:${b.messages[0].content}` }] }); }
      if (url.pathname.endsWith('/chat/completions')) { const b = JSON.parse(body.toString()); if (b.messages[1].content === 'drop') return req.socket.destroy(); return json(res, 200, { choices: [{ message: { content: `custom:${b.model}:${b.messages[1].content}` } }] }); }
      if (url.pathname.endsWith('/audio/transcriptions')) return json(res, 200, { text: 'custom-stt' });
    }
    if (!url.pathname.startsWith('/v1/')) return json(res, 404, { detail: 'not found' });
    if (!auth) return json(res, 401, { error: { message: 'invalid key' } });
    const p = url.pathname.slice(3);
    if (p === '/account/app-key') {
      if (!hubKeys.has(bearer)) return json(res, 403, { detail: 'only CREADUCK-API keys' });
      if (bearer === 'sk-hub-404') return json(res, 404, { detail: 'Not Found' });   // 模拟线上 app-key 还没上线
      const b = JSON.parse(body.toString() || '{}');
      if (b.client === 'CREADUCK-API') return json(res, 400, { detail: 'bad client' });
      const slot = `${emails[bearer]}|${b.client}|${b.scene}`;
      if (lastIssued[slot]) dead.add(lastIssued[slot]);
      const k = `sk-app-${++issued}`; emails[k] = emails[bearer]; lastIssued[slot] = k;
      return json(res, 200, { status: 'ok', api_key: k, email: emails[bearer], key_display: 'sk-app…', vendor: b.vendor, topup_url: 'http://127.0.0.1/topup' });
    }
    if (p === '/account' && bearer !== KEY) return json(res, 200, { ...(bearer === 'sk-voice' ? { subscription: { active: true, plan: '年付', expires_at: '2027-12-26T00:00:00Z' } } : {}), email: emails[bearer], available: 7, low_balance: false, topup_url: 'http://127.0.0.1/topup' });
    if (p === '/account') return json(res, 200, { subscription: { active: SUB, plan: '年付', expires_at: '2027-12-26T00:00:00Z' }, email: 'tester@example.com', available: 12.5 - spent, low_balance: false, topup_url: 'http://127.0.0.1/topup' });
    if (p === '/account/revoke') { if (bearer === KEY) revoked = true; else dead.add(bearer); return json(res, 200, { ok: true }); }
    if (p === '/models') {
      const t = url.searchParams.get('type') || 'chat';
      return json(res, 200, { data: (MODELS[t] || []).map((m) => ({ type: t, description: '', ...m })) });
    }
    if (p === '/images/generations') {
      const b = JSON.parse(body.toString() || '{}');
      if (!b.prompt) return json(res, 400, { error: { message: 'prompt required' } });
      if (b.prompt === 'not-open') return json(res, 404, { error: { code: 'ModelNotOpen', message: 'Your account has not activated the model.' } });   // 上游模型没开通
      if (b.prompt === 'slow-image') { setTimeout(() => json(res, 200, { model: b.model, data: [{ url: 'http://127.0.0.1/img/slow.png' }] }), 1500); return; }   // 生成要等很久、一次性返回
      if (b.prompt === 'slow') { setTimeout(() => json(res, 200, { model: b.model, data: [] }), 1500); return; }   // 测超时和取消
      spent += 0.5;
      const n = b.n || 1;
      return json(res, 200, { model: b.model, data: Array.from({ length: n }, (_, i) => b.response_format === 'b64_json' ? { b64_json: 'aW1n', size: b.size || '2048x2048' } : { url: `http://127.0.0.1/img/${i}.png?ref=${b.image ? 1 : 0}`, size: b.size || '2048x2048' }), usage: { generated_images: n } });
    }
    if (p === '/chat/completions' || p === '/audio/transcriptions' || p === '/audio/speech') spent += 0.5;
    if (p === '/chat/completions') {
      const b = JSON.parse(body.toString());
      const user = b.messages[b.messages.length - 1].content;
      const thinkingOff = b.thinking && b.thinking.type === 'disabled';
      if (Array.isArray(user) && /omni/.test(b.model) && !String(user[0].input_audio.data).startsWith('data:')) return json(res, 400, { error: { message: 'The provided URL does not appear to be valid.' } });
      const sse = (x) => `data: ${JSON.stringify({ choices: [{ delta: { content: x } }] })}\n\n`;
      if (user === 'drop') return req.socket.destroy();   // 收到请求但不回就断线（-1005）
      if (user === 'stall') {   // 中途断流：发一段后不再发也不断开（1.12.1）
        if (b.stream) { res.writeHead(200, { 'Content-Type': 'text/event-stream' }); res.write(sse('半句')); }
        else { res.writeHead(200, { 'Content-Type': 'application/json' }); res.write('{"choices":[{"message":'); }
        return;
      }
      if (user === 'slow-long' && b.stream) {   // 正常的长回答：每 300 毫秒一段，共约 2.4 秒
        res.writeHead(200, { 'Content-Type': 'text/event-stream' });
        let i = 0; const tick = setInterval(() => { res.write(sse(String(i))); if (++i === 8) { clearInterval(tick); res.end('data: [DONE]\n\n'); } }, 300);
        return;
      }
      if (b.stream) {
        res.writeHead(200, { 'Content-Type': 'text/event-stream' });
        for (const piece of ['[', b.model, '] ', user]) res.write(`data: ${JSON.stringify({ choices: [{ delta: { content: piece } }] })}\n\n`);
        return res.end('data: [DONE]\n\n');
      }
      return json(res, 200, { choices: [{ message: { content: `<think>x</think>[${b.model}${thinkingOff ? ',nothink' : ''}] ${typeof user === 'string' ? user : 'audio'}` } }] });
    }
    if (p === '/audio/transcriptions') {
      const s = body.toString('latin1');
      const model = (s.match(/name="model"\r\n\r\n([^\r]+)/) || [])[1];
      return json(res, 200, { text: ` 合成识别结果 (${model}, ${body.length > 100 ? 'audio' : 'empty'}) ` });
    }
    if (p === '/audio/speech') { res.writeHead(200, { 'Content-Type': 'audio/mpeg' }); return res.end(Buffer.from('ID3FAKE')); }
    return json(res, 404, { detail: 'not found' });
  });
});
server.on('upgrade', (req, sock) => voiceChat(req, sock));
server.listen(Number(process.argv[2] || 8790), '127.0.0.1', () => console.log('mock ready'));

// ---------- 实时语音对话 /v1/realtime/chat（极简 WebSocket，只处理文本帧） ----------
const voiceSeen = [];
function voiceChat(req, sock) {
  const url = new URL(req.url, 'http://x');
  if (url.pathname !== '/v1/realtime/chat') return sock.destroy();
  const accept = require('crypto').createHash('sha1').update(req.headers['sec-websocket-key'] + '258EAFA5-E914-47DA-95CA-C5AB0DC85B11').digest('base64');
  sock.write('HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Accept: ' + accept + '\r\n\r\n');
  const out = (obj) => {
    const d = Buffer.from(JSON.stringify(obj)); let h;
    if (d.length < 126) h = Buffer.from([0x81, d.length]);
    else if (d.length < 65536) { h = Buffer.alloc(4); h[0] = 0x81; h[1] = 126; h.writeUInt16BE(d.length, 2); }
    else { h = Buffer.alloc(10); h[0] = 0x81; h[1] = 127; h.writeBigUInt64BE(BigInt(d.length), 2); }
    sock.write(Buffer.concat([h, d]));
  };
  const bye = () => { try { sock.write(Buffer.from([0x88, 0])); sock.end(); } catch {} };
  const bearer = (req.headers.authorization || '').replace(/^Bearer /, '');
  if (!((bearer === KEY && !revoked) || (!!emails[bearer] && !dead.has(bearer)))) { out({ type: 'error', error: { code: 'invalid_api_key', message: 'invalid key' } }); return bye(); }
  const log = { model: url.searchParams.get('model'), events: [], audioBytes: 0 }; voiceSeen.push(log);
  const answer = () => {
    out({ type: 'response.created' });
    out({ type: 'response.audio_transcript.delta', delta: '你好' });
    out({ type: 'response.audio.delta', delta: Buffer.from([1, 2, 3, 4]).toString('base64') });
    out({ type: 'response.audio_transcript.done', transcript: '你好呀' });
    out({ type: 'response.done' });
  };
  const allowed = new Set(['session.update', 'input_audio_buffer.append', 'input_audio_buffer.commit', 'input_audio_buffer.clear', 'conversation.item.create', 'response.create', 'response.cancel', 'relay.end']);
  const handle = (e) => {
    log.events.push(e.type);
    if (!allowed.has(e.type)) return out({ type: 'error', error: { code: 'event_not_allowed', message: e.type } });
    if (e.type === 'session.update') { log.session = e.session; return out({ type: 'session.updated', session: e.session }); }
    if (e.type === 'input_audio_buffer.append') { const n = Buffer.from(e.audio || '', 'base64').length; if (!log.audioBytes) out({ type: 'input_audio_buffer.speech_started' }); log.audioBytes += n; return; }
    if (e.type === 'input_audio_buffer.commit') { out({ type: 'conversation.item.input_audio_transcription.delta', delta: '你' }); out({ type: 'conversation.item.input_audio_transcription.completed', transcript: '你好' }); return answer(); }
    if (e.type === 'response.create') return answer();
    if (e.type === 'relay.end') { spent += 0.032; out({ type: 'relay.done', usage: { text_in: 10, audio_in: 20, text_out: 5, audio_out: 30 }, credits: 0.032 }); return bye(); }
  };
  let buf = Buffer.alloc(0);
  sock.on('data', (chunk) => {
    buf = Buffer.concat([buf, chunk]);
    for (;;) {
      if (buf.length < 2) return;
      const op = buf[0] & 0x0f, masked = buf[1] & 0x80; let len = buf[1] & 0x7f, off = 2;
      if (len === 126) { if (buf.length < 4) return; len = buf.readUInt16BE(2); off = 4; }
      else if (len === 127) { if (buf.length < 10) return; len = Number(buf.readBigUInt64BE(2)); off = 10; }
      const mask = masked ? buf.slice(off, off + 4) : null; if (masked) off += 4;
      if (buf.length < off + len) return;
      const data = Buffer.from(buf.slice(off, off + len)); buf = buf.slice(off + len);
      if (mask) for (let i = 0; i < data.length; i++) data[i] ^= mask[i % 4];
      if (op === 8) return bye();
      if (op === 9) { sock.write(Buffer.from([0x8a, 0])); continue; }
      if (op === 1) { try { handle(JSON.parse(data.toString('utf8'))); } catch {} }
    }
  });
  sock.on('error', () => {});
  setTimeout(() => out({ type: 'session.created', session: { id: 'sess_1' } }), 20);
}
