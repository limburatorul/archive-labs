using System.Runtime.InteropServices;
using System.Windows;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace ArchiveLabs;

/// <summary>
/// The icon of a kind of file (by its extension; nothing is read from disk), one per kind: ours for an archive, drawn
/// here (and written as the .ico files Explorer shows, by tests\ArchiveLabs.Check --icons), Windows' for the rest.
/// </summary>
static class ShellIcon
{
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    struct FileInfo
    {
        public IntPtr Icon;
        public int Index;
        public uint Attributes;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 260)] public string DisplayName;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 80)] public string TypeName;
    }

    [DllImport("shell32.dll", CharSet = CharSet.Unicode)]
    static extern IntPtr SHGetFileInfo(string path, uint attributes, ref FileInfo info, uint size, uint flags);
    [DllImport("user32.dll")]
    static extern bool DestroyIcon(IntPtr icon);

    static readonly Dictionary<string, ImageSource?> Cache = new(StringComparer.OrdinalIgnoreCase);

    public static ImageSource? For(string name, bool folder)
    {
        string ext = System.IO.Path.GetExtension(name);
        // an archive gets ours, not that of whichever program Windows opens its type with (WinRAR's on a .7z, say)
        bool archive = !folder && SevenZip.IsArchive(name);
        string key = folder ? "\\" : archive ? "archive" + ext : ext;
        if (Cache.TryGetValue(key, out var icon)) return icon;
        if (archive) return Cache[key] = Archive(ext);
        var info = new FileInfo();
        // SHGFI_ICON | SHGFI_USEFILEATTRIBUTES, the large (32 px) icon: drawn at 16 it stays sharp at 150 and 200%
        SHGetFileInfo(folder ? "folder" : "file" + key, folder ? 0x10u : 0x80u, ref info, (uint)Marshal.SizeOf<FileInfo>(), 0x110);
        if (info.Icon != IntPtr.Zero)
        {
            icon = System.Windows.Interop.Imaging.CreateBitmapSourceFromHIcon(info.Icon, Int32Rect.Empty, BitmapSizeOptions.FromEmptyOptions());
            icon.Freeze();
            DestroyIcon(info.Icon);
        }
        return Cache[key] = icon;
    }

    static SolidColorBrush Brush(uint argb) => new(Color.FromArgb((byte)(argb >> 24), (byte)(argb >> 16), (byte)(argb >> 8), (byte)argb));

    /// <summary>
    /// A page with a zipper and the format on a coloured label, on a 32 grid: the label's colour tells the family apart
    /// at 16 px, its text reads at 32. 7z teal (ours), zip orange, rar purple, tar and its compressions green, disk images grey.
    /// </summary>
    public static ImageSource Archive(string ext)
    {
        string label = ext.TrimStart('.').ToUpperInvariant();
        if (label.Length > 4) label = label.Substring(0, 4);
        uint color = label switch
        {
            "7Z" => 0xFF14A3B8,
            "ZIP" => 0xFFFF9500,
            "RAR" => 0xFFAF52DE,
            "TAR" or "GZ" or "TGZ" or "GZIP" or "XZ" or "TXZ" or "BZ2" or "TBZ" or "TBZ2" or "ZST" or "TZST" or "LZMA" or "Z" => 0xFF34C759,
            "ISO" or "IMG" or "VHD" or "VHDX" or "WIM" or "DMG" => 0xFF8E8E93,
            _ => 0xFF007AFF,
        };
        var drawing = new DrawingGroup();
        using (var dc = drawing.Open())
        {
            dc.DrawRectangle(Brushes.Transparent, null, new Rect(0, 0, 32, 32));   // the whole grid, so it lines up with the others
            var paper = new LinearGradientBrush(Color.FromRgb(0xFF, 0xFF, 0xFF), Color.FromRgb(0xE8, 0xE8, 0xED), 90);
            dc.DrawRoundedRectangle(paper, new Pen(Brush(0x40000000), 0.75), new Rect(6.5, 1.5, 19, 29), 3, 3);
            var teeth = Brush(0xFF8E8E93);
            for (int i = 0; i < 6; i++) dc.DrawRectangle(teeth, null, new Rect(i % 2 == 0 ? 14 : 16, 3 + i * 2.2, 2, 1.4));
            dc.DrawRoundedRectangle(Brush(color), null, new Rect(3, 17.5, 26, 10), 2.5, 2.5);
            var text = new FormattedText(label, System.Globalization.CultureInfo.InvariantCulture, FlowDirection.LeftToRight,
                new Typeface(new FontFamily("Segoe UI"), FontStyles.Normal, FontWeights.Bold, FontStretches.Normal),
                label.Length > 3 ? 6 : 7.5, Brushes.White, 1.0);
            dc.DrawText(text, new Point(16 - text.Width / 2, 22.5 - text.Height / 2));
        }
        var image = new DrawingImage(drawing);
        image.Freeze();
        return image;
    }
}
