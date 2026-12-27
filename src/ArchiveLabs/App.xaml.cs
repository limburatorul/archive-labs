using System.Diagnostics;
using System.IO;
using System.IO.Pipes;
using System.Security.Principal;
using System.Windows;
using static ArchiveLabs.Strings;

namespace ArchiveLabs;

/// <summary>
///   ArchiveLabs.exe                         the window
///   ArchiveLabs.exe file.7z                 open an archive (double click, "Open with")
///   ArchiveLabs.exe --extract-here a.zip    the Explorer menu: extract beside the archive
///   ArchiveLabs.exe --extract-folder a.zip  ... into a folder named after it
///   ArchiveLabs.exe --add|--add-7z|--add-zip path…   "Add to archive…", "Compress to .7z", "Compress to .zip"
/// </summary>
public partial class App : Application
{
    public static Settings Settings { get; private set; } = new();

    protected override async void OnStartup(StartupEventArgs e)
    {
        base.OnStartup(e);
        // Windows 7: many of its display drivers (VirtualBox's 3D one among them) draw WPF windows shrunk into a corner
        // over black. Drawing in software is always right there, and this window is light enough not to feel it.
        if (Environment.OSVersion.Version < new Version(6, 2))
            System.Windows.Media.RenderOptions.ProcessRenderMode = System.Windows.Interop.RenderMode.SoftwareOnly;
        Settings = Settings.Load();
        ApplyTheme();
        EventManager.RegisterClassHandler(typeof(Window), FrameworkElement.LoadedEvent, new RoutedEventHandler((w, _) => TitleBar((Window)w)));
        Microsoft.Win32.SystemEvents.UserPreferenceChanged += (_, _) => Dispatcher.Invoke(ApplyTheme);   // Windows switched light/dark
        _ = Task.Run(Settings.WriteCard);   // so File Labs and the other sisters find this copy
        Use(Settings.Language);   // before any window is built: they read their words once
        // The same Han character is drawn differently in Chinese and Japanese: tell WPF which language the text is in,
        // or Simplified Chinese comes out in a Japanese font's shapes on a Windows that isn't Chinese.
        FrameworkElement.LanguageProperty.OverrideMetadata(typeof(FrameworkElement), new FrameworkPropertyMetadata(
            System.Windows.Markup.XmlLanguage.GetLanguage(Code switch { "zh" => "zh-CN", "zh-Hant" => "zh-TW", var c => c })));

        string? verb = e.Args.FirstOrDefault(a => a.StartsWith("--", StringComparison.Ordinal));
        var paths = e.Args.Where(a => !a.StartsWith("--", StringComparison.Ordinal)).Select(Path.GetFullPath).ToList();
        if (verb is not ("--extract-here" or "--extract-folder" or "--add" or "--add-7z" or "--add-zip") || paths.Count == 0)
        {
            new MainWindow(paths.FirstOrDefault()).Show();
            return;
        }

        // From the Explorer menu: no main window, only the dialogs the job needs, then quit.
        ShutdownMode = ShutdownMode.OnExplicitShutdown;
        try
        {
            if (verb.StartsWith("--extract", StringComparison.Ordinal))
                foreach (string archive in paths) await Extract(archive, toFolder: verb == "--extract-folder");
            else if (await Gather(verb, paths) is { } all)
            {
                // every compression asks first (where, level, password): Compress to .7z / .zip only start on that format
                var choice = AddWindow.Ask(null, all, verb switch { "--add-7z" => Format.SevenZip, "--add-zip" => Format.Zip, _ => null });
                if (choice is not null) await AddWindow.Compress(null, all, choice);
            }
        }
        finally { Shutdown(); }
    }

    static async Task Extract(string archive, bool toFolder)
    {
        string folder = Path.GetDirectoryName(archive)!;
        string destination = toFolder ? Path.Combine(folder, SevenZip.BaseName(archive)) : folder;
        // only a .tar.gz and its kin need listing first, to be extracted as the tar inside
        bool maybeTar = new[] { ".gz", ".tgz", ".xz", ".txz", ".bz2", ".tbz2", ".zst" }.Any(x => archive.EndsWith(x, StringComparison.OrdinalIgnoreCase));
        await ProgressWindow.Run(null, T("Extracting {0}", Path.GetFileName(archive)), archive, null, async (password, progress, ct) =>
        {
            bool compound = maybeTar && (await SevenZip.ListAsync(archive, password, ct)).Compound;
            return await SevenZip.ExtractAsync(archive, compound, destination, null, password, progress, ct);
        }, () => SevenZip.Plan(SevenZip.ListAsync(archive, null).GetAwaiter().GetResult(), null, archive));   // names encrypted: no plan, the plain bar
    }

