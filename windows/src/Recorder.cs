using static EveryAI.L10n;
// 录音 + 语音转文字
// 默认：录成 16k 单声道 WAV，松开后交给硅基流动 SenseVoice 识别（中文准）
// 备选：Windows 自带语音识别（要在 Windows 设置里打开「联机语音识别」）
using System;
using System.IO;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using NAudio.Utils;
using NAudio.Wave;
using Windows.Media.SpeechRecognition;

namespace EveryAI
{
    internal sealed class Recorder
    {
        public event Action<string> Partial;
        public event Action<float> Level;
        public const int MaxSeconds = 60;

        WaveInEvent wave;
        MemoryStream ms;
        WaveFileWriter writer;
        SpeechEngine engine;
        bool running;

        // Windows 自带识别
        SpeechRecognizer winRec;
        readonly StringBuilder winText = new StringBuilder();
        string winHypo = "";

        static readonly HttpClient http = new HttpClient { Timeout = TimeSpan.FromSeconds(40) };

        public async Task Start()
        {
            if (running) return;
            running = true;
            engine = Settings.Current.Speech;
            if (engine == SpeechEngine.SenseVoice && !Settings.SenseVoiceSupports(Settings.Current.SpeechLanguage)) engine = SpeechEngine.Windows;
            if (engine == SpeechEngine.SenseVoice && Settings.SiliconFlowKey.Length == 0)
            {
                Log.W("没填硅基流动 Key，改用 Windows 自带识别");
                engine = SpeechEngine.Windows;
            }
            if (engine == SpeechEngine.SenseVoice) StartWave();
            else await StartWindows();
        }

        void StartWave()
        {
            ms = new MemoryStream();
            var fmt = new WaveFormat(16000, 16, 1);
            writer = new WaveFileWriter(new IgnoreDisposeStream(ms), fmt);
            wave = new WaveInEvent { WaveFormat = fmt, BufferMilliseconds = 50 };
            wave.DataAvailable += (s, e) =>
            {
                writer?.Write(e.Buffer, 0, e.BytesRecorded);
                double sum = 0; int n = e.BytesRecorded / 2;
                for (int i = 0; i < e.BytesRecorded; i += 8) { short v = BitConverter.ToInt16(e.Buffer, i); sum += (double)v * v; }
                double rms = Math.Sqrt(sum / Math.Max(n / 4, 1)) / 32768.0;
                Level?.Invoke((float)Math.Min(rms * 12, 1));
            };
            wave.StartRecording();
        }

        async Task StartWindows()
        {
            winText.Clear(); winHypo = "";
            winRec = new SpeechRecognizer(new Windows.Globalization.Language(Settings.Current.SpeechLanguage));
            winRec.Constraints.Add(new SpeechRecognitionTopicConstraint(SpeechRecognitionScenario.Dictation, "dictation"));
            var c = await winRec.CompileConstraintsAsync();
            if (c.Status != SpeechRecognitionResultStatus.Success) throw new Exception(T("Windows 语音识别不可用：") + c.Status);
            winRec.ContinuousRecognitionSession.ResultGenerated += (s, e) =>
            {
                lock (winText) { winText.Append(e.Result.Text); winHypo = ""; }
                Partial?.Invoke(Current());
            };
            winRec.HypothesisGenerated += (s, e) => { lock (winText) winHypo = e.Hypothesis.Text; Partial?.Invoke(Current()); };
            try { await winRec.ContinuousRecognitionSession.StartAsync(); }
            catch (Exception e) when ((uint)e.HResult == 0x80045509)
            {
                throw new Exception(T("Windows 语音识别要先打开：设置 › 隐私和安全性 › 语音 › 联机语音识别"));
            }
        }
        string Current() { lock (winText) return winText + winHypo; }

        /// 停止录音并拿到文字
        public async Task<string> Stop()
        {
            if (!running) return "";
            running = false;
            if (engine == SpeechEngine.SenseVoice)
            {
                var done = new TaskCompletionSource<bool>();
                wave.RecordingStopped += (s, e) => done.TrySetResult(true);
                wave.StopRecording();
                await Task.WhenAny(done.Task, Task.Delay(1000));
                wave.Dispose(); wave = null;
                writer.Flush(); writer.Dispose(); writer = null;
                var bytes = ms.ToArray(); ms = null;
                if (bytes.Length < 16000) return "";   // 不到 0.5 秒，当作没说话
                return await SenseVoice(bytes);
            }
            try { await winRec.ContinuousRecognitionSession.StopAsync(); } catch { }
            await Task.Delay(150);
            var t = Current();
            winRec.Dispose(); winRec = null;
            return t.Trim();
        }

        public void Cancel()
        {
            if (!running) return;
            running = false;
            try { wave?.StopRecording(); wave?.Dispose(); } catch { }
            wave = null; writer = null; ms = null;
            try { winRec?.ContinuousRecognitionSession.CancelAsync().AsTask().Wait(500); winRec?.Dispose(); } catch { }
            winRec = null;
        }

        static async Task<string> SenseVoice(byte[] wav)
        {
            using var form = new MultipartFormDataContent();
            var f = new ByteArrayContent(wav); f.Headers.ContentType = new MediaTypeHeaderValue("audio/wav");
            form.Add(f, "file", "audio.wav");
            form.Add(new StringContent(Settings.Current.SenseVoiceModel), "model");
            using var req = new HttpRequestMessage(HttpMethod.Post, "https://api.siliconflow.cn/v1/audio/transcriptions") { Content = form };
            req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", Settings.SiliconFlowKey);
            var resp = await http.SendAsync(req);
            var body = await resp.Content.ReadAsStringAsync();
            if (!resp.IsSuccessStatusCode) throw new Exception(T("语音识别出错（{0}）：{1}", (int)resp.StatusCode, Short(body)));
            using var doc = JsonDocument.Parse(body);
            var text = doc.RootElement.TryGetProperty("text", out var t) ? t.GetString() ?? "" : "";
            text = Regex.Replace(text, @"<\|[^|]*\|>", "").Trim();   // 去掉 <|zh|><|NEUTRAL|> 这类标签
            return text;
        }

        static string Short(string s) => s.Length > 160 ? s.Substring(0, 160) : s;
    }
}
