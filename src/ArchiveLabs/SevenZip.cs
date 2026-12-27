using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Text;
using System.Text.RegularExpressions;

namespace ArchiveLabs;

/// <summary>One file or folder inside an archive. Path uses backslashes, as 7-Zip lists it.</summary>
public sealed record Entry(string Path, bool IsFolder, long Size, long Packed, DateTime? Modified, bool Encrypted, string Crc = "", string Method = "");

/// <summary>What an archive holds. Compound: a .tar inside .gz/.xz/.bz2/.zst, listed and extracted as the tar.</summary>
/// Props: what 7-Zip says about the archive itself (Method, Solid, Physical Size, Volumes…).
public sealed record Listing(string Type, bool Compound, IReadOnlyList<Entry> Entries, IReadOnlyDictionary<string, string>? Props = null);

public enum Format { SevenZip, Zip, Tar, TarGz, TarXz, Rar }

public class ArchiveException(string message) : Exception(message);

/// <summary>
/// What a job works through, for the detailed progress: the files in the order 7-Zip takes them (it counts its percent
/// in their bytes), the archive being written (Output, to show how big it has grown), or the archive's packed size.
/// </summary>
public sealed record Work(IReadOnlyList<(string Name, long Size)> Files, string? Output, long Packed);

/// <summary>The archive is encrypted and no password, or the wrong one, was given.</summary>
public sealed class PasswordNeededException(bool wrong) : ArchiveException(wrong ? "Wrong password." : "This archive needs a password.")
{
    public bool Wrong { get; } = wrong;
}

