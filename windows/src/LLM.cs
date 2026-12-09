using static EveryAI.L10n;
// 文字处理：OpenAI 兼容 /chat/completions（默认 DeepSeek；可选 OpenRouter 免费模型，失败自动换 DeepSeek）
using System;
using System.Net.Http;
using System.Net.Http.Headers;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Threading.Tasks;

namespace EveryAI
{
    internal static class LLM
    {
        public static string LastVia = "";
        static readonly HttpClient http = new HttpClient();

        public static async Task<string> Chat(string system, string user)
        {
            var s = Settings.Current;
            if (s.Provider == Provider.OpenRouter && Settings.OpenRouterKey.Length > 0)
            {
                try
                {
                    var r = await Call("https://openrouter.ai/api/v1", Settings.OpenRouterKey, s.OrModel, system, user, 25);
                    LastVia = T("OpenRouter 免费"); return r;
                }
                catch (Exception e)
                {
                    Log.W("OpenRouter 失败，换 DeepSeek：" + e.Message);
                    if (Settings.DeepSeekKey.Length == 0) throw;
                    var r = await Call(s.BaseUrl, Settings.DeepSeekKey, s.Model, system, user, 40);
                    LastVia = T("DeepSeek 兜底"); return r;
                }
            }
            if (Settings.DeepSeekKey.Length == 0) throw new Exception(T("还没填 AI 的 Key，去设置里填一下"));
            LastVia = "DeepSeek";
            return await Call(s.BaseUrl, Settings.DeepSeekKey, s.Model, system, user, 40);
        }

        public static async Task<string> Call(string baseUrl, string key, string model, string system, string user, int timeoutSec)
        {
            var b = baseUrl.Trim().TrimEnd('/');
            var body = new JsonObject
            {
                ["model"] = model,
                ["stream"] = false,
                ["messages"] = new JsonArray(
                    new JsonObject { ["role"] = "system", ["content"] = system },
                    new JsonObject { ["role"] = "user", ["content"] = user }),
            };
            if (b.Contains("deepseek.com")) body["thinking"] = new JsonObject { ["type"] = "disabled" };   // 关思考模式，快
            using var req = new HttpRequestMessage(HttpMethod.Post, b + "/chat/completions")
            { Content = new StringContent(body.ToJsonString(), Encoding.UTF8, "application/json") };
            req.Headers.Authorization = new AuthenticationHeaderValue("Bearer", key);
            if (b.Contains("openrouter.ai")) req.Headers.Add("X-Title", "EVERYAI");
            using var cts = new System.Threading.CancellationTokenSource(TimeSpan.FromSeconds(timeoutSec));
            var resp = await http.SendAsync(req, cts.Token);
            var txt = await resp.Content.ReadAsStringAsync();
            JsonNode j = null; try { j = JsonNode.Parse(txt); } catch { }
            if (!resp.IsSuccessStatusCode || j?["error"] != null)
            {
                var msg = j?["error"]?["message"]?.ToString() ?? (txt.Length > 200 ? txt.Substring(0, 200) : txt);
                throw new Exception(T("AI 服务出错（{0}）：{1}", (int)resp.StatusCode, msg));
            }
            var content = j?["choices"]?[0]?["message"]?["content"]?.ToString() ?? "";
            var o = Clean(content);
            if (o.Length == 0) throw new Exception(T("AI 没有返回内容"));
            return o;
        }

        static string Clean(string s)
        {
            var i = s.IndexOf("</think>", StringComparison.Ordinal);
            if (i >= 0) s = s.Substring(i + 8);
            s = s.Trim();
            if (s.StartsWith("```"))
            {
                var lines = new System.Collections.Generic.List<string>(s.Split('\n'));
                lines.RemoveAt(0);
                if (lines.Count > 0 && lines[^1].StartsWith("```")) lines.RemoveAt(lines.Count - 1);
                s = string.Join("\n", lines).Trim();
            }
            return s;
        }
    }
}
