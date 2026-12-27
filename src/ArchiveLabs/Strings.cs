using System.Globalization;
using System.IO;
using System.Reflection;
using System.Runtime.Serialization.Json;
using System.Windows.Markup;

namespace ArchiveLabs;

/// <summary>
/// The interface's words in the language the user picked, the way Frostpane does it.
///
/// English is both the source text and the key: a translation is a file mapping each English string to its own,
/// shipped inside the executable as <c>Lang/&lt;code&gt;.json</c>. Anything a translation lacks stays in English, so a
/// string added to the app is never shown blank; at worst it is shown untranslated. The check program fails when a
/// language misses a string or changes its <c>{0}</c> places.
/// </summary>
public static class Strings
{
    const string Prefix = "ArchiveLabs.Lang.";
    /// <summary>The entry a translation names its own language under, as the language list shows it.</summary>
    public const string NameKey = "_language";

    static Dictionary<string, string> words = new();

    /// <summary>The setting the current words were loaded for: <c>auto</c> or a language code.</summary>
    public static string Setting { get; private set; } = "auto";
    /// <summary>The language shown: "en" when there is no translation for the one asked for.</summary>
    public static string Code { get; private set; } = "en";

    /// <summary>Every language the app can show, English first, as (code, name in that language).</summary>
    public static IReadOnlyList<(string Code, string Name)> Available { get; } = FindLanguages();

    public static void Use(string? setting)
    {
        Setting = setting is null or "" ? "auto" : setting;
        string code = Setting == "auto" ? CodeFor(CultureInfo.CurrentUICulture) : Setting;
        var read = Read(code);
        words = read ?? new();
        Code = read is null ? "en" : code;
    }

    /// <summary>
    /// The translation a Windows language takes: its two letters, except Traditional Chinese (Taiwan, Hong Kong, Macao,
    /// or any zh-Hant), which has its own, as in Frostpane.
    /// </summary>
    public static string CodeFor(CultureInfo culture)
    {
        for (var c = culture; !string.IsNullOrEmpty(c.Name); c = c.Parent)
            if (c.Name.Equals("zh-Hant", StringComparison.OrdinalIgnoreCase)) return "zh-Hant";
        return culture.TwoLetterISOLanguageName;
    }

    public static string T(string english) => words.TryGetValue(english, out string? word) ? word : english;

    /// <summary>A sentence with values in it: the translation keeps the <c>{0}</c> places of the English.</summary>
    public static string T(string english, params object?[] values) => string.Format(CultureInfo.CurrentCulture, T(english), values);

    /// <summary>
    /// A count with its noun: "1 event", "5 events". The plural English is the key; a translation gives its forms
    /// separated by | in the order its language needs: two for German, Italian, Spanish and French (one | many), three
    /// for Russian and Polish (1 | 2-4 | 5 and more), one for Japanese, Chinese and Turkish. {0} is the count.
    /// </summary>
    public static string N(long count, string one, string many)
    {
        if (!words.TryGetValue(many, out string? forms)) return string.Format(CultureInfo.CurrentCulture, count == 1 ? one : many, count);
        string[] f = forms.Split('|');
        return string.Format(CultureInfo.CurrentCulture, f[Math.Min(PluralForm(Code, count), f.Length - 1)], count);
    }

    /// <summary>Which of a language's plural forms a number takes (CLDR's rules for the languages shipped).</summary>
    public static int PluralForm(string code, long n)
    {
        n = Math.Abs(n);
        return code switch
        {
            "ja" or "zh" or "zh-Hant" or "ko" or "tr" => 0,
            "ru" or "uk" => n % 10 == 1 && n % 100 != 11 ? 0 : n % 10 is >= 2 and <= 4 && n % 100 is < 12 or > 14 ? 1 : 2,
            "pl" => n == 1 ? 0 : n % 10 is >= 2 and <= 4 && n % 100 is < 12 or > 14 ? 1 : 2,
            "fr" or "pt" => n <= 1 ? 0 : 1,
            _ => n == 1 ? 0 : 1,
        };
    }

    static IReadOnlyList<(string, string)> FindLanguages()
    {
        var found = new List<(string, string)>();
        foreach (string resource in Assembly.GetExecutingAssembly().GetManifestResourceNames())
        {
            if (!resource.StartsWith(Prefix, StringComparison.Ordinal) || !resource.EndsWith(".json", StringComparison.Ordinal)) continue;
            string code = resource.Substring(Prefix.Length, resource.Length - Prefix.Length - ".json".Length);
            if (Read(code) is { } read && read.TryGetValue(NameKey, out string? name)) found.Add((code, name));
        }
        // English first, then the rest in a fixed order rather than however the resources were packed.
        return found.OrderBy(l => l.Item1, StringComparer.Ordinal).Prepend(("en", "English")).ToList();
    }

    /// <summary>A language's words as shipped; null when there is no such translation.</summary>
    public static Dictionary<string, string>? Read(string code)
    {
        using Stream? stream = Assembly.GetExecutingAssembly().GetManifestResourceStream(Prefix + code + ".json");
        // .NET Framework's own JSON reader: a flat object of strings is all a translation is
        return stream is null ? null : (Dictionary<string, string>)new DataContractJsonSerializer(typeof(Dictionary<string, string>),
            new DataContractJsonSerializerSettings { UseSimpleDictionaryFormat = true }).ReadObject(stream);
    }
}

/// <summary>
/// <c>{l:T 'English text'}</c> in XAML: the text in the current language, read when the element is built.
/// Changing the language restarts the window.
/// </summary>
[MarkupExtensionReturnType(typeof(string))]
public sealed class TExtension(string text) : MarkupExtension
{
    public string Text { get; set; } = text;

    public override object ProvideValue(IServiceProvider services) => Strings.T(Text);
}

/// <summary>For values that are English keys when they are the app's own words and data otherwise (a group's name, "Level" vs "IpAddress").</summary>
public sealed class TConverter : System.Windows.Data.IValueConverter
{
    public object? Convert(object? value, Type t, object? p, CultureInfo c) => value is string s ? Strings.T(s) : value;
    public object? ConvertBack(object? value, Type t, object? p, CultureInfo c) => value;
}