    /// <summary>
    /// Explorer starts one copy of the app per selected item. The first to start collects the others' items over a pipe
    /// until none has come for a moment, and gets them all; the rest hand theirs over and get null.
    /// </summary>
    static async Task<List<string>?> Gather(string verb, List<string> paths)
    {
        string name = $"ArchiveLabs{verb}.{WindowsIdentity.GetCurrent().User}.{Process.GetCurrentProcess().SessionId}";
        using var mutex = new Mutex(true, @"Local\" + name, out bool first);
        if (!first)
        {
            try
            {
                using var client = new NamedPipeClientStream(".", name, PipeDirection.Out);
                await client.ConnectAsync(2000);
                using var writer = new StreamWriter(client);
                foreach (string p in paths) await writer.WriteLineAsync(p);
                return null;
            }
            catch (Exception e) when (e is TimeoutException or IOException) { return paths; }   // the first one stopped listening: do ours alone
        }

        var all = new List<string>(paths);
        while (true)
        {
            using var server = new NamedPipeServerStream(name, PipeDirection.In, NamedPipeServerStream.MaxAllowedServerInstances, PipeTransmissionMode.Byte, PipeOptions.Asynchronous);
            using var quiet = new CancellationTokenSource(TimeSpan.FromMilliseconds(700));
            try { await server.WaitForConnectionAsync(quiet.Token); }
            catch (OperationCanceledException) { break; }
            using var reader = new StreamReader(server);
            while (await reader.ReadLineAsync() is { } line) if (!all.Contains(line, StringComparer.OrdinalIgnoreCase)) all.Add(line);
        }
        mutex.ReleaseMutex();
        return all;
    }

    /// <summary>The colours, light and dark. Dark gets more distance between its greys and a brighter accent (Apple's).</summary>
    static readonly (string Key, string Light, string Dark)[] Palette =
    [
        ("Chrome", "#F5F5F7", "#2B2B2D"),          // toolbar, sidebar, inspector
        ("Content", "#FFFFFF", "#1E1E1F"),         // the list, dialogs
        ("Control", "#FFFFFF", "#3A3A3C"),
        ("ControlBorder", "#26000000", "#1FFFFFFF"),
        ("Popup", "#FBFBFD", "#2C2C2E"),
        ("Separator", "#1A000000", "#1FFFFFFF"),
        ("Text0", "#1D1D1F", "#F5F5F7"),
        ("Text1", "#424245", "#D1D1D6"),
        ("Text2", "#6E6E73", "#98989D"),
        ("Text3", "#AEAEB2", "#636366"),
        ("Accent", "#007AFF", "#0A84FF"),
        ("AccentHover", "#0066D6", "#409CFF"),
        ("AccentTint", "#29007AFF", "#470A84FF"),
        ("OnAccent", "#FFFFFF", "#FFFFFF"),
        ("RowAlt", "#F7F7F9", "#242426"),
        ("Hover", "#0D000000", "#14FFFFFF"),
        ("Pressed", "#1A000000", "#24FFFFFF"),
        ("Track", "#12000000", "#1FFFFFFF"),
        ("Danger", "#FF3B30", "#FF453A"),
        ("Success", "#34C759", "#30D158"),
        ("Thumb", "#59000000", "#66FFFFFF"),
    ];

    public static bool Dark => Settings.Theme switch
    {
        "dark" => true,
        "light" => false,
        // Windows 10 and later; Windows 7 has no such setting and stays light
        _ => Microsoft.Win32.Registry.GetValue(@"HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize", "AppsUseLightTheme", 1) is 0,
    };

    /// <summary>Sets every colour for the theme chosen; open windows change with it.</summary>
    public static void ApplyTheme()
    {
        bool dark = Dark;
        foreach (var (key, light, night) in Palette)
        {
            var brush = new System.Windows.Media.SolidColorBrush((System.Windows.Media.Color)System.Windows.Media.ColorConverter.ConvertFromString(dark ? night : light));
            brush.Freeze();
            Current.Resources[key] = brush;
        }
        foreach (Window w in Current.Windows) TitleBar(w);
    }

    [System.Runtime.InteropServices.DllImport("dwmapi.dll")]
    static extern int DwmSetWindowAttribute(IntPtr window, int attribute, ref int value, int size);

    /// <summary>
    /// Windows' title bar in the theme: dark (Windows 10 2004 and later), and on Windows 11 the toolbar's own colour, so
    /// title bar and toolbar read as one band, as a Mac's unified toolbar. Older Windows ignore what they don't know.
    /// </summary>
    static void TitleBar(Window window)
    {
        var handle = new System.Windows.Interop.WindowInteropHelper(window).Handle;
        if (handle == IntPtr.Zero) return;
        int dark = Dark ? 1 : 0;
        DwmSetWindowAttribute(handle, 20, ref dark, sizeof(int));   // DWMWA_USE_IMMERSIVE_DARK_MODE
        var c = ((System.Windows.Media.SolidColorBrush)Current.Resources[window is MainWindow ? "Chrome" : "Content"]).Color;
        int colour = c.R | c.G << 8 | c.B << 16;
        DwmSetWindowAttribute(handle, 35, ref colour, sizeof(int));   // DWMWA_CAPTION_COLOR
    }

    /// <summary>A message box over the given window, or on its own when there is none (the Explorer commands).</summary>
    public static void Say(Window? owner, string text, MessageBoxImage icon = MessageBoxImage.Information)
    {
        if (owner is { IsVisible: true }) MessageBox.Show(owner, text, "Archive Labs", MessageBoxButton.OK, icon);
        else MessageBox.Show(text, "Archive Labs", MessageBoxButton.OK, icon);
    }

    public static bool Confirm(Window? owner, string text) =>
        (owner is { IsVisible: true } ? MessageBox.Show(owner, text, "Archive Labs", MessageBoxButton.YesNo, MessageBoxImage.Question)
                                      : MessageBox.Show(text, "Archive Labs", MessageBoxButton.YesNo, MessageBoxImage.Question)) == MessageBoxResult.Yes;
}
