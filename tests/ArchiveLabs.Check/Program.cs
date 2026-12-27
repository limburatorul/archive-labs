using System.Text;
using ArchiveLabs;

// Checks the engine on real archives (with the 7-Zip shipped in engine\, and WinRAR's Rar.exe when installed) and the
// translations. Exit code 0 = all passed.
//
//   dotnet run --project tests\ArchiveLabs.Check
//   dotnet run --project tests\ArchiveLabs.Check -- --strings out.json    the list of strings, for a translator
//   dotnet run --project tests\ArchiveLabs.Check -- --icons <folder>      an .ico per archive type, for Explorer (build-release.ps1)

if (args.Length == 2 && args[0] == "--strings") return StringsCheck.Export(args[1]);
if (args.Length == 2 && args[0] == "--icons")
{
    var drawing = new Thread(() => WriteIcons(args[1]));
    drawing.SetApartmentState(ApartmentState.STA);   // WPF draws only on such a thread
    drawing.Start();
    drawing.Join();
    return 0;
}

int failed = 0;
void Check(bool ok, string what)
{
    Console.WriteLine((ok ? "ok    " : "FAIL  ") + what);
    if (!ok) failed++;
}
async Task<bool> Throws<TException>(Func<Task> act) where TException : Exception
{
    try { await act(); return false; } catch (TException) { return true; }
}

string work = Path.Combine(Path.GetTempPath(), "ArchiveLabs Check " + Guid.NewGuid().ToString("N").Substring(0, 8));
string src = Path.Combine(work, "proiect");
Directory.CreateDirectory(Path.Combine(src, "șțî 日本"));
File.WriteAllText(Path.Combine(src, "a.txt"), "hello");
File.WriteAllText(Path.Combine(src, "șțî 日本", "[b] c.txt"), "ăîș 日本", Encoding.UTF8);
File.WriteAllText(Path.Combine(work, "loose.txt"), string.Concat(Enumerable.Repeat("compress me ", 20000)));
string[] inputs = [src, Path.Combine(work, "loose.txt")];