/// <summary>
/// The 7-Zip engine: 7z.exe and 7z.dll shipped beside the app in 7-Zip\, run as a process. Nothing is linked in, so the
/// LGPL parts stay a separate program, replaceable as the licence asks.
///
/// Passwords go through standard input, never the command line, where any process of the user could read them.
/// Names of items go through a UTF-8 list file with wildcards off (-spd), so [a].txt or thousands of items work.
///
/// RAR: 7-Zip reads every RAR, but only WinRAR's Rar.exe can write one (the format is closed, and the unRAR licence
/// forbids using its code to make RAR archives). Rar.exe can't be shipped without RARLAB's permission, so RAR is
/// offered for creating only where WinRAR is installed, and runs that copy.
/// </summary>
public static class SevenZip
{
    public static string Exe { get; set; } = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "7-Zip", "7z.exe");

    /// <summary>What the app opens: the formats 7-Zip reads that people meet as files.</summary>
    public static readonly string[] Extensions =
        [".7z", ".zip", ".rar", ".tar", ".gz", ".tgz", ".xz", ".txz", ".bz2", ".tbz2", ".zst", ".lz", ".lzma", ".cab", ".iso", ".wim", ".arj", ".z", ".cpio", ".rpm", ".deb", ".001"];

    /// <summary>7-Zip's module that turns a 7z into an .exe unpacking itself, shipped beside 7z.exe.</summary>
    public static string SfxModule => Path.Combine(Path.GetDirectoryName(Exe)!, "7z.sfx");

    /// <summary>WinRAR's command line, when WinRAR is installed; null otherwise.</summary>
    public static string? RarExe { get; set; } = new[] { Environment.SpecialFolder.ProgramFiles, Environment.SpecialFolder.ProgramFilesX86 }
        .Select(f => Path.Combine(Environment.GetFolderPath(f), "WinRAR", "Rar.exe")).FirstOrDefault(File.Exists);

    static readonly (Format Format, string Name, string Extension)[] All =
        [(Format.SevenZip, "7z", ".7z"), (Format.Zip, "ZIP", ".zip"), (Format.Rar, "RAR", ".rar"), (Format.Tar, "TAR", ".tar"), (Format.TarGz, "TAR.GZ", ".tar.gz"), (Format.TarXz, "TAR.XZ", ".tar.xz")];

    /// <summary>The formats this computer can write: RAR only with WinRAR installed.</summary>
    public static IEnumerable<(Format Format, string Name, string Extension)> Formats => All.Where(f => f.Format != Format.Rar || RarExe is not null);

    /// <summary>ZIP never said how to write a password's letters as bytes, so 7-Zip refuses anything beyond plain ASCII there.</summary>
    public const string ZipPasswordRule = /*T*/ "A ZIP password can only have letters without accents, digits, spaces and the usual symbols. Use 7z for any other password.";
    public static bool Ascii(string s) => s.All(c => c is >= ' ' and <= '~');

    /// <summary>Rar.exe reads a password from standard input in Windows' ANSI code page (1252 in western Europe), not UTF-8.</summary>
    static Encoding Ansi => Encoding.GetEncoding(Encoding.Default.CodePage, EncoderFallback.ExceptionFallback, DecoderFallback.ExceptionFallback);

    public const string RarPasswordRule = /*T*/ "WinRAR can't take this password from Archive Labs: it has letters outside this Windows' character set. Use 7z, or a password without them.";

    /// <summary>Whether WinRAR gets this password intact (every letter is in the ANSI code page).</summary>
    public static bool RarCanTake(string password)
    {
        try { Ansi.GetBytes(password); return true; }
        catch (EncoderFallbackException) { return false; }
    }

    public static bool IsArchive(string path) => Extensions.Any(e => path.EndsWith(e, StringComparison.OrdinalIgnoreCase));
    public static bool HasPassword(Format f) => f is Format.SevenZip or Format.Zip or Format.Rar;
    public static bool HasLevels(Format f) => f != Format.Tar;
    /// <summary>7z, zip, rar and tar take files into an existing archive; a .tar.gz is written whole every time.</summary>
    public static bool CanUpdate(Format f) => f is Format.SevenZip or Format.Zip or Format.Tar or Format.Rar;
    public static string ExtensionOf(Format f) => All.First(x => x.Format == f).Extension;

    /// <summary>The archive's format, when this app can also write it (add to it, delete from it); null otherwise.</summary>
    public static Format? Writable(Listing l) => l.Compound ? null : l.Type switch
    {
        "7z" => Format.SevenZip, "zip" => Format.Zip, "tar" => Format.Tar,
        "Rar" or "Rar5" when RarExe is not null => Format.Rar,
        _ => null,
    };

    /// <summary>The name without .7z, .zip, .tar.gz…: what "Extract to folder" calls the folder.</summary>
    public static string BaseName(string archive)
    {
        string name = Path.GetFileName(archive);
        foreach (string ext in (string[])[".tar.gz", ".tar.xz", ".tar.bz2", ".tar.zst"])
            if (name.EndsWith(ext, StringComparison.OrdinalIgnoreCase)) return name.Substring(0, name.Length - ext.Length);
        return Path.GetFileNameWithoutExtension(name);
    }

    /// <summary>Where "Add" proposes to write: beside the first item, named after it, or after its folder for several.</summary>
    public static string DefaultArchive(IReadOnlyList<string> paths, Format format)
    {
        string first = Compat.TrimEnd(paths[0]);
        string folder = Path.GetDirectoryName(first) ?? first;
        string name = paths.Count == 1
            ? Directory.Exists(first) ? Path.GetFileName(first) : Path.GetFileNameWithoutExtension(first)
            : Path.GetFileName(folder);
        if (string.IsNullOrEmpty(name)) name = "Archive";   // a drive root: C:\ has no name
        return Path.Combine(folder, name + ExtensionOf(format));
    }

    /// <summary>
    /// The files a compression will take, named as in the archive and in 7-Zip's order: sorted by path, folder by folder,
    /// letters compared without case. Folders it can't read are left out here; 7-Zip reports them itself.
    /// </summary>
    public static Work Plan(IReadOnlyList<string> paths, string archive)
    {
        var files = new List<(string Name, long Size)>();
        void Walk(DirectoryInfo dir, string name)
        {
            FileSystemInfo[] items;
            try { items = dir.GetFileSystemInfos(); }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException or System.Security.SecurityException) { return; }
            foreach (var item in items)
            {
                if (item is FileInfo f) files.Add((name + "\\" + f.Name, f.Length));
                // a junction or link is stored as itself, not followed (and could loop)
                else if ((item.Attributes & FileAttributes.ReparsePoint) == 0) Walk((DirectoryInfo)item, name + "\\" + item.Name);
            }
        }
        foreach (string p in paths.Select(Compat.TrimEnd))
        {
            if (File.Exists(p)) files.Add((Path.GetFileName(p), new FileInfo(p).Length));
            else if (Directory.Exists(p)) Walk(new DirectoryInfo(p), Path.GetFileName(p) is { Length: > 0 } n ? n : "");
        }
        files.Sort((a, b) => ComparePaths(a.Name, b.Name));
        return new Work(files, archive, 0);
    }

    /// <summary>The files an extraction writes, in the archive's order (the order 7-Zip reads them), only those under items when given.</summary>
    public static Work Plan(Listing listing, IReadOnlyList<string>? items, string archive)
    {
        bool Wanted(string path) => items is null || items.Any(i => path.Equals(i, StringComparison.OrdinalIgnoreCase)
            || path.StartsWith(i + "\\", StringComparison.OrdinalIgnoreCase));
        var files = listing.Entries.Where(e => !e.IsFolder && Wanted(e.Path)).ToList();
        long packed = items is null && File.Exists(archive) ? new FileInfo(archive).Length : files.Sum(e => e.Packed);
        return new Work(files.Select(e => (e.Path, e.Size)).ToList(), null, packed);
    }

    /// <summary>7-Zip's order for names in an archive: part by part, without case (a\b before a.b).</summary>
    public static int ComparePaths(string a, string b)
    {
        string[] x = a.Split('\\'), y = b.Split('\\');
        for (int i = 0; i < Math.Min(x.Length, y.Length); i++)
            if (string.Compare(x[i], y[i], StringComparison.OrdinalIgnoreCase) is var c and not 0) return c;
        return x.Length.CompareTo(y.Length);
    }

    public static async Task<Listing> ListAsync(string archive, string? password, CancellationToken ct = default)
    {
        var r = await RunAsync(["l", "-slt", "-sccUTF-8", archive], password, null, ct);
        var (type, entries, props) = Parse(r.Output);
        // xz and zstd keep no name inside: then the archive's own name says whether it is a tar
        if (type is "gzip" or "bzip2" or "xz" or "zstd" && entries.Count == 1 && (entries[0].Path.EndsWith(".tar", StringComparison.OrdinalIgnoreCase)
            || entries[0].Path.Length == 0 && (Path.GetFileName(archive).IndexOf(".tar.", StringComparison.OrdinalIgnoreCase) >= 0
                || new[] { ".tgz", ".txz", ".tbz2", ".tzst" }.Any(x => archive.EndsWith(x, StringComparison.OrdinalIgnoreCase)))))
        {
            var inner = await PipeAsync(["x", "-so", "-bso0", archive], ["l", "-slt", "-sccUTF-8", "-si", "-ttar"], null, ct);
            return new Listing(type, true, Parse(inner.Output).Entries, props);
        }
        return new Listing(type, false, entries, props);
    }

    /// <summary>
    /// Extracts everything, or the named items (folders with what is inside them), keeping their paths in the archive.
    /// A file already there is never overwritten: the new one gets a numbered name. Returns 7-Zip's warnings, or null.
    /// </summary>
    public static async Task<string?> ExtractAsync(string archive, bool compound, string destination, IReadOnlyList<string>? items,
        string? password, IProgress<int>? progress, CancellationToken ct = default)
    {
        using var list = ListFile.For(items);
        // the archive's name must come before the list: 7-Zip takes the first name it meets for the archive
        List<string> x = ["x", "-o" + destination, "-aou", "-y", "-bso0", "-bsp2", "-sccUTF-8"];
        var r = compound
            ? await PipeAsync(["x", "-so", "-bso0", "-bsp2", archive], [.. x, "-si", "-ttar", .. list.Args], progress, ct)
            : await RunAsync([.. x, archive, .. list.Args], password, progress, ct);
        return r.Warnings;
    }

    /// <summary>
    /// Compresses the paths into the archive (into an existing one where the format allows). volumeSize: parts of that
    /// many bytes (name.7z.001, .002…; name.part1.rar), for a new archive only. selfExtracting: a 7z as an .exe that
    /// unpacks itself, named archive (…\name.exe).
    /// </summary>
    public static async Task<string?> AddAsync(string archive, IReadOnlyList<string> paths, Format format, int level, string? password,
        bool encryptNames, IProgress<int>? progress, CancellationToken ct = default, long volumeSize = 0, bool selfExtracting = false)
    {
        if (selfExtracting && format != Format.SevenZip) throw new ArchiveException("Only a 7z archive can unpack itself.");
        if (volumeSize > 0 && (selfExtracting || File.Exists(archive))) throw new ArchiveException("Parts can only be made for a new archive.");
        if (format == Format.Zip && password is not null && !Ascii(password)) throw new ArchiveException(ZipPasswordRule);
        if (format == Format.Rar && password is not null && !RarCanTake(password)) throw new ArchiveException(RarPasswordRule);
        bool existed = File.Exists(archive);
        if (existed && !CanUpdate(format)) throw new ArchiveException("This format can't be added to: choose a new name.");
        using var list = ListFile.For(paths);
        try
        {
            if (format == Format.Rar)
                // levels 0-5 in RAR; the same Store…Ultra steps as 7-Zip's 0, 1, 3, 5, 7, 9
                // no -r: a folder goes in whole anyway, and -r would also pick up every same-named file in subfolders
                return await RarAsync(["a", "-ep1", "-m" + (level switch { 0 => 0, 1 => 1, <= 3 => 2, <= 5 => 3, <= 7 => 4, _ => 5 }), "-ma5", "-scfl", "-idc", "-y",
                    .. password is null ? (string[])[] : [encryptNames ? "-hp" : "-p"], .. volumeSize > 0 ? (string[])["-v" + volumeSize + "b"] : [],
                    archive, "@" + list.Path], password, progress, ct);
            Result r;
            if (format is Format.TarGz or Format.TarXz)
            {
                // tar first, then compressed: 7-Zip writes one format per run, so the tar streams from one into the other
                string inner = Path.GetFileNameWithoutExtension(archive);
                if (!inner.EndsWith(".tar", StringComparison.OrdinalIgnoreCase)) inner += ".tar";
                r = await PipeAsync(["a", "-ttar", "-so", "-an", "-bso0", "-bsp2", .. list.Args],
                    ["a", format == Format.TarGz ? "-tgzip" : "-txz", "-mx" + level, "-si" + inner, "-bso0", "-bsp0", .. Volumes(volumeSize), archive], progress, ct);
            }
            else
            {
                List<string> args = ["a", format switch { Format.SevenZip => "-t7z", Format.Zip => "-tzip", _ => "-ttar" }, "-bso0", "-bsp2", "-sccUTF-8"];
                if (HasLevels(format)) args.Add("-mx" + level);
                args.AddRange(Volumes(volumeSize));
                if (selfExtracting) args.Add("-sfx" + SfxModule);
                if (password is not null && HasPassword(format))
                {
                    args.Add("-p");   // asks twice, on standard input
                    if (format == Format.Zip) args.Add("-mem=AES256");
                    if (format == Format.SevenZip && encryptNames) args.Add("-mhe=on");
                }
                r = await RunAsync([.. args, archive, .. list.Args], password, progress, ct);
            }
            return r.Warnings;
        }
        catch when (!existed)
        {
            // a cancelled or failed new archive is only a broken file, and so are its parts
            foreach (string part in PartsOf(archive)) File.Delete(part);
            throw;
        }
    }

    static IEnumerable<string> Volumes(long size) => size > 0 ? ["-v" + size + "b"] : [];

    /// <summary>The archive's file, or its parts when it was made in parts: name.7z.001…, name.part1.rar….</summary>
    public static List<string> PartsOf(string archive)
    {
        if (File.Exists(archive)) return [archive];
        string folder = Path.GetDirectoryName(archive)!, name = Path.GetFileName(archive);
        if (!Directory.Exists(folder)) return [];
        string rar = Path.GetFileNameWithoutExtension(archive) + ".part";
        return Directory.GetFiles(folder).Where(f =>
        {
            string n = Path.GetFileName(f);
            return n.StartsWith(name + ".", StringComparison.OrdinalIgnoreCase) && n.Substring(name.Length + 1).All(char.IsDigit)
                || archive.EndsWith(".rar", StringComparison.OrdinalIgnoreCase) && n.StartsWith(rar, StringComparison.OrdinalIgnoreCase) && n.EndsWith(".rar", StringComparison.OrdinalIgnoreCase);
        }).OrderBy(f => f, StringComparer.OrdinalIgnoreCase).ToList();
    }

    /// <summary>Reads every file to check it against its checksum. Damage is an ArchiveException naming the files.</summary>
    public static async Task<string?> TestAsync(string archive, string? password, IProgress<int>? progress, CancellationToken ct = default) =>
        (await RunAsync(["t", "-bso0", "-bsp2", "-sccUTF-8", archive], password, progress, ct)).Warnings;

    /// <summary>What renaming item to newName means for every entry: a folder takes what is inside it along.</summary>
    public static List<(string From, string To)> RenamePairs(Listing listing, string item, string newName)
    {
        int cut = item.LastIndexOf('\\');
        string to = (cut >= 0 ? item.Substring(0, cut + 1) : "") + newName;
        var pairs = listing.Entries.Where(e => e.Path.Equals(item, StringComparison.OrdinalIgnoreCase))
            .Select(e => (e.Path, to)).ToList();
        pairs.AddRange(listing.Entries.Where(e => e.Path.StartsWith(item + "\\", StringComparison.OrdinalIgnoreCase))
            .Select(e => (e.Path, to + e.Path.Substring(item.Length))));
        // a folder that is only in its files' paths has no entry of its own: its files carry the name
        return pairs;
    }

    /// <summary>Renames inside the archive: each From becomes To (7z, zip, tar; RAR through WinRAR).</summary>
    public static async Task RenameAsync(string archive, IReadOnlyList<(string From, string To)> pairs, string? password, CancellationToken ct = default)
    {
        if (archive.EndsWith(".rar", StringComparison.OrdinalIgnoreCase))
        {
            await RarAsync(["rn", "-idc", "-y", archive, .. pairs.SelectMany(p => (string[])[p.From, p.To])], password, null, ct);
            return;
        }
        using var list = ListFile.For(pairs.SelectMany(p => (string[])[p.From, p.To]).ToList());
        await RunAsync(["rn", "-bso0", "-bsp0", "-sccUTF-8", archive, .. list.Args], password, null, ct);
    }

    public static async Task DeleteAsync(string archive, IReadOnlyList<string> items, string? password, CancellationToken ct = default)
    {
        if (archive.EndsWith(".rar", StringComparison.OrdinalIgnoreCase))
        {
            // Rar.exe deletes a folder's entry alone: name what is inside it too
            using var rarList = ListFile.For(items.SelectMany(i => (string[])[i, i + "\\*"]).ToList());
            await RarAsync(["d", "-scfl", "-idc", "-y", archive, "@" + rarList.Path], password, null, ct);
            return;
        }
        using var list = ListFile.For(items);
        await RunAsync(["d", "-bso0", "-bsp0", "-sccUTF-8", archive, .. list.Args], password, null, ct);
    }

    /// <summary>Reads 7-Zip's technical listing (-slt): a header block for the archive, then a block per item.</summary>
    public static (string Type, List<Entry> Entries, Dictionary<string, string> Props) Parse(string output)
    {
        string type = "";
        var props = new Dictionary<string, string>();
        var entries = new List<Entry>();
        var block = new Dictionary<string, string>();
        bool items = false;
        foreach (string line in output.Split('\n').Select(l => l.TrimEnd('\r')).Append(""))
        {
            if (line == "----------") { items = true; block.Clear(); continue; }
            int eq = line.IndexOf(" = ", StringComparison.Ordinal);
            if (eq > 0) { block[line.Substring(0, eq)] = line.Substring(eq + 3); continue; }
            if (line.Length != 0) continue;
            if (!items)
            {
                if (block.TryGetValue("Type", out string? t)) { type = t; props = new Dictionary<string, string>(block); }
            }
            else if (block.Count > 0)
                entries.Add(new Entry(block.GetValueOrDefault("Path", ""),   // xz and zstd hold one stream with no name
                    block.GetValueOrDefault("Folder") == "+" || block.GetValueOrDefault("Attributes", "").StartsWith("D", StringComparison.Ordinal),
                    long.TryParse(block.GetValueOrDefault("Size"), out long size) ? size : 0,
                    long.TryParse(block.GetValueOrDefault("Packed Size"), out long packed) ? packed : 0,
                    DateTime.TryParse(block.GetValueOrDefault("Modified"), CultureInfo.InvariantCulture, DateTimeStyles.None, out var m) ? m : null,
                    block.GetValueOrDefault("Encrypted") == "+", block.GetValueOrDefault("CRC", ""), block.GetValueOrDefault("Method", "")));
            block.Clear();
        }
        return (type, entries, props);
    }

    sealed record Result(string Output, string? Warnings);

    static ProcessStartInfo Start(IEnumerable<string> args)
    {
        // .NET Framework opens a child's standard input as text in this encoding and at once writes its byte order mark,
        // which with code page 65001 (Windows' "Beta: UTF-8" option, or a UTF-8 console) is three bytes in front of
        // a tar or a password. UTF-16 without a mark writes none, and setting it touches no console. Only raw bytes go in.
        Console.InputEncoding = new UnicodeEncoding(false, false);
        var psi = new ProcessStartInfo(Exe)
        {
            UseShellExecute = false, CreateNoWindow = true,
            RedirectStandardInput = true, RedirectStandardOutput = true, RedirectStandardError = true,
            StandardOutputEncoding = Encoding.UTF8, StandardErrorEncoding = Encoding.UTF8,
            Arguments = string.Join(" ", args.Select(Compat.Quote)),
        };
        return psi;
    }

    /// <summary>
    /// The password as the program reads it, written as bytes so no BOM or console code page gets in: UTF-8 for 7-Zip
    /// (it decodes it so with -sccUTF-8, so "wörd" here is the same password as "wörd" typed in 7-Zip or WinRAR), ANSI
    /// for Rar.exe. Then input is closed: a program asking for a password it wasn't given gives up instead of waiting.
    /// </summary>
    static async Task Answer(Process p, string? lines, Encoding encoding)
    {
        try
        {
            if (!string.IsNullOrEmpty(lines))
            {
                byte[] bytes = encoding.GetBytes(lines);
                await p.StandardInput.BaseStream.WriteAsync(bytes, 0, bytes.Length);
            }
            p.StandardInput.Close();
        }
        catch (IOException) { }   // it already stopped, without reading: its exit code and errors say why
    }

    static Task Exited(Process p) => Task.Run(() => p.WaitForExit());

    static async Task<Result> RunAsync(IEnumerable<string> args, string? password, IProgress<int>? progress, CancellationToken ct)
    {
        using var p = Process.Start(Start(args))!;
        using var kill = ct.Register(() => Kill(p));
        // 7-Zip asks for a password here when it needs one: twice when creating
        await Answer(p, password is null ? null : password + "\n" + password + "\n", new UTF8Encoding(false));
        var output = p.StandardOutput.ReadToEndAsync();
        var errors = ReadErrorsAsync(p.StandardError, progress);
        await Exited(p);
        return Check(p.ExitCode, await output, await errors, ct);
    }

    /// <summary>The first 7-Zip's standard output into the second's standard input. Progress and failure: the first's.</summary>
    static async Task<Result> PipeAsync(IEnumerable<string> from, IEnumerable<string> to, IProgress<int>? progress, CancellationToken ct)
    {
        using var a = Process.Start(Start(from))!;
        using var b = Process.Start(Start(to))!;
        using var kill = ct.Register(() => { Kill(a); Kill(b); });
        a.StandardInput.Close();
        var errorsA = ReadErrorsAsync(a.StandardError, progress);
        var errorsB = ReadErrorsAsync(b.StandardError, null);
        var output = b.StandardOutput.ReadToEndAsync();
        try { await a.StandardOutput.BaseStream.CopyToAsync(b.StandardInput.BaseStream); }
        // the second stopped reading (a tar ends before the zero padding after it, or it failed: its exit code says which);
        // the rest of the first's output is drained, or it waits forever to write it
        catch (IOException) { await a.StandardOutput.BaseStream.CopyToAsync(Stream.Null); }
        try { b.StandardInput.Close(); } catch (IOException) { }
        await Task.WhenAll(Exited(a), Exited(b));
        var first = Check(a.ExitCode, "", await errorsA, ct);
        var second = Check(b.ExitCode, await output, await errorsB, ct);
        return second with { Warnings = first.Warnings ?? second.Warnings };
    }

    /// <summary>Rar.exe: it reads a password once, draws its progress on standard output and says what went wrong by exit code.</summary>
    static async Task<string?> RarAsync(IEnumerable<string> args, string? password, IProgress<int>? progress, CancellationToken ct)
    {
        var psi = Start(args);
        psi.FileName = RarExe ?? throw new ArchiveException("WinRAR is not installed.");
        using var p = Process.Start(psi)!;
        using var kill = ct.Register(() => Kill(p));
        await Answer(p, password is null ? null : password + "\n", Ansi);
        var output = ReadErrorsAsync(p.StandardOutput, progress);
        var errors = ReadErrorsAsync(p.StandardError, null);
        await Exited(p);
        ct.ThrowIfCancellationRequested();
        // 0 fine, 1 warnings, 11 wrong password, 255 stopped; the rest failed
        if (p.ExitCode == 11) throw new PasswordNeededException(wrong: true);
        string said = await errors is { Length: > 0 } e ? e : await output;
        if (p.ExitCode >= 2) throw new ArchiveException(said.Length > 0 ? said : $"WinRAR stopped with code {p.ExitCode}.");
        return p.ExitCode == 1 ? said : null;
    }

    static void Kill(Process p)
    {
        try { p.Kill(); }
        catch (Exception e) when (e is InvalidOperationException or System.ComponentModel.Win32Exception) { }   // already gone, or going
    }

    static readonly Regex Percent = new(@"(\d+)%", RegexOptions.Compiled);

    /// <summary>Standard error carries both the progress (" 42% 3 + name", redrawn with \r and \b) and the errors.</summary>
    static async Task<string> ReadErrorsAsync(StreamReader reader, IProgress<int>? progress)
    {
        var all = new StringBuilder();
        var buffer = new char[4096];
        int n;
        while ((n = await reader.ReadAsync(buffer, 0, buffer.Length)) > 0)
        {
            var chunk = new string(buffer, 0, n);
            all.Append(chunk);
            if (progress is not null && Percent.Matches(chunk) is { Count: > 0 } found) progress.Report(int.Parse(found[found.Count - 1].Groups[1].Value));
        }
        return string.Join("\n", all.ToString().Split('\r', '\n', '\b').Select(l => l.Trim())
            .Where(l => l.Length > 0 && !Regex.IsMatch(l, @"^(\d+M Scan|\d+%)")));
    }

    static Result Check(int code, string output, string errors, CancellationToken ct)
    {
        ct.ThrowIfCancellationRequested();
        // not in the listing's "Path = " lines, where a file may well be called "Wrong password.txt"
        if (errors.IndexOf("Wrong password", StringComparison.OrdinalIgnoreCase) >= 0) throw new PasswordNeededException(wrong: true);
        // asked for a password and found input closed: "Break signaled" (the question itself is hidden with -bso0)
        if ((output + "\n" + errors).Split('\n').Any(l => l.TrimStart().StartsWith("Enter password", StringComparison.Ordinal) || l.Trim() == "Break signaled"))
            throw new PasswordNeededException(wrong: false);
        // 0 fine, 1 warnings (a file was in use…), 2 fatal, 7 command line, 8 out of memory, 255 stopped
        if (code >= 2) throw new ArchiveException(errors.Length > 0 ? errors : $"7-Zip stopped with code {code}.");
        return new Result(output, code == 1 && errors.Length > 0 ? errors : null);
    }

    /// <summary>The items as a UTF-8 list file 7-Zip reads with @, taken literally (-spd); none = everything.</summary>
    sealed class ListFile : IDisposable
    {
        string? path;
        public string? Path => path;
        public IEnumerable<string> Args => path is null ? [] : ["-spd", "-scsUTF-8", "@" + path];

        public static ListFile For(IReadOnlyList<string>? items)
        {
            var l = new ListFile();
            if (items is { Count: > 0 })
            {
                l.path = System.IO.Path.GetTempFileName();
                File.WriteAllLines(l.path, items, new UTF8Encoding(false));
            }
            return l;
        }

        public void Dispose()
        {
            if (path is not null) File.Delete(path);
        }
    }
}
