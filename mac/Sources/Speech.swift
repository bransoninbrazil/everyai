// 录音 + 语音转文字：macOS 自带识别（能本机就本机）
import Foundation
import AVFoundation
import Speech

final class SpeechRecorder {
    private var engine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var recognizer: SFSpeechRecognizer?
    private let lock = NSLock()
    private var text = ""
    private var finished = false
    private(set) var running = false

    var onPartial: ((String) -> Void)?
    var onLevel: ((Float) -> Void)?

    static func requestPermissions(_ done: @escaping () -> Void) {
        AVCaptureDevice.requestAccess(for: .audio) { a in
            Log.w("麦克风授权：\(a)")
            SFSpeechRecognizer.requestAuthorization { st in
                Log.w("语音识别授权：\(st.rawValue)（3=已允许）")
                DispatchQueue.main.async(execute: done)
            }
        }
    }
    static var micOK: Bool { AVCaptureDevice.authorizationStatus(for: .audio) == .authorized }
    static var speechOK: Bool { SFSpeechRecognizer.authorizationStatus() == .authorized }

    // 长录音：系统识别在停顿后或约 1 分钟会结束一段，这里把每段接起来，并自动开下一段
    private var committed = ""      // 已经结束的段
    private var current = ""        // 正在识别的这段
    private var gen = 0             // 第几段，旧段的回调忽略
    static let maxSeconds: Double = 60
    private(set) var startedAt = Date()
    private var pcm = Data()

    /// 最近一次录音的 WAV（16k 单声道），录音太短返回 nil
    var lastWAV: Data? {
        let p = lock.withLock { pcm }
        guard p.count > 16000 else { return nil }   // 不到 0.5 秒
        var h = Data()
        func u32(_ v: UInt32) { var x = v.littleEndian; h.append(Data(bytes: &x, count: 4)) }
        func u16(_ v: UInt16) { var x = v.littleEndian; h.append(Data(bytes: &x, count: 2)) }
        h.append("RIFF".data(using: .ascii)!); u32(UInt32(36 + p.count)); h.append("WAVE".data(using: .ascii)!)
        h.append("fmt ".data(using: .ascii)!); u32(16); u16(1); u16(1); u32(16000); u32(32000); u16(2); u16(16)
        h.append("data".data(using: .ascii)!); u32(UInt32(p.count))
        return h + p
    }

    private func joined() -> String {
        let a = committed.trimmingCharacters(in: .whitespaces), b = current.trimmingCharacters(in: .whitespaces)
        if a.isEmpty { return b }
        if b.isEmpty { return a }
        let sep = "，。！？,.!? ".contains(a.last!) ? "" : "，"
        return a + sep + b
    }

    private func commitCurrent() {
        let c = current.trimmingCharacters(in: .whitespaces)
        if !c.isEmpty {
            let a = committed.trimmingCharacters(in: .whitespaces)
            committed = a.isEmpty ? c : a + ("，。！？,.!? ".contains(a.last!) ? "" : "，") + c
        }
        current = ""
    }

