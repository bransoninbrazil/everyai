// 全局键鼠钩子：五指按下触控板 = 开始说话；按住右 Ctrl = 听写；右 Ctrl + ↑/↓ = 切换版本；回车 = 发出（清空版本）
using System;
using System.Runtime.InteropServices;
using System.Threading.Tasks;

namespace EveryAI
{
    internal static class Hooks
    {
        static IntPtr kbHook, msHook;
        static Native.HookProc kbProc, msProc;   // 保持引用，防止被回收
        static bool rctrlDown, gesturePress, hotkeyActive;

        const int VK_RCONTROL = 0xA3, VK_UP = 0x26, VK_DOWN = 0x28, VK_RETURN = 0x0D,
            VK_SHIFT = 0x10, VK_CONTROL = 0x11, VK_MENU = 0x12, VK_LWIN = 0x5B;

        public static void Install()
        {
            kbProc = KeyboardProc; msProc = MouseProc;
            var mod = Native.GetModuleHandle(null);
            kbHook = Native.SetWindowsHookEx(Native.WH_KEYBOARD_LL, kbProc, mod, 0);
            msHook = Native.SetWindowsHookEx(Native.WH_MOUSE_LL, msProc, mod, 0);
            Log.W($"键盘钩子 {(kbHook != IntPtr.Zero)}，鼠标钩子 {(msHook != IntPtr.Zero)}");
        }

        public static void Uninstall()
        {
            if (kbHook != IntPtr.Zero) Native.UnhookWindowsHookEx(kbHook);
            if (msHook != IntPtr.Zero) Native.UnhookWindowsHookEx(msHook);
        }

        static IntPtr MouseProc(int nCode, IntPtr wParam, IntPtr lParam)
        {
            if (nCode >= 0)
            {
                var m = Marshal.PtrToStructure<Native.MSLLHOOKSTRUCT>(lParam);
                if ((m.flags & Native.LLMHF_INJECTED) == 0)
                {
                    int msg = wParam.ToInt32();
                    bool down = msg == Native.WM_LBUTTONDOWN || msg == Native.WM_RBUTTONDOWN || msg == Native.WM_MBUTTONDOWN;
                    bool up = msg == Native.WM_LBUTTONUP || msg == Native.WM_RBUTTONUP || msg == Native.WM_MBUTTONUP;
                    if (down && hotkeyActive) { hotkeyActive = false; Engine.Shared.Cancel(Trigger.Hotkey); }
                    bool swallow = Touchpad.Shared.ShouldSwallow(down, up);
                    if (down && swallow && !gesturePress) { gesturePress = true; Log.W("五指按下"); Engine.Shared.PressBegan(Trigger.Gesture); }
                    else if (up && gesturePress) { gesturePress = false; Engine.Shared.PressEnded(Trigger.Gesture); }
                    if (swallow) return (IntPtr)1;
                }
            }
            return Native.CallNextHookEx(msHook, nCode, wParam, lParam);
        }

        static IntPtr KeyboardProc(int nCode, IntPtr wParam, IntPtr lParam)
        {
            if (nCode >= 0)
            {
                var k = Marshal.PtrToStructure<Native.KBDLLHOOKSTRUCT>(lParam);
                bool injected = (k.flags & Native.LLKHF_INJECTED) != 0 || k.dwExtraInfo == Native.OurMark;
                if (!injected)
                {
                    int msg = wParam.ToInt32();
                    bool down = msg == Native.WM_KEYDOWN || msg == Native.WM_SYSKEYDOWN;
                    bool up = msg == Native.WM_KEYUP || msg == Native.WM_SYSKEYUP;
                    int vk = (int)k.vkCode;

                    if (vk == VK_RCONTROL)
                    {
                        if (down && !rctrlDown)
                        {
                            rctrlDown = true;
                            if (Settings.Current.HotkeyEnabled) { hotkeyActive = true; Engine.Shared.PressBegan(Trigger.Hotkey); }
                        }
                        else if (up)
                        {
                            rctrlDown = false;
                            if (hotkeyActive) { hotkeyActive = false; Engine.Shared.PressEnded(Trigger.Hotkey); }
                        }
                    }
                    else if (down)
                    {
                        // 按住右 Ctrl 又按了别的键：那是组合键，不是要说话
                        if (hotkeyActive) { hotkeyActive = false; Engine.Shared.Cancel(Trigger.Hotkey); }
                        if (rctrlDown && (vk == VK_UP || vk == VK_DOWN) && Versions.Shared.ForegroundMatches)
                        {
                            int dir = vk == VK_UP ? -1 : 1;
                            Task.Run(() => Versions.Shared.Step(dir));
                            return (IntPtr)1;
                        }
                        if (vk == VK_RETURN && !Held(VK_SHIFT) && !Held(VK_CONTROL) && !Held(VK_MENU) && !Held(VK_LWIN))
                            Versions.Shared.ResetIfForeground();
                    }
                }
            }
            return Native.CallNextHookEx(kbHook, nCode, wParam, lParam);
        }

        static bool Held(int vk) => (Native.GetAsyncKeyState(vk) & 0x8000) != 0;
    }
}
