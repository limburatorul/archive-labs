using System.ComponentModel;
using System.IO;
using System.Text;

// What .NET Framework 4.8 lacks of the newer .NET this was first written for. 4.8 because it is the one .NET that runs
// on Windows 7 as well as on Windows 11.

namespace System.Runtime.CompilerServices
{
    /// <summary>Lets the compiler write records' init-only properties.</summary>
    [EditorBrowsable(EditorBrowsableState.Never)]
    internal static class IsExternalInit { }
}

namespace ArchiveLabs
{
    static class Compat
    {
        public static TValue? GetValueOrDefault<TKey, TValue>(this IReadOnlyDictionary<TKey, TValue> d, TKey key) where TKey : notnull =>
            d.TryGetValue(key, out var v) ? v : default;
        public static TValue GetValueOrDefault<TKey, TValue>(this IReadOnlyDictionary<TKey, TValue> d, TKey key, TValue fallback) where TKey : notnull =>
            d.TryGetValue(key, out var v) ? v : fallback;

        /// <summary>C:\x\folder\ → C:\x\folder; C:\ stays C:\.</summary>
        public static string TrimEnd(string path) =>
            path.Length > 3 && (path.EndsWith("\\", StringComparison.Ordinal) || path.EndsWith("/", StringComparison.Ordinal)) ? path.TrimEnd('\\', '/') : path;

        /// <summary>
        /// One argument as Windows programs split a command line (CommandLineToArgvW): quoted when it has spaces, with
        /// the backslashes before a quote doubled. The arguments here are paths and switches: never a password.
        /// </summary>
        public static string Quote(string arg)
        {
            if (arg.Length > 0 && arg.IndexOfAny([' ', '\t', '"']) < 0) return arg;
            var s = new StringBuilder("\"");
            int slashes = 0;
            foreach (char c in arg)
            {
                if (c == '\\') { slashes++; continue; }
                s.Append('\\', c == '"' ? slashes * 2 + 1 : slashes).Append(c);
                slashes = 0;
            }
            return s.Append('\\', slashes * 2).Append('"').ToString();
        }
    }
}

namespace ArchiveLabs
{
    using System.Runtime.InteropServices;
    using System.Windows;
    using System.Windows.Interop;

    /// <summary>
    /// Windows' own "Select folder" dialog (IFileOpenDialog with FOS_PICKFOLDERS, Vista and later): WPF on .NET Framework
    /// has none, and WinForms' FolderBrowserDialog is the old tree. Only the methods used are spelled out; the others
    /// hold their place in the vtable.
    /// </summary>
    static class FolderPicker
    {
        public static string? Pick(Window owner, string title, string? initial)
        {
            var dialog = (IFileDialog)new FileOpenDialog();
            try
            {
                dialog.SetOptions(0x20 | 0x40 | 0x800);   // FOS_PICKFOLDERS | FOS_FORCEFILESYSTEM | FOS_PATHMUSTEXIST
                dialog.SetTitle(title);
                if (initial is not null && SHCreateItemFromParsingName(initial, IntPtr.Zero, typeof(IShellItem).GUID, out var start) == 0) dialog.SetFolder(start);
                if (dialog.Show(new WindowInteropHelper(owner).Handle) != 0) return null;   // cancelled
                dialog.GetResult(out var item);
                item.GetDisplayName(0x80058000, out var path);   // SIGDN_FILESYSPATH
                return path;
            }
            finally { Marshal.ReleaseComObject(dialog); }
        }

        [DllImport("shell32.dll", CharSet = CharSet.Unicode, PreserveSig = true)]
        static extern int SHCreateItemFromParsingName(string path, IntPtr bindContext, [MarshalAs(UnmanagedType.LPStruct)] Guid riid, out IShellItem item);

        [ComImport, Guid("DC1C5A9C-E88A-4dde-A5A1-60F82A20AEF7")]
        class FileOpenDialog { }

        [ComImport, Guid("42f85136-db7e-439c-85f1-e4075d135fc8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
        interface IFileDialog
        {
            [PreserveSig] int Show(IntPtr parent);
            void SetFileTypes(); void SetFileTypeIndex(); void GetFileTypeIndex(); void Advise(); void Unadvise();
            void SetOptions(uint options);
            void GetOptions(); void SetDefaultFolder();
            void SetFolder(IShellItem item);
            void GetFolder(); void GetCurrentSelection(); void SetFileName(); void GetFileName();
            void SetTitle([MarshalAs(UnmanagedType.LPWStr)] string title);
            void SetOkButtonLabel(); void SetFileNameLabel();
            void GetResult(out IShellItem item);
        }

        [ComImport, Guid("43826D1E-E718-42EE-BC55-A1E261C37BFE"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
        interface IShellItem
        {
            void BindToHandler(); void GetParent();
            void GetDisplayName(uint sigdn, [MarshalAs(UnmanagedType.LPWStr)] out string name);
        }
    }
}