try
{
    var formats = SevenZip.Formats.Select(f => f.Format).ToList();
    Check(formats.Contains(Format.SevenZip) && formats.Contains(Format.TarGz) && formats.Contains(Format.Rar) == (SevenZip.RarExe is not null),
        $"formats: {string.Join(", ", SevenZip.Formats.Select(f => f.Name))} (RAR {(SevenZip.RarExe is null ? "not offered: no WinRAR here" : "through " + SevenZip.RarExe)})");

    foreach (var (format, name, ext) in SevenZip.Formats)
    {
        string archive = Path.Combine(work, "test" + ext);
        await SevenZip.AddAsync(archive, inputs, format, 9, null, false, null);
        var l = await SevenZip.ListAsync(archive, null);
        var paths = l.Entries.Select(e => e.Path).ToList();
        Check(paths.Contains(@"proiect\șțî 日本\[b] c.txt") && paths.Contains("loose.txt") && l.Compound == format is Format.TarGz or Format.TarXz,
            $"{name}: made and listed, Unicode and [brackets] kept{(l.Compound ? ", read as the tar inside" : "")} ({l.Type}, {new FileInfo(archive).Length:N0} bytes)");

        string all = Path.Combine(work, "out-" + name);
        await SevenZip.ExtractAsync(archive, l.Compound, all, null, null, null);
        Check(File.ReadAllText(Path.Combine(all, "proiect", "șțî 日本", "[b] c.txt")) == "ăîș 日本" && new FileInfo(Path.Combine(all, "loose.txt")).Length == 240000,
            $"{name}: everything extracted, contents intact");

        string some = Path.Combine(work, "some-" + name);
        await SevenZip.ExtractAsync(archive, l.Compound, some, [@"proiect\șțî 日本"], null, null);
        Check(File.Exists(Path.Combine(some, "proiect", "șțî 日本", "[b] c.txt")) && !File.Exists(Path.Combine(some, "loose.txt")),
            $"{name}: a selected folder extracted with what is in it, nothing else");

        await SevenZip.ExtractAsync(archive, l.Compound, some, [@"proiect\șțî 日本\[b] c.txt"], null, null);
        Check(Directory.GetFiles(Path.Combine(some, "proiect", "șțî 日本")).Length == 2, $"{name}: extracting again never overwrites: the second copy gets its own name");

        if (SevenZip.Writable(l) is not null)
        {
            await SevenZip.DeleteAsync(archive, ["proiect"], null);
            var after = await SevenZip.ListAsync(archive, null);
            Check(after.Entries.Select(e => e.Path).SequenceEqual(["loose.txt"]), $"{name}: deleting a folder removes it and its contents (left: {string.Join(", ", after.Entries.Select(e => e.Path))})");
        }
    }

    foreach (var format in SevenZip.Formats.Select(f => f.Format).Where(SevenZip.HasPassword))
    {
        string ext = SevenZip.ExtensionOf(format);
        string archive = Path.Combine(work, "secret" + ext);
        // ZIP takes plain ASCII passwords only; the others any text
        string pw = format == Format.Zip ? "pa ss w0rd!" : "pa ss wörd";
        if (format == Format.Zip)
            Check(await Throws<ArchiveException>(() => SevenZip.AddAsync(archive, inputs, format, 5, "wörd", false, null)) && !File.Exists(archive), ".zip: a password with accents is refused with a clear reason, no archive left");
        await SevenZip.AddAsync(archive, inputs, format, 5, pw, encryptNames: format != Format.Zip, null);
        string raw = Encoding.GetEncoding(28591).GetString(File.ReadAllBytes(archive));
        if (format != Format.Zip)
        {
            Check(await Throws<PasswordNeededException>(() => SevenZip.ListAsync(archive, null)), $"{ext}: names encrypted: listing asks for the password");
            Check(await Throws<PasswordNeededException>(() => SevenZip.ListAsync(archive, "wrong")), $"{ext}: a wrong password is told apart");
        }
        else Check(await Throws<PasswordNeededException>(() => SevenZip.ExtractAsync(archive, false, Path.Combine(work, "nopw"), null, null, null)), $"{ext}: extracting without the password asks for it");
        Check(!raw.Contains("compress me"), $"{ext}: the contents are not readable in the file");
        string out_ = Path.Combine(work, "secret-out" + ext);
        await SevenZip.ExtractAsync(archive, false, out_, null, pw, null);
        Check(File.ReadAllText(Path.Combine(out_, "proiect", "a.txt")) == "hello", $"{ext}: opens with the right password ({pw})");
    }

    if (SevenZip.RarExe is not null)
        Check(await Throws<ArchiveException>(() => SevenZip.AddAsync(Path.Combine(work, "jp.rar"), inputs, Format.Rar, 5, "日本語", false, null)) && !SevenZip.RarCanTake("日本語") && SevenZip.RarCanTake("wörd"),
            ".rar: a password WinRAR would get mangled is refused, not silently changed");

    // detailed progress: the files of a plan come in the order 7-Zip stores (and so takes) them
    File.WriteAllText(Path.Combine(src, "B.txt"), "b");
    File.WriteAllText(Path.Combine(src, "a.zzz"), "z");
    Directory.CreateDirectory(Path.Combine(src, "Alpha"));
    File.WriteAllText(Path.Combine(src, "Alpha", "m.txt"), "m");
    File.WriteAllText(Path.Combine(src, "_x.txt"), "x");
    foreach (var format in new[] { Format.SevenZip, Format.Zip })
    {
        string ordered = Path.Combine(work, "order" + SevenZip.ExtensionOf(format));
        await SevenZip.AddAsync(ordered, inputs, format, 5, null, false, null);
        var stored = (await SevenZip.ListAsync(ordered, null)).Entries.Where(e => !e.IsFolder).Select(e => e.Path).ToList();
        var planned = SevenZip.Plan(inputs, ordered).Files.Select(f => f.Name).ToList();
        Check(stored.SequenceEqual(planned), $"progress {SevenZip.ExtensionOf(format)}: the files planned in the order 7-Zip takes them ({string.Join(", ", planned.Take(4))}…)");

        Check(await SevenZip.TestAsync(ordered, null, null) is null, $"test {SevenZip.ExtensionOf(format)}: an intact archive passes");
        var listed = await SevenZip.ListAsync(ordered, null);
        await SevenZip.RenameAsync(ordered, SevenZip.RenamePairs(listed, "proiect", "nou"), null);
        var renamed = (await SevenZip.ListAsync(ordered, null)).Entries.Select(e => e.Path).ToList();
        Check(renamed.Contains(@"nou\șțî 日本\[b] c.txt") && !renamed.Any(n => n.StartsWith("proiect", StringComparison.Ordinal)),
            $"rename {SevenZip.ExtensionOf(format)}: a folder renamed inside the archive, with everything in it");
    }
    string damaged = Path.Combine(work, "damaged.7z");
    await SevenZip.AddAsync(damaged, [Path.Combine(work, "loose.txt")], Format.SevenZip, 5, null, false, null);
    var raw7z = File.ReadAllBytes(damaged);
    raw7z[40] ^= 0xFF;
    File.WriteAllBytes(damaged, raw7z);
    Check(await Throws<ArchiveException>(() => SevenZip.TestAsync(damaged, null, null)), "test: a damaged archive is reported, not passed");

    string noise = Path.Combine(work, "noise.bin");
    File.WriteAllBytes(noise, RandomNumberGenerator(300_000));
    string parted = Path.Combine(work, "parts.7z");
    await SevenZip.AddAsync(parted, [noise], Format.SevenZip, 0, null, false, null, volumeSize: 100_000);
    var parts = SevenZip.PartsOf(parted);
    string fromParts = Path.Combine(work, "from-parts");
    await SevenZip.ExtractAsync(parts[0], false, fromParts, null, null, null);
    Check(parts.Count == 4 && parts[0].EndsWith(".7z.001", StringComparison.Ordinal) && File.ReadAllBytes(Path.Combine(fromParts, "noise.bin")).SequenceEqual(File.ReadAllBytes(noise)),
        $"volumes: made in {parts.Count} parts of 100 KB, opened again from the first one");

    string sfx = Path.Combine(work, "self.exe");
    await SevenZip.AddAsync(sfx, inputs, Format.SevenZip, 5, null, false, null, selfExtracting: true);
    var head = File.ReadAllBytes(sfx);
    Check(head[0] == 'M' && head[1] == 'Z' && (await SevenZip.ListAsync(sfx, null)).Entries.Any(e => e.Path == "loose.txt"),
        "self-extracting: a Windows program with the 7z inside it");
    Check((await SevenZip.ListAsync(Path.Combine(work, "order.7z"), null)).Props?.GetValueOrDefault("Method", "").StartsWith("LZMA2", StringComparison.Ordinal) == true,
        "info: the archive's own method is read (LZMA2…)");

    string cancelled = Path.Combine(work, "cancelled.7z");
    using (var cts = new CancellationTokenSource(TimeSpan.FromMilliseconds(150)))
    {
        File.WriteAllBytes(Path.Combine(work, "big.bin"), RandomNumberGenerator(64 << 20));
        Check(await Throws<OperationCanceledException>(() => SevenZip.AddAsync(cancelled, [Path.Combine(work, "big.bin")], Format.SevenZip, 9, null, false, null, cts.Token)) && !File.Exists(cancelled),
            "cancel: stops 7-Zip and leaves no half-made archive");
    }

    Check(await Throws<ArchiveException>(() => SevenZip.ListAsync(Path.Combine(work, "loose.txt"), null)), "a file that isn't an archive: an error, not a crash");
    Check(SevenZip.BaseName(@"C:\x\a.b.tar.gz") == "a.b" && SevenZip.BaseName(@"C:\x\a.zip") == "a", "names: the folder for \"Extract to folder\" drops .tar.gz whole");
    Check(SevenZip.DefaultArchive([@"C:\x\report.docx"], Format.Zip) == @"C:\x\report.zip" && SevenZip.DefaultArchive([@"C:\x\a.txt", @"C:\x\b"], Format.SevenZip) == @"C:\x\x.7z"
       && SevenZip.DefaultArchive([@"C:\x\folder\"], Format.TarGz) == @"C:\x\folder.tar.gz", "names: a new archive is named after the item, or after the folder for several");
    Check(Compat.Quote(@"C:\a b\") == "\"C:\\a b\\\\\"" && Compat.Quote("-mx9") == "-mx9" && Compat.Quote("") == "\"\"",
        "command line: spaces quoted, a final backslash doubled so it doesn't swallow the quote (the work folder has a space too)");
    var parsed = SevenZip.Parse("--\nPath = x.zip\nType = zip\n\n----------\nPath = Wrong password.txt\nSize = 3\nAttributes = A\n\nPath = d\nAttributes = D\n");
    Check(parsed.Type == "zip" && parsed.Entries.Count == 2 && parsed.Entries[0] is { IsFolder: false, Size: 3 } && parsed.Entries[1].IsFolder, "listing: files and folders told apart from the attributes");
}
finally { Directory.Delete(work, recursive: true); }

StringsCheck.Run(Check);

Console.WriteLine(failed == 0 ? "all checks passed" : $"{failed} check(s) FAILED");
return failed == 0 ? 0 : 1;

/// <summary>
/// An .ico per extension the app opens, drawn by ShellIcon.Archive at the sizes Explorer asks for, each a PNG inside
/// (Windows Vista and later read those). .001 is left out: a part keeps the icon of no format of its own.
/// </summary>
static void WriteIcons(string folder)
{
    Directory.CreateDirectory(folder);
    int[] sizes = [16, 20, 24, 32, 40, 48, 64, 96, 256];
    foreach (string ext in SevenZip.Extensions.Where(e => e != ".001"))
    {
        var image = ArchiveLabs.ShellIcon.Archive(ext);
        var pngs = sizes.Select(size =>
        {
            var visual = new System.Windows.Media.DrawingVisual();
            using (var dc = visual.RenderOpen()) dc.DrawImage(image, new System.Windows.Rect(0, 0, size, size));
            var bitmap = new System.Windows.Media.Imaging.RenderTargetBitmap(size, size, 96, 96, System.Windows.Media.PixelFormats.Pbgra32);
            bitmap.Render(visual);
            var png = new System.Windows.Media.Imaging.PngBitmapEncoder();
            png.Frames.Add(System.Windows.Media.Imaging.BitmapFrame.Create(bitmap));
            using var bytes = new MemoryStream();
            png.Save(bytes);
            return bytes.ToArray();
        }).ToList();
        using var ico = new BinaryWriter(File.Create(Path.Combine(folder, ext.TrimStart('.') + ".ico")));
        ico.Write((short)0); ico.Write((short)1); ico.Write((short)sizes.Length);   // reserved, type icon, count
        int offset = 6 + 16 * sizes.Length;
        for (int i = 0; i < sizes.Length; i++)
        {
            byte side = (byte)(sizes[i] >= 256 ? 0 : sizes[i]);   // 0 means 256
            ico.Write(side); ico.Write(side); ico.Write((byte)0); ico.Write((byte)0);
            ico.Write((short)1); ico.Write((short)32); ico.Write(pngs[i].Length); ico.Write(offset);
            offset += pngs[i].Length;
        }
        foreach (var png in pngs) ico.Write(png);
    }
}

static byte[] RandomNumberGenerator(int size)
{
    var bytes = new byte[size];
    using var rng = new System.Security.Cryptography.RNGCryptoServiceProvider();
    rng.GetBytes(bytes);
    return bytes;
}
