using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;
using System.Windows.Automation;
using System.Windows.Forms;

namespace WinGui
{
    public class Opts
    {
        public List<string> Pos = new List<string>();
        public Dictionary<string, string> Flags = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);

        static readonly HashSet<string> Switches = new HashSet<string>(StringComparer.OrdinalIgnoreCase) {
            "right", "middle", "double", "triple", "all", "text", "marks", "jpeg", "clear", "paste", "state", "b64", "gone",
        };

        public static Opts Parse(string[] args)
        {
            var o = new Opts();
            for (var i = 0; i < args.Length; i++)
            {
                var a = args[i];
                if (a == "--") { o.Pos.AddRange(args.Skip(i + 1)); break; }
                if (a.StartsWith("--") && a.Length > 2)
                {
                    var k = a.Substring(2);
                    if (Switches.Contains(k) || i + 1 >= args.Length) o.Flags[k] = "1";
                    else o.Flags[k] = args[++i];
                }
                else o.Pos.Add(a);
            }
            return o;
        }

        public bool Has(string k) { return Flags.ContainsKey(k); }
        public string Get(string k, string d) { string v; return Flags.TryGetValue(k, out v) ? v : d; }
        public int Int(string k, int d) { string v; int n; return Flags.TryGetValue(k, out v) && int.TryParse(v, out n) ? n : d; }
        public string At(int i) { if (i >= Pos.Count) throw new ArgumentException("missing argument " + (i + 1)); return Pos[i]; }
    }

    public class Element
    {
        public int Id;
        public long Hwnd;
        public Rectangle Rect;
        public string Type, Name, AutomationId, Value, RuntimeId;
        public bool Enabled = true, Focused;
        public string Toggle;
        public string Actions;

        public Point Center { get { return new Point(Rect.X + Rect.Width / 2, Rect.Y + Rect.Height / 2); } }

        public string Line()
        {
            var s = new StringBuilder();
            s.Append(Id).Append(' ').Append(Type).Append(" \"").Append(Cli.Clip(Name, 80)).Append("\" ");
            s.Append(Center.X).Append(',').Append(Center.Y).Append(" (").Append(Rect.Width).Append('x').Append(Rect.Height).Append(')');
            if (!string.IsNullOrEmpty(Value)) s.Append(" =\"").Append(Cli.Clip(Value, 60)).Append('"');
            if (Toggle != null) s.Append(Toggle == "On" ? " [x]" : Toggle == "Off" ? " [ ]" : " [-]");
            if (!Enabled) s.Append(" disabled");
            if (Focused) s.Append(" *focus");
            if (!string.IsNullOrEmpty(Actions)) s.Append(" {").Append(Actions).Append('}');
            return s.ToString();
        }

        public string Tsv()
        {
            return string.Join("\t", new[] {
                Id.ToString(), Hwnd.ToString(), Rect.X.ToString(), Rect.Y.ToString(), Rect.Width.ToString(), Rect.Height.ToString(),
                Type, Cli.Flat(AutomationId), RuntimeId, Cli.Flat(Name),
            });
        }

        public static Element FromTsv(string line)
        {
            var f = line.Split('\t');
            return new Element {
                Id = int.Parse(f[0]), Hwnd = long.Parse(f[1]),
                Rect = new Rectangle(int.Parse(f[2]), int.Parse(f[3]), int.Parse(f[4]), int.Parse(f[5])),
                Type = f[6], AutomationId = f[7], RuntimeId = f[8], Name = f.Length > 9 ? f[9] : "",
            };
        }
    }

    public static class Cli
    {
        public static string Dir = @"C:\wingui";
        static string ElementsFile { get { return Path.Combine(Dir, "elements.tsv"); } }

        static readonly HashSet<string> Interactive = new HashSet<string> {
            "Button", "CheckBox", "ComboBox", "Edit", "Hyperlink", "ListItem", "MenuItem", "RadioButton", "Slider",
            "Spinner", "SplitButton", "TabItem", "TreeItem", "DataItem", "Document", "HeaderItem",
        };

        static readonly HashSet<string> Editable = new HashSet<string> { "Edit", "ComboBox", "Document", "Spinner", "Slider" };

        static readonly HashSet<string> Containers = new HashSet<string> { "ListItem", "DataItem", "TreeItem", "Group", "Pane", "Custom" };

        static readonly HashSet<string> Informative = new HashSet<string> { "Text", "Header", "Image", "StatusBar", "TitleBar", "ToolTip" };

        public static string Clip(string s, int max)
        {
            s = Flat(s);
            return s.Length <= max ? s : s.Substring(0, max - 1) + "…";
        }

        public static string Flat(string s)
        {
            if (s == null) return "";
            return s.Replace("\r", " ").Replace("\n", " ").Replace("\t", " ").Replace("\"", "'").Trim();
        }

        public static string Run(string[] args)
        {
            Native.SetProcessDPIAware();
            var o = Opts.Parse(args.Skip(1).ToArray());
            var cmd = args.Length > 0 ? args[0].ToLowerInvariant() : "help";
            var w = new StringBuilder();
            switch (cmd)
            {
                case "info": Info(w); break;
                case "state": State(w, o); break;
                case "windows": Windows(w); break;
                case "launch": Launch(w, o); break;
                case "focus": case "close": case "minimize": case "maximize": case "restore": WindowAction(w, cmd, o); break;
                case "move-window": MoveWindow(w, o); break;
                case "click": Click(w, o); break;
                case "move": Pointer(w, o); break;
                case "drag": Drag(w, o); break;
                case "scroll": Scroll(w, o); break;
                case "type": TypeText(w, o); break;
                case "key": Keys(w, o); break;
                case "invoke": InvokeElement(w, o); break;
                case "set": SetValue(w, o); break;
                case "get": GetValue(w, o); break;
                case "clip": ClipboardCmd(w, o); break;
                case "shot": Shot(w, o); break;
                case "wait": Wait(w, o); break;
                case "res": Resolution(w, o); break;
                case "pull": Pull(w, o); break;
                default: throw new ArgumentException("unknown command " + cmd + "; commands: info state windows launch focus close minimize maximize restore move-window click move drag scroll type key invoke set get clip shot pull ocr wait res");
            }
            if (o.Has("state") && cmd != "state") { Thread.Sleep(o.Int("delay", 400)); w.AppendLine(); State(w, o); }
            return w.ToString();
        }

        static void Info(StringBuilder w)
        {
            var b = SystemInformation.VirtualScreen;
            Native.POINT c; Native.GetCursorPos(out c);
            w.AppendLine("screen " + b.Width + "x" + b.Height + " cursor " + c.X + "," + c.Y + " dpi " + Native.GetDpiForSystem());
            w.AppendLine("user " + Environment.UserDomainName + "\\" + Environment.UserName + " session " + Process.GetCurrentProcess().SessionId);
            w.AppendLine("os " + Environment.OSVersion.VersionString);
        }

        static string WindowLine(IntPtr h, IntPtr fg)
        {
            Native.RECT r; Native.GetWindowRect(h, out r);
            uint pid; Native.GetWindowThreadProcessId(h, out pid);
            string proc = "?";
            try { proc = Process.GetProcessById((int)pid).ProcessName; } catch (ArgumentException) { }
            var flags = (h == fg ? " [fg]" : "") + (Native.IsIconic(h) ? " [min]" : "") + (Native.IsZoomed(h) ? " [max]" : "");
            return "0x" + h.ToInt64().ToString("X") + " " + proc + " \"" + Clip(Title(h), 70) + "\" " + r.Left + "," + r.Top + " " + (r.Right - r.Left) + "x" + (r.Bottom - r.Top) + flags;
        }

        static string Title(IntPtr h)
        {
            var sb = new StringBuilder(Native.GetWindowTextLength(h) + 1);
            Native.GetWindowText(h, sb, sb.Capacity);
            return sb.ToString();
        }

        static bool IsAppWindow(IntPtr h)
        {
            if (!Native.IsWindowVisible(h) || Native.GetWindowTextLength(h) == 0) return false;
            if (Native.GetWindow(h, 4) != IntPtr.Zero) return false;
            if ((Native.GetWindowLong(h, -20) & 0x80) != 0) return false;
            int cloaked;
            return Native.DwmGetWindowAttribute(h, 14, out cloaked, 4) != 0 || cloaked == 0;
        }

        static List<IntPtr> AppWindows()
        {
            var list = new List<IntPtr>();
            Native.EnumWindows((h, l) => { if (IsAppWindow(h)) list.Add(h); return true; }, IntPtr.Zero);
            return list;
        }

        static void Windows(StringBuilder w)
        {
            var fg = Native.GetForegroundWindow();
            foreach (var h in AppWindows()) w.AppendLine(WindowLine(h, fg));
        }

        public static IntPtr FindWindow(string spec)
        {
            if (string.IsNullOrEmpty(spec) || spec == "fg") return Native.GetForegroundWindow();
            long n;
            if (spec.StartsWith("0x", StringComparison.OrdinalIgnoreCase) && long.TryParse(spec.Substring(2), NumberStyles.HexNumber, null, out n)) return new IntPtr(n);
            if (long.TryParse(spec, out n)) return new IntPtr(n);
            foreach (var h in AppWindows())
            {
                uint pid; Native.GetWindowThreadProcessId(h, out pid);
                string proc = "";
                try { proc = Process.GetProcessById((int)pid).ProcessName; } catch (ArgumentException) { }
                if (Title(h).IndexOf(spec, StringComparison.OrdinalIgnoreCase) >= 0 || string.Equals(proc, spec, StringComparison.OrdinalIgnoreCase)) return h;
            }
            throw new ArgumentException("no window matches '" + spec + "'; run windows");
        }

        static void State(StringBuilder w, Opts o)
        {
            var b = SystemInformation.VirtualScreen;
            var fg = Native.GetForegroundWindow();
            Native.POINT c; Native.GetCursorPos(out c);
            w.AppendLine("screen " + b.Width + "x" + b.Height + " cursor " + c.X + "," + c.Y);
            w.AppendLine("windows:");
            foreach (var h in AppWindows()) w.AppendLine("  " + WindowLine(h, fg));
            var target = FindWindow(o.Get("window", "fg"));
            if (target == IntPtr.Zero) { w.AppendLine("no foreground window"); return; }
            var max = o.Int("max", 250);
            var level = o.Has("all") ? 2 : o.Has("text") ? 1 : 0;
            var els = Collect(target, level, max + 1);
            if (els.Count <= max && !els.Any(e => e.Type == "Document") && AutomationElement.FromHandle(target).Current.ClassName.StartsWith("Chrome_WidgetWin"))
            {
                Thread.Sleep(800);
                els = Collect(target, level, max + 1);
            }
            w.AppendLine("elements in 0x" + target.ToInt64().ToString("X") + " \"" + Clip(Title(target), 70) + "\" (id type \"name\" centerX,centerY (w x h)):");
            var find = o.Get("find", null);
            foreach (var e in els.Take(max))
                if (find == null || (e.Name ?? "").IndexOf(find, StringComparison.OrdinalIgnoreCase) >= 0 || (e.Value ?? "").IndexOf(find, StringComparison.OrdinalIgnoreCase) >= 0)
                    w.AppendLine(e.Line());
            if (els.Count > max) w.AppendLine("… more elements; narrow with --window, raise --max, or use ocr");
            File.WriteAllLines(ElementsFile, els.Take(max).Select(e => e.Tsv()));
        }

        static List<Element> Collect(IntPtr hwnd, int level, int limit)
        {
            var cr = new CacheRequest();
            cr.TreeScope = TreeScope.Element;
            cr.Add(AutomationElement.NameProperty);
            cr.Add(AutomationElement.ControlTypeProperty);
            cr.Add(AutomationElement.BoundingRectangleProperty);
            cr.Add(AutomationElement.AutomationIdProperty);
            cr.Add(AutomationElement.IsEnabledProperty);
            cr.Add(AutomationElement.IsOffscreenProperty);
            cr.Add(AutomationElement.IsKeyboardFocusableProperty);
            cr.Add(AutomationElement.HasKeyboardFocusProperty);
            cr.Add(AutomationElement.IsInvokePatternAvailableProperty);
            cr.Add(AutomationElement.IsTogglePatternAvailableProperty);
            cr.Add(AutomationElement.IsValuePatternAvailableProperty);
            cr.Add(AutomationElement.IsExpandCollapsePatternAvailableProperty);
            cr.Add(AutomationElement.IsSelectionItemPatternAvailableProperty);
            cr.Add(AutomationElement.IsScrollPatternAvailableProperty);
            cr.Add(ValuePattern.ValueProperty);
            cr.Add(ValuePattern.IsReadOnlyProperty);
            cr.Add(TogglePattern.ToggleStateProperty);
            cr.Add(AutomationElement.RuntimeIdProperty);
            var screen = SystemInformation.VirtualScreen;
            var result = new List<Element>();
            AutomationElementCollection all;
            using (cr.Activate())
            {
                var root = AutomationElement.FromHandle(hwnd);
                all = root.FindAll(TreeScope.Descendants, Automation.ControlViewCondition);
            }
            var scrollbars = new List<Rectangle>();
            var item = Rectangle.Empty;
            string itemName = null;
            foreach (AutomationElement a in all)
            {
                try
                {
                    if (a.Cached.ControlType != ControlType.ScrollBar) continue;
                    var r = a.Cached.BoundingRectangle;
                    if (!r.IsEmpty) scrollbars.Add(new Rectangle((int)r.X, (int)r.Y, (int)r.Width, (int)r.Height));
                }
                catch (ElementNotAvailableException) { }
            }
            foreach (AutomationElement a in all)
            {
                try
                {
                    var type = a.Cached.ControlType.ProgrammaticName.Replace("ControlType.", "");
                    var name = a.Cached.Name;
                    var r = a.Cached.BoundingRectangle;
                    if (r.IsEmpty || r.Width < 2 || r.Height < 2 || a.Cached.IsOffscreen) continue;
                    var rect = Rectangle.Intersect(new Rectangle((int)r.X, (int)r.Y, (int)r.Width, (int)r.Height), screen);
                    if (rect.Width < 2 || rect.Height < 2) continue;
                    if ((type == "Button" || type == "Thumb") && scrollbars.Any(s => s.Contains(rect))) continue;
                    var invoke = (bool)a.GetCachedPropertyValue(AutomationElement.IsInvokePatternAvailableProperty);
                    var toggle = (bool)a.GetCachedPropertyValue(AutomationElement.IsTogglePatternAvailableProperty);
                    var value = (bool)a.GetCachedPropertyValue(AutomationElement.IsValuePatternAvailableProperty);
                    var expand = (bool)a.GetCachedPropertyValue(AutomationElement.IsExpandCollapsePatternAvailableProperty);
                    var select = (bool)a.GetCachedPropertyValue(AutomationElement.IsSelectionItemPatternAvailableProperty);
                    var scroll = (bool)a.GetCachedPropertyValue(AutomationElement.IsScrollPatternAvailableProperty);
                    if (type == "ScrollBar" && level < 2) continue;
                    value = value && Editable.Contains(type);
                    var readOnly = value && a.GetCachedPropertyValue(ValuePattern.IsReadOnlyProperty, true) is bool && (bool)a.GetCachedPropertyValue(ValuePattern.IsReadOnlyProperty, true);
                    var v = value ? a.GetCachedPropertyValue(ValuePattern.ValueProperty, true) as string : null;
                    if (level < 2 && item.Contains(rect) && (readOnly || type == "Image" || type == "Text" || (!string.IsNullOrEmpty(itemName) && v == itemName))) continue;
                    var actionable = invoke || toggle || value || expand || select || Interactive.Contains(type) || (a.Cached.IsKeyboardFocusable && !string.IsNullOrEmpty(name));
                    var hasPattern = invoke || toggle || value || expand || select;
                    if (level < 2)
                    {
                        var unnamed = string.IsNullOrEmpty(name);
                        if (Containers.Contains(type) && (!hasPattern || (unnamed && type != "ListItem" && type != "DataItem"))) actionable = false;
                        if (unnamed && !hasPattern && type != "Edit" && type != "Document" && type != "ComboBox") actionable = false;
                    }
                    var keep = actionable || (scroll && level >= 1) || (level >= 1 && Informative.Contains(type) && !string.IsNullOrEmpty(name)) || (level >= 2 && !string.IsNullOrEmpty(name));
                    if (!keep) continue;
                    var prev = result.LastOrDefault();
                    if (level < 2 && prev != null && !string.IsNullOrEmpty(name) && name == prev.Name && prev.Rect.Contains(rect))
                    {
                        if (!Containers.Contains(prev.Type)) continue;
                        result.RemoveAt(result.Count - 1);
                    }
                    var e = new Element {
                        Id = result.Count + 1, Hwnd = hwnd.ToInt64(), Rect = rect, Type = type, Name = name,
                        AutomationId = a.Cached.AutomationId, Enabled = a.Cached.IsEnabled, Focused = a.Cached.HasKeyboardFocus,
                        RuntimeId = string.Join(".", (int[])a.GetCachedPropertyValue(AutomationElement.RuntimeIdProperty)),
                    };
                    if (v != null && v != name) e.Value = v;
                    if (toggle)
                    {
                        var t = a.GetCachedPropertyValue(TogglePattern.ToggleStateProperty, true);
                        if (t is ToggleState) e.Toggle = t.ToString();
                    }
                    var acts = new List<string>();
                    if (invoke) acts.Add("invoke");
                    if (toggle) acts.Add("toggle");
                    if (value) acts.Add("value");
                    if (expand) acts.Add("expand");
                    if (select) acts.Add("select");
                    if (scroll) acts.Add("scroll");
                    e.Actions = string.Join(",", acts);
                    if (type == "ListItem" || type == "DataItem" || type == "TreeItem")
                    {
                        item = rect;
                        itemName = name;
                    }
                    result.Add(e);
                    if (result.Count >= limit) break;
                }
                catch (ElementNotAvailableException) { }
            }
            return result;
        }

        static Element Saved(string spec)
        {
            var id = int.Parse(spec.TrimStart('#'));
            if (!File.Exists(ElementsFile)) throw new ArgumentException("no saved elements; run state first");
            foreach (var line in File.ReadAllLines(ElementsFile))
            {
                var e = Element.FromTsv(line);
                if (e.Id == id) return e;
            }
            throw new ArgumentException("element " + id + " not in the last state; run state again");
        }

        static AutomationElement Live(Element e)
        {
            var walker = TreeWalker.ControlViewWalker;
            try
            {
                var a = AutomationElement.FromPoint(new System.Windows.Point(e.Center.X, e.Center.Y));
                for (var i = 0; a != null && i < 8; i++)
                {
                    if (string.Join(".", a.GetRuntimeId()) == e.RuntimeId) return a;
                    a = walker.GetParent(a);
                }
            }
            catch (ElementNotAvailableException) { }
            var root = AutomationElement.FromHandle(new IntPtr(e.Hwnd));
            foreach (AutomationElement a in root.FindAll(TreeScope.Descendants, Automation.ControlViewCondition))
            {
                if (string.Join(".", a.GetRuntimeId()) == e.RuntimeId) return a;
            }
            throw new ArgumentException("element " + e.Id + " (" + e.Type + " \"" + e.Name + "\") is gone; run state again");
        }

        static Point Target(Opts o, int index)
        {
            var spec = o.At(index);
            if (spec.StartsWith("#")) return Saved(spec).Center;
            return new Point(int.Parse(spec), int.Parse(o.At(index + 1)));
        }

        static int Consumed(Opts o, int index) { return o.At(index).StartsWith("#") ? 1 : 2; }

        static void Summary(StringBuilder w)
        {
            Thread.Sleep(150);
            var fg = Native.GetForegroundWindow();
            w.Append("ok; fg ").AppendLine(fg == IntPtr.Zero ? "none" : WindowLine(fg, fg));
            try
            {
                var f = AutomationElement.FocusedElement;
                if (f != null)
                {
                    var r = f.Current.BoundingRectangle;
                    w.AppendLine("focus " + f.Current.ControlType.ProgrammaticName.Replace("ControlType.", "") + " \"" + Clip(f.Current.Name, 60) + "\"" + (r.IsEmpty ? "" : " " + (int)(r.X + r.Width / 2) + "," + (int)(r.Y + r.Height / 2)));
                }
            }
            catch (Exception) { }
        }

        static void Pointer(StringBuilder w, Opts o)
        {
            var p = Target(o, 0);
            Input.MoveTo(p.X, p.Y);
            w.AppendLine("cursor " + p.X + "," + p.Y);
        }

        static void Click(StringBuilder w, Opts o)
        {
            var p = Target(o, 0);
            var count = o.Has("triple") ? 3 : o.Has("double") ? 2 : o.Int("count", 1);
            var button = o.Has("right") ? "right" : o.Has("middle") ? "middle" : "left";
            Input.WithModifiers(o.Get("mods", ""), () => Input.Click(p.X, p.Y, button, count));
            Summary(w);
        }

        static void Drag(StringBuilder w, Opts o)
        {
            var a = Target(o, 0);
            var b = Target(o, Consumed(o, 0));
            Input.WithModifiers(o.Get("mods", ""), () => Input.Drag(a.X, a.Y, b.X, b.Y));
            Summary(w);
        }

        static void Scroll(StringBuilder w, Opts o)
        {
            var p = Target(o, 0);
            var i = Consumed(o, 0);
            var dir = o.At(i).ToLowerInvariant();
            var amount = o.Pos.Count > i + 1 ? int.Parse(o.Pos[i + 1]) : 3;
            Input.Scroll(p.X, p.Y, dir, amount);
            Summary(w);
        }

        static void TypeText(StringBuilder w, Opts o)
        {
            var text = string.Join(" ", o.Pos);
            if (o.Has("into"))
            {
                var e = Saved(o.Get("into", ""));
                Input.Click(e.Center.X, e.Center.Y, "left", 1);
                Thread.Sleep(100);
            }
            if (o.Has("clear")) { Input.Keys("ctrl+a"); Input.Keys("delete"); }
            if (o.Has("paste") || text.Length > 200)
            {
                ClipboardSet(text);
                Input.Keys("ctrl+v");
            }
            else Input.Type(text);
            Summary(w);
        }

        static void Keys(StringBuilder w, Opts o)
        {
            for (var i = 0; i < Math.Max(1, o.Int("repeat", 1)); i++)
                foreach (var combo in o.Pos) Input.Keys(combo);
            Summary(w);
        }

        static void InvokeElement(StringBuilder w, Opts o)
        {
            var e = Saved(o.At(0));
            var a = Live(e);
            object p;
            if (a.TryGetCurrentPattern(InvokePattern.Pattern, out p)) ((InvokePattern)p).Invoke();
            else if (a.TryGetCurrentPattern(TogglePattern.Pattern, out p)) ((TogglePattern)p).Toggle();
            else if (a.TryGetCurrentPattern(SelectionItemPattern.Pattern, out p)) ((SelectionItemPattern)p).Select();
            else if (a.TryGetCurrentPattern(ExpandCollapsePattern.Pattern, out p))
            {
                var ec = (ExpandCollapsePattern)p;
                if (ec.Current.ExpandCollapseState == ExpandCollapseState.Expanded) ec.Collapse(); else ec.Expand();
            }
            else throw new ArgumentException("element " + e.Id + " has no invoke/toggle/select/expand pattern; use click");
            Summary(w);
        }

        static void SetValue(StringBuilder w, Opts o)
        {
            var e = Saved(o.At(0));
            var text = string.Join(" ", o.Pos.Skip(1));
            var a = Live(e);
            object p;
            if (a.Current.FrameworkId == "Win32" && (e.Type == "Edit" || e.Type == "ComboBox" || e.Type == "Document") && a.Current.IsKeyboardFocusable)
            {
                a.SetFocus();
                Input.Keys("ctrl+a");
                Input.Keys("delete");
                if (text.Length > 200)
                {
                    ClipboardSet(text);
                    Input.Keys("ctrl+v");
                }
                else Input.Type(text);
            }
            else if (a.TryGetCurrentPattern(ValuePattern.Pattern, out p) && !((ValuePattern)p).Current.IsReadOnly) ((ValuePattern)p).SetValue(text);
            else if (a.TryGetCurrentPattern(RangeValuePattern.Pattern, out p)) ((RangeValuePattern)p).SetValue(double.Parse(text, CultureInfo.InvariantCulture));
            else throw new ArgumentException("element " + e.Id + " has no writable value; use type --into");
            Summary(w);
        }

        static void GetValue(StringBuilder w, Opts o)
        {
            var e = Saved(o.At(0));
            var a = Live(e);
            object p;
            var max = o.Int("max", 8000);
            string text = null;
            if (a.TryGetCurrentPattern(TextPattern.Pattern, out p)) text = ((TextPattern)p).DocumentRange.GetText(max);
            else if (a.TryGetCurrentPattern(ValuePattern.Pattern, out p)) text = ((ValuePattern)p).Current.Value;
            else if (a.TryGetCurrentPattern(SelectionPattern.Pattern, out p)) text = string.Join("\n", ((SelectionPattern)p).Current.GetSelection().Cast<AutomationElement>().Select(s => s.Current.Name));
            else text = a.Current.Name;
            if (text != null) text = string.Join("\n", text.Replace("\uFFFC", "").Split('\n').Select(l => l.TrimEnd('\r', ' ')).Where(l => l.Length > 0));
            w.AppendLine(text != null && text.Length > max ? text.Substring(0, max) + "\n… truncated" : text);
        }

        static void ClipboardSet(string text)
        {
            Exception err = null;
            var t = new Thread(() => { try { Clipboard.SetText(text); } catch (Exception ex) { err = ex; } });
            t.SetApartmentState(ApartmentState.STA); t.Start(); t.Join();
            if (err != null) throw err;
        }

        static void ClipboardCmd(StringBuilder w, Opts o)
        {
            if (o.Pos.Count > 0 && o.Pos[0] == "set") { ClipboardSet(string.Join(" ", o.Pos.Skip(1))); w.AppendLine("ok"); return; }
            string text = null;
            var t = new Thread(() => { text = Clipboard.ContainsText() ? Clipboard.GetText() : ""; });
            t.SetApartmentState(ApartmentState.STA); t.Start(); t.Join();
            var max = o.Int("max", 8000);
            w.AppendLine(text.Length > max ? text.Substring(0, max) + "\n… truncated" : text);
        }

        static void Launch(StringBuilder w, Opts o)
        {
            var target = o.At(0);
            var args = string.Join(" ", o.Pos.Skip(1).Select(a => a.Contains(" ") ? "\"" + a + "\"" : a));
            var before = new HashSet<IntPtr>(AppWindows());
            var lnk = Path.Combine(Dir, "launch.lnk");
            var resolved = target;
            if (!target.Contains("\\") && !target.Contains(":"))
            {
                resolved = Native.Which(target);
                if (resolved == null) throw new ArgumentException(target + " is not on PATH or in App Paths; pass the full path");
            }
            if (target.Contains("://") || (args.Length == 0 && !resolved.EndsWith(".exe", StringComparison.OrdinalIgnoreCase)))
            {
                Process.Start(new ProcessStartInfo("explorer.exe", "\"" + resolved + "\"") { UseShellExecute = false });
                WaitForWindow(w, before, resolved, o.Int("wait", 15) * 1000);
                return;
            }
            if (!File.Exists(resolved)) throw new ArgumentException(resolved + " does not exist");
            var ws = Activator.CreateInstance(Type.GetTypeFromProgID("WScript.Shell"));
            var sc = ws.GetType().InvokeMember("CreateShortcut", System.Reflection.BindingFlags.InvokeMethod, null, ws, new object[] { lnk });
            Action<string, object> set = (k, v) => sc.GetType().InvokeMember(k, System.Reflection.BindingFlags.SetProperty, null, sc, new[] { v });
            set("TargetPath", resolved);
            set("Arguments", args);
            set("WorkingDirectory", o.Get("cwd", File.Exists(resolved) ? Path.GetDirectoryName(resolved) : Environment.GetFolderPath(Environment.SpecialFolder.UserProfile)));
            sc.GetType().InvokeMember("Save", System.Reflection.BindingFlags.InvokeMethod, null, sc, null);
            Process.Start(new ProcessStartInfo("explorer.exe", "\"" + lnk + "\"") { UseShellExecute = false });
            WaitForWindow(w, before, resolved, o.Int("wait", 15) * 1000);
        }

        static void WaitForWindow(StringBuilder w, HashSet<IntPtr> before, string resolved, int timeout)
        {
            var sw = Stopwatch.StartNew();
            while (sw.ElapsedMilliseconds < timeout)
            {
                Thread.Sleep(250);
                var fresh = AppWindows().Where(h => !before.Contains(h)).ToList();
                if (fresh.Count > 0)
                {
                    Thread.Sleep(300);
                    Native.Focus(fresh[0]);
                    w.AppendLine("launched " + WindowLine(fresh[0], Native.GetForegroundWindow()));
                    return;
                }
            }
            w.AppendLine("started " + resolved + " but no new window within " + timeout / 1000 + " s; run windows");
        }

        static void WindowAction(StringBuilder w, string action, Opts o)
        {
            var h = FindWindow(o.Pos.Count > 0 ? o.Pos[0] : "fg");
            if (!Native.IsWindow(h)) throw new ArgumentException("no such window");
            switch (action)
            {
                case "focus": Native.Focus(h); break;
                case "minimize": Native.ShowWindow(h, 6); break;
                case "maximize": Native.ShowWindow(h, 3); break;
                case "restore": Native.ShowWindow(h, 9); break;
                case "close": Native.PostMessage(h, 0x0010, IntPtr.Zero, IntPtr.Zero); break;
            }
            Summary(w);
        }

        static void MoveWindow(StringBuilder w, Opts o)
        {
            var h = FindWindow(o.At(0));
            Native.ShowWindow(h, 9);
            Native.MoveWindow(h, int.Parse(o.At(1)), int.Parse(o.At(2)), int.Parse(o.At(3)), int.Parse(o.At(4)), true);
            Summary(w);
        }

        public static Bitmap Capture(Rectangle r)
        {
            var bmp = new Bitmap(r.Width, r.Height, PixelFormat.Format24bppRgb);
            using (var g = Graphics.FromImage(bmp)) g.CopyFromScreen(r.Left, r.Top, 0, 0, r.Size, CopyPixelOperation.SourceCopy);
            return bmp;
        }

        public static Rectangle Region(Opts o)
        {
            var screen = SystemInformation.VirtualScreen;
            if (o.Has("region"))
            {
                var v = o.Get("region", "").Split(new[] { ',', ' ' }, StringSplitOptions.RemoveEmptyEntries).Select(int.Parse).ToArray();
                if (v.Length != 4) throw new ArgumentException("--region takes x0,y0,x1,y1");
                return Rectangle.Intersect(Rectangle.FromLTRB(v[0], v[1], v[2], v[3]), screen);
            }
            if (o.Has("window"))
            {
                Native.RECT r; Native.GetWindowRect(FindWindow(o.Get("window", "fg")), out r);
                return Rectangle.Intersect(Rectangle.FromLTRB(r.Left, r.Top, r.Right, r.Bottom), screen);
            }
            return screen;
        }

        public static string SaveRegion(Rectangle r, string path, double scale)
        {
            using (var bmp = Capture(r))
            using (var scaled = new Bitmap(Math.Max(1, (int)(r.Width * scale)), Math.Max(1, (int)(r.Height * scale)), PixelFormat.Format24bppRgb))
            {
                using (var g = Graphics.FromImage(scaled))
                {
                    g.InterpolationMode = scale > 1 ? InterpolationMode.HighQualityBicubic : InterpolationMode.HighQualityBilinear;
                    g.DrawImage(bmp, 0, 0, scaled.Width, scaled.Height);
                }
                scaled.Save(path, ImageFormat.Png);
            }
            return path;
        }

        static void Shot(StringBuilder w, Opts o)
        {
            var r = Region(o);
            var maxEdge = o.Int("max", 1568);
            var scale = Math.Min(1.0, (double)maxEdge / Math.Max(r.Width, r.Height));
            Directory.CreateDirectory(Path.Combine(Dir, "shots"));
            var path = o.Get("out", Path.Combine(Dir, "shots", DateTime.Now.ToString("HHmmss-fff") + (o.Has("jpeg") ? ".jpg" : ".png")));
            using (var bmp = Capture(r))
            using (var outBmp = new Bitmap(Math.Max(1, (int)(r.Width * scale)), Math.Max(1, (int)(r.Height * scale)), PixelFormat.Format24bppRgb))
            {
                using (var g = Graphics.FromImage(outBmp))
                {
                    g.InterpolationMode = InterpolationMode.HighQualityBilinear;
                    g.DrawImage(bmp, 0, 0, outBmp.Width, outBmp.Height);
                    Native.POINT c; Native.GetCursorPos(out c);
                    if (r.Contains(c.X, c.Y)) Cursors.Arrow.Draw(g, new Rectangle((int)((c.X - r.X) * scale), (int)((c.Y - r.Y) * scale), 32, 32));
                    if (o.Has("marks") && File.Exists(ElementsFile)) Marks(g, r, scale);
                }
                if (o.Has("jpeg"))
                {
                    var enc = ImageCodecInfo.GetImageEncoders().First(e => e.MimeType == "image/jpeg");
                    var ps = new EncoderParameters(1);
                    ps.Param[0] = new EncoderParameter(System.Drawing.Imaging.Encoder.Quality, (long)o.Int("quality", 70));
                    outBmp.Save(path, enc, ps);
                }
                else outBmp.Save(path, ImageFormat.Png);
            }
            var size = new FileInfo(path).Length;
            w.AppendLine("saved " + path + " " + (int)(r.Width * scale) + "x" + (int)(r.Height * scale) + " " + size + " bytes; region " + r.Left + "," + r.Top + "," + r.Right + "," + r.Bottom + " scale " + scale.ToString("0.###", CultureInfo.InvariantCulture));
            if (o.Has("b64")) Part(w, path, 1);
        }

        static void Pull(StringBuilder w, Opts o)
        {
            Part(w, Path.GetFullPath(o.At(0)), o.Int("part", 1));
        }

        static void Part(StringBuilder w, string path, int part)
        {
            const int chunk = 12000;
            var b64 = Convert.ToBase64String(File.ReadAllBytes(path));
            var parts = Math.Max(1, (b64.Length + chunk - 1) / chunk);
            if (part < 1 || part > parts) throw new ArgumentException("--part must be 1.." + parts);
            w.AppendLine("part " + part + "/" + parts + " of " + path);
            w.AppendLine(b64.Substring((part - 1) * chunk, Math.Min(chunk, b64.Length - (part - 1) * chunk)));
        }

        static void Marks(Graphics g, Rectangle r, double scale)
        {
            var colors = new[] { Color.Red, Color.Blue, Color.Green, Color.DarkOrange, Color.Magenta, Color.Teal };
            using (var font = new Font("Segoe UI", 8, FontStyle.Bold))
            {
                foreach (var line in File.ReadAllLines(ElementsFile))
                {
                    var e = Element.FromTsv(line);
                    var c = colors[e.Id % colors.Length];
                    var box = new Rectangle((int)((e.Rect.X - r.X) * scale), (int)((e.Rect.Y - r.Y) * scale), (int)(e.Rect.Width * scale), (int)(e.Rect.Height * scale));
                    using (var pen = new Pen(c, 1)) g.DrawRectangle(pen, box);
                    var label = e.Id.ToString();
                    var sz = g.MeasureString(label, font);
                    using (var bg = new SolidBrush(c)) g.FillRectangle(bg, box.X, box.Y, sz.Width, sz.Height);
                    g.DrawString(label, font, Brushes.White, box.X, box.Y);
                }
            }
        }

        static void Wait(StringBuilder w, Opts o)
        {
            var timeout = Math.Min(40, o.Int("timeout", 20)) * 1000;
            var title = o.Get("title", null);
            var name = o.Get("name", null);
            var gone = o.Has("gone");
            if (title == null && name == null) throw new ArgumentException("wait needs --title or --name");
            var sw = Stopwatch.StartNew();
            while (sw.ElapsedMilliseconds < timeout)
            {
                var hit = false;
                if (title != null) hit = AppWindows().Any(h => Title(h).IndexOf(title, StringComparison.OrdinalIgnoreCase) >= 0);
                else
                {
                    try
                    {
                        var root = AutomationElement.FromHandle(FindWindow(o.Get("window", "fg")));
                        var cond = new PropertyCondition(AutomationElement.NameProperty, name, PropertyConditionFlags.IgnoreCase);
                        hit = root.FindFirst(TreeScope.Descendants, cond) != null;
                    }
                    catch (Exception) { }
                }
                if (hit != gone) { w.AppendLine("matched after " + sw.ElapsedMilliseconds + " ms"); Summary(w); return; }
                Thread.Sleep(300);
            }
            throw new TimeoutException("not matched within " + timeout / 1000 + " s");
        }

        static void Resolution(StringBuilder w, Opts o)
        {
            if (o.Pos.Count >= 2)
            {
                var rc = Native.SetResolution(int.Parse(o.Pos[0]), int.Parse(o.Pos[1]));
                if (rc != 0) throw new ArgumentException("ChangeDisplaySettings returned " + rc + "; modes: " + Native.Modes());
            }
            var b = Screen.PrimaryScreen.Bounds;
            w.AppendLine("screen " + b.Width + "x" + b.Height + "; modes " + Native.Modes());
        }
    }

    public static class Input
    {
        const uint MouseMove = 0x0001, LeftDown = 0x0002, LeftUp = 0x0004, RightDown = 0x0008, RightUp = 0x0010, MiddleDown = 0x0020, MiddleUp = 0x0040, Wheel = 0x0800, HWheel = 0x1000;
        const uint KeyExtended = 0x0001, KeyUp = 0x0002, KeyUnicode = 0x0004;

        static readonly Dictionary<string, ushort> Names = new Dictionary<string, ushort> {
            { "ctrl", 0x11 }, { "control", 0x11 }, { "shift", 0x10 }, { "alt", 0x12 }, { "win", 0x5B }, { "super", 0x5B }, { "meta", 0x5B },
            { "enter", 0x0D }, { "return", 0x0D }, { "esc", 0x1B }, { "escape", 0x1B }, { "tab", 0x09 }, { "space", 0x20 },
            { "backspace", 0x08 }, { "delete", 0x2E }, { "del", 0x2E }, { "insert", 0x2D }, { "home", 0x24 }, { "end", 0x23 },
            { "pageup", 0x21 }, { "pgup", 0x21 }, { "pagedown", 0x22 }, { "pgdn", 0x22 },
            { "left", 0x25 }, { "up", 0x26 }, { "right", 0x27 }, { "down", 0x28 },
            { "printscreen", 0x2C }, { "capslock", 0x14 }, { "apps", 0x5D }, { "menu", 0x5D },
            { "plus", 0xBB }, { "minus", 0xBD }, { "comma", 0xBC }, { "period", 0xBE },
        };

        static readonly HashSet<ushort> Extended = new HashSet<ushort> { 0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27, 0x28, 0x2D, 0x2E, 0x5B, 0x5D };

        static Native.INPUT Mouse(uint flags, int data)
        {
            var i = new Native.INPUT { type = 0 };
            i.u.mi.dwFlags = flags; i.u.mi.mouseData = data;
            return i;
        }

        static Native.INPUT Key(ushort vk, ushort scan, uint flags)
        {
            var i = new Native.INPUT { type = 1 };
            i.u.ki.wVk = vk; i.u.ki.wScan = scan; i.u.ki.dwFlags = flags;
            return i;
        }

        static void Send(params Native.INPUT[] inputs)
        {
            if (Native.SendInput((uint)inputs.Length, inputs, Marshal.SizeOf(typeof(Native.INPUT))) != inputs.Length)
                throw new InvalidOperationException("SendInput failed (" + Marshal.GetLastWin32Error() + "); the desktop may be locked, or the target is elevated above this process");
        }

        public static void MoveTo(int x, int y)
        {
            if (!Native.SetCursorPos(x, y)) throw new InvalidOperationException("SetCursorPos failed");
            Send(Mouse(MouseMove, 0));
        }

        public static void Click(int x, int y, string button, int count)
        {
            MoveTo(x, y);
            uint down = button == "right" ? RightDown : button == "middle" ? MiddleDown : LeftDown;
            uint up = button == "right" ? RightUp : button == "middle" ? MiddleUp : LeftUp;
            for (var i = 0; i < count; i++) { Send(Mouse(down, 0), Mouse(up, 0)); Thread.Sleep(40); }
        }

        public static void Drag(int x1, int y1, int x2, int y2)
        {
            MoveTo(x1, y1);
            Send(Mouse(LeftDown, 0));
            for (var i = 1; i <= 12; i++) { Thread.Sleep(25); MoveTo(x1 + (x2 - x1) * i / 12, y1 + (y2 - y1) * i / 12); }
            Thread.Sleep(50);
            Send(Mouse(LeftUp, 0));
        }

        public static void Scroll(int x, int y, string dir, int amount)
        {
            MoveTo(x, y);
            switch (dir)
            {
                case "up": Send(Mouse(Wheel, amount * 120)); break;
                case "down": Send(Mouse(Wheel, -amount * 120)); break;
                case "left": Send(Mouse(HWheel, -amount * 120)); break;
                case "right": Send(Mouse(HWheel, amount * 120)); break;
                default: throw new ArgumentException("scroll direction must be up, down, left or right");
            }
        }

        static ushort Code(string name)
        {
            var k = name.Trim().ToLowerInvariant();
            ushort vk;
            if (Names.TryGetValue(k, out vk)) return vk;
            int n;
            if (k.Length > 1 && k[0] == 'f' && int.TryParse(k.Substring(1), out n) && n >= 1 && n <= 24) return (ushort)(0x6F + n);
            if (k.Length == 1)
            {
                var s = Native.VkKeyScan(k[0]);
                if (s != -1) return (ushort)(s & 0xFF);
            }
            throw new ArgumentException("unknown key " + name);
        }

        static Native.INPUT Virtual(ushort vk, bool up) { return Key(vk, 0, (Extended.Contains(vk) ? KeyExtended : 0) | (up ? KeyUp : 0)); }

        public static void Keys(string combo)
        {
            var codes = combo.Split('+').Where(s => s.Length > 0).Select(Code).ToArray();
            Send(codes.Select(c => Virtual(c, false)).Concat(codes.Reverse().Select(c => Virtual(c, true))).ToArray());
            Thread.Sleep(40);
        }

        public static void WithModifiers(string mods, Action action)
        {
            var codes = mods.Split(new[] { '+' }, StringSplitOptions.RemoveEmptyEntries).Select(Code).ToArray();
            if (codes.Length > 0) Send(codes.Select(c => Virtual(c, false)).ToArray());
            try { action(); }
            finally { if (codes.Length > 0) Send(codes.Reverse().Select(c => Virtual(c, true)).ToArray()); }
        }

        public static void Type(string text)
        {
            foreach (var c in text)
            {
                if (c == '\r') continue;
                if (c == '\n') Send(Virtual(0x0D, false), Virtual(0x0D, true));
                else if (c == '\t') Send(Virtual(0x09, false), Virtual(0x09, true));
                else Send(Key(0, c, KeyUnicode), Key(0, c, KeyUnicode | KeyUp));
                Thread.Sleep(5);
            }
        }
    }

    public static class Native
    {
        [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X; public int Y; }
        [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
        [StructLayout(LayoutKind.Sequential)] public struct MOUSEINPUT { public int dx, dy, mouseData; public uint dwFlags, time; public IntPtr dwExtraInfo; }
        [StructLayout(LayoutKind.Sequential)] public struct KEYBDINPUT { public ushort wVk, wScan; public uint dwFlags, time; public IntPtr dwExtraInfo; }
        [StructLayout(LayoutKind.Explicit)] public struct InputUnion { [FieldOffset(0)] public MOUSEINPUT mi; [FieldOffset(0)] public KEYBDINPUT ki; }
        [StructLayout(LayoutKind.Sequential)] public struct INPUT { public uint type; public InputUnion u; }

        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        public struct DEVMODE
        {
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName;
            public short dmSpecVersion, dmDriverVersion, dmSize, dmDriverExtra;
            public int dmFields, dmPositionX, dmPositionY, dmDisplayOrientation, dmDisplayFixedOutput;
            public short dmColor, dmDuplex, dmYResolution, dmTTOption, dmCollate;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName;
            public short dmLogPixels;
            public int dmBitsPerPel, dmPelsWidth, dmPelsHeight, dmDisplayFlags, dmDisplayFrequency, dmICMMethod, dmICMIntent, dmMediaType, dmDitherType, dmReserved1, dmReserved2, dmPanningWidth, dmPanningHeight;
        }

        public delegate bool EnumWindowsProc(IntPtr hwnd, IntPtr lParam);

        [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
        [DllImport("user32.dll")] public static extern uint GetDpiForSystem();
        [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
        [DllImport("user32.dll")] public static extern bool GetCursorPos(out POINT p);
        [DllImport("user32.dll", SetLastError = true)] public static extern uint SendInput(uint n, INPUT[] inputs, int size);
        [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
        [DllImport("user32.dll")] public static extern short VkKeyScan(char c);
        [DllImport("user32.dll")] public static extern bool EnumWindows(EnumWindowsProc cb, IntPtr l);
        [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr h);
        [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
        [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
        [DllImport("user32.dll")] public static extern bool IsZoomed(IntPtr h);
        [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder s, int max);
        [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetWindowTextLength(IntPtr h);
        [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
        [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
        [DllImport("user32.dll")] public static extern IntPtr GetWindow(IntPtr h, uint cmd);
        [DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr h, int i);
        [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
        [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
        [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
        [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
        [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h, int x, int y, int w, int ht, bool repaint);
        [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
        [DllImport("dwmapi.dll")] public static extern int DwmGetWindowAttribute(IntPtr h, int a, out int v, int size);
        [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern bool EnumDisplaySettings(string d, int mode, ref DEVMODE dm);
        [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int ChangeDisplaySettings(ref DEVMODE dm, int flags);
        [DllImport("shlwapi.dll", CharSet = CharSet.Unicode)] public static extern bool PathFindOnPath(StringBuilder file, IntPtr dirs);

        public static void Focus(IntPtr h)
        {
            if (IsIconic(h)) ShowWindow(h, 9);
            keybd_event(0x12, 0, 0, UIntPtr.Zero);
            keybd_event(0x12, 0, 2, UIntPtr.Zero);
            BringWindowToTop(h);
            SetForegroundWindow(h);
        }

        public static string Which(string name)
        {
            var exe = name.EndsWith(".exe", StringComparison.OrdinalIgnoreCase) ? name : name + ".exe";
            foreach (var hive in new[] { Microsoft.Win32.Registry.CurrentUser, Microsoft.Win32.Registry.LocalMachine })
            {
                using (var k = hive.OpenSubKey(@"SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\" + exe))
                {
                    var v = k == null ? null : k.GetValue(null) as string;
                    if (!string.IsNullOrEmpty(v)) return Environment.ExpandEnvironmentVariables(v.Trim('"'));
                }
            }
            foreach (var n in new[] { exe, name })
            {
                var sb = new StringBuilder(n, 1024);
                if (PathFindOnPath(sb, IntPtr.Zero)) return sb.ToString();
            }
            return null;
        }

        public static string Modes()
        {
            var seen = new List<string>();
            var dm = new DEVMODE(); dm.dmSize = (short)Marshal.SizeOf(dm);
            for (var i = 0; EnumDisplaySettings(null, i, ref dm); i++)
            {
                var m = dm.dmPelsWidth + "x" + dm.dmPelsHeight;
                if (!seen.Contains(m)) seen.Add(m);
            }
            return string.Join(" ", seen);
        }

        public static int SetResolution(int w, int h)
        {
            var dm = new DEVMODE(); dm.dmSize = (short)Marshal.SizeOf(dm);
            EnumDisplaySettings(null, -1, ref dm);
            dm.dmPelsWidth = w; dm.dmPelsHeight = h; dm.dmFields = 0x80000 | 0x100000;
            return ChangeDisplaySettings(ref dm, 1);
        }
    }
}
