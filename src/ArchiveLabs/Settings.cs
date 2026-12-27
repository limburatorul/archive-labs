using System.IO;
using System.Runtime.Serialization;
using System.Runtime.Serialization.Json;
using System.Xml;

namespace ArchiveLabs;

/// <summary>What Archive Labs remembers between runs, next to the other Protagonist Labs apps.</summary>
public sealed class Settings
{
    /// <summary>"auto" follows Windows; otherwise a language code Strings has a translation for.</summary>
    public string Language { get; set; } = "auto";
    /// <summary>The last format and level chosen in "Add to archive", offered again next time.</summary>
    public Format Format { get; set; } = Format.SevenZip;
    public int Level { get; set; } = 7;
    // The reader builds this class without running its initialisers: what an older settings file lacks is null.
    string? theme;
    List<string>? recent;
    /// <summary>"auto" follows Windows' app mode; or "light", "dark".</summary>
    public string Theme { get => theme ?? "auto"; set => theme = value; }
    /// <summary>The archives opened last, newest first.</summary>
    public List<string> Recent { get => recent ??= []; set => recent = value; }

    static readonly string Folder = Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "ProtagonistLabs", "Archive Labs");
    static readonly string File_ = Path.Combine(Folder, "settings.json");

    public static Settings Load()
    {
        try
        {
            using var stream = File.OpenRead(File_);
            return (Settings?)Json.ReadObject(stream) ?? new();
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or SerializationException) { return new(); }   // first run, or a damaged file: start clean
    }

    public void Save()
    {
        Directory.CreateDirectory(Folder);
        using var stream = File.Create(File_);
        using var writer = JsonReaderWriterFactory.CreateJsonWriter(stream, System.Text.Encoding.UTF8, ownsStream: false, indent: true);
        Json.WriteObject(writer, this);
    }

    static readonly DataContractJsonSerializer Json = new(typeof(Settings));

    /// <summary>
    /// The Protagonist Labs card (ecosystem contract v1): %APPDATA%\ProtagonistLabs\apps\archivelabs.json says where the
    /// app is and which commands it takes, so File Labs and the other sisters find it. Only the installed copy writes it:
    /// a build run from elsewhere would point the sisters at itself. Through a .tmp, so a reader never sees half a file.
    /// </summary>
    public static void WriteCard()
    {
        string exe = System.Reflection.Assembly.GetEntryAssembly()!.Location;
        if (!exe.StartsWith(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles) + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase)) return;
        static string Q(string s) => "\"" + s.Replace("\\", "\\\\").Replace("\"", "\\\"") + "\"";
        string card = "{\n" +
            "  \"schema\": 1,\n" +
            $"  \"updated\": {Q(DateTime.UtcNow.ToString("yyyy-MM-ddTHH:mm:ssZ"))},\n" +
            "  \"id\": \"archivelabs\",\n" +
            "  \"name\": \"Archive Labs\",\n" +
            $"  \"version\": {Q(typeof(Settings).Assembly.GetName().Version!.ToString(3))},\n" +
            $"  \"exe\": {Q(exe)},\n" +
            $"  \"data\": {Q(Folder)},\n" +
            "  \"edition\": \"free\",\n" +
            "  \"paid\": false,\n" +
            "  \"commands\": {\n" +
            "    \"open\": [\"{path}\"],\n" +
            "    \"extract-here\": [\"--extract-here\", \"{path}\"],\n" +
            "    \"extract-folder\": [\"--extract-folder\", \"{path}\"],\n" +
            "    \"add\": [\"--add\", \"{path}\"],\n" +
            "    \"add-7z\": [\"--add-7z\", \"{path}\"],\n" +
            "    \"add-zip\": [\"--add-zip\", \"{path}\"]\n" +
            "  }\n}\n";
        string file = Path.Combine(Path.GetDirectoryName(Folder)!, "apps", "archivelabs.json");
        try
        {
            Directory.CreateDirectory(Path.GetDirectoryName(file)!);
            File.WriteAllText(file + ".tmp", card, new System.Text.UTF8Encoding(false));
            if (File.Exists(file)) File.Replace(file + ".tmp", file, null);
            else File.Move(file + ".tmp", file);
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }   // a locked or full disk: the old card stays
    }
}