    func start(locale: String) throws {
        guard !running else { return }
        lock.withLock { text = ""; committed = ""; current = ""; finished = false }

        let rec = SFSpeechRecognizer(locale: Locale(identifier: locale)) ?? SFSpeechRecognizer()
        guard let rec, rec.isAvailable else { throw NSError(domain: "EVERYAI", code: 1, userInfo: [NSLocalizedDescriptionKey: T("语音识别现在不可用")]) }
        recognizer = rec

        engine = AVAudioEngine()
        let input = engine.inputNode
        let fmt = input.outputFormat(forBus: 0)
        guard fmt.sampleRate > 0, fmt.channelCount > 0 else {
            throw NSError(domain: "EVERYAI", code: 2, userInfo: [NSLocalizedDescriptionKey: T("找不到可用的麦克风")])
        }
        input.removeTap(onBus: 0)
        // 同时录一份 16k 单声道 WAV，给 Pro / Ultra 上传用
        let wavFmt = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: 16000, channels: 1, interleaved: true)!
        let conv = AVAudioConverter(from: fmt, to: wavFmt)
        lock.withLock { pcm = Data() }
        input.installTap(onBus: 0, bufferSize: 1024, format: fmt) { [weak self] buf, _ in
            guard let self else { return }
            self.lock.withLock { self.request }?.append(buf)
            if let conv {
                let cap = AVAudioFrameCount(Double(buf.frameLength) * 16000 / fmt.sampleRate) + 64
                if let out = AVAudioPCMBuffer(pcmFormat: wavFmt, frameCapacity: cap) {
                    var fed = false
                    var err: NSError?
                    conv.convert(to: out, error: &err) { _, status in
                        if fed { status.pointee = .noDataNow; return nil }
                        fed = true; status.pointee = .haveData; return buf
                    }
                    if let p = out.int16ChannelData?[0], out.frameLength > 0 {
                        let d = Data(bytes: p, count: Int(out.frameLength) * 2)
                        self.lock.withLock { self.pcm.append(d) }
                    }
                }
            }
            if let ch = buf.floatChannelData?[0] {
                let n = Int(buf.frameLength); var sum: Float = 0
                for i in stride(from: 0, to: n, by: 4) { sum += ch[i] * ch[i] }
                let rms = sqrt(sum / Float(max(n / 4, 1)))
                self.onLevel?(min(rms * 12, 1))
            }
        }
        startTask()
        engine.prepare()
        try engine.start()
        startedAt = Date()
        running = true
    }

    private func startTask() {
        guard let rec = recognizer else { return }
        let req = SFSpeechAudioBufferRecognitionRequest()
        req.shouldReportPartialResults = true
        req.addsPunctuation = true
        req.contextualStrings = Vocab.shared.contextual   // 你手动加的人名、专有词优先认
        if rec.supportsOnDeviceRecognition { req.requiresOnDeviceRecognition = true }
        let myGen: Int = lock.withLock { gen += 1; request = req; finished = false; return gen }

        task = rec.recognitionTask(with: req) { [weak self] result, error in
            guard let self else { return }
            var restart = false
            self.lock.lock()
            guard myGen == self.gen else { self.lock.unlock(); return }
            if let r = result {
                let new = r.bestTranscription.formattedString
                // 识别器中途从头开始了（新的一句）：把上一句存起来，别被覆盖
                if !self.current.isEmpty, new.count < self.current.count / 2,
                   !self.current.hasPrefix(String(new.prefix(2))) {
                    self.commitCurrent()
                }
                self.current = new
                if r.isFinal { self.commitCurrent(); self.finished = true; restart = self.running }
            }
            if let error {
                Log.w("识别回调错误：\(error.localizedDescription)")
                self.commitCurrent(); self.finished = true; restart = self.running
            }
            let t = self.joined()
            self.text = t
            self.lock.unlock()
            if result != nil { self.onPartial?(t) }
            // 还在录：接着开下一段，后面的话不会丢
            if restart { Log.w("识别分段，接着录"); DispatchQueue.main.async { if self.running { self.startTask() } } }
        }
    }

    /// 停止录音，等最终结果（最多约 2.5 秒）
    func stop() async -> String {
        guard running else { return "" }
        running = false
        engine.stop()
        engine.inputNode.removeTap(onBus: 0)
        engine.reset()
        engine = AVAudioEngine()   // 彻底放掉麦克风：蓝牙耳机（AirPods）才会马上退出通话模式，不会到退出软件时音量才跳
        lock.withLock { request }?.endAudio()
        for _ in 0..<50 {
            if lock.withLock({ finished }) { break }
            try? await Task.sleep(nanoseconds: 50_000_000)
        }
        task?.cancel(); task = nil
        return lock.withLock { () -> String in
            commitCurrent(); request = nil
            return joined()
        }.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func cancel() {
        guard running else { return }
        running = false
        engine.stop()
        engine.inputNode.removeTap(onBus: 0)
        engine.reset()
        engine = AVAudioEngine()   // 彻底放掉麦克风：蓝牙耳机（AirPods）才会马上退出通话模式，不会到退出软件时音量才跳
        task?.cancel(); task = nil
        lock.withLock { request = nil }
    }
}
