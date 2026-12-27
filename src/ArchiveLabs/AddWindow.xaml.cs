using System.IO;
using System.Windows;
using static ArchiveLabs.Strings;

namespace ArchiveLabs;

public sealed record AddChoice(string Archive, Format Format, int Level, string? Password, bool EncryptNames, long VolumeSize, bool SelfExtracting);

/// <summary>"Add to archive": where, which format, how hard to compress, in parts or as an .exe, and an optional password.</summary>
public partial class AddWindow : Window
{
    sealed record Option<TValue>(string Name, TValue Value);

    readonly IReadOnlyList<string> paths;
    AddChoice? choice;

    AddWindow(IReadOnlyList<string> paths, Format? start, string? name)
    {
        InitializeComponent();
        this.paths = paths;
        ItemsText.Text = paths.Count == 1 ? Path.GetFileName(Compat.TrimEnd(paths[0])) : N(paths.Count, "{0:N0} item", "{0:N0} items");
        ItemsIcon.Source = ShellIcon.For(paths[0], paths.Count > 1 || Directory.Exists(paths[0]));
        const long MB = 1024 * 1024;
        SplitBox.ItemsSource = new List<Option<long>>
        {
            new(T("Don't split"), 0), new(T("{0:N0} MB", 10), 10 * MB), new(T("{0:N0} MB", 100), 100 * MB),
            new(T("{0:N0} MB (CD)", 700), 700 * MB), new(T("{0:N0} MB (FAT32)", 4095), 4095 * MB),
        };
        SplitBox.SelectedIndex = 0;
        FormatBox.ItemsSource = SevenZip.Formats.Select(f => new Option<Format>(f.Name, f.Format)).ToList();
        LevelBox.ItemsSource = new List<Option<int>>
        {
            new(T("Store (no compression)"), 0), new(T("Fastest"), 1), new(T("Fast"), 3),
            new(T("Normal"), 5), new(T("Maximum"), 7), new(T("Ultra"), 9),
        };
        LevelBox.SelectedItem = ((List<Option<int>>)LevelBox.ItemsSource).FirstOrDefault(l => l.Value == App.Settings.Level) ?? LevelBox.Items[4];
        var format = start ?? (SevenZip.Formats.Any(f => f.Format == App.Settings.Format) ? App.Settings.Format : Format.SevenZip);
        PathBox.Text = name is null ? SevenZip.DefaultArchive(paths, format) : name + SevenZip.ExtensionOf(format);
        FormatBox.SelectedItem = FormatBox.Items.Cast<Option<Format>>().First(f => f.Value == format);
        Loaded += (_, _) => { PathBox.Focus(); PathBox.Select(0, PathBox.Text.Length - Extension.Length); };
    }

    Format Selected => ((Option<Format>)FormatBox.SelectedItem).Value;
    bool SelfExtracting => SfxBox.IsChecked == true && SfxPanel.Visibility == Visibility.Visible;
    string Extension => SelfExtracting ? ".exe" : SevenZip.ExtensionOf(Selected);

    /// <summary>
    /// The user's choice, or null when they cancelled. start: the format to begin on, else the last one used.
    /// name: the archive to suggest, without its extension (else one named after the items, beside them).
    /// </summary>
    public static AddChoice? Ask(Window? owner, IReadOnlyList<string> paths, Format? start = null, string? name = null)
    {
        var w = new AddWindow(paths, start, name);
        if (owner is { IsVisible: true }) w.Owner = owner;
        else w.WindowStartupLocation = WindowStartupLocation.CenterScreen;
        return w.ShowDialog() == true ? w.choice : null;
    }

    /// <summary>Makes the archive under a progress window; true when it was written.</summary>
    public static async Task<bool> Compress(Window? owner, IReadOnlyList<string> paths, AddChoice c)
    {
        var (done, _) = await ProgressWindow.Run(owner, T("Compressing to {0}", Path.GetFileName(c.Archive)), c.Archive, c.Password,
            (password, progress, ct) => SevenZip.AddAsync(c.Archive, paths, c.Format, c.Level, password, c.EncryptNames, progress, ct, c.VolumeSize, c.SelfExtracting),
            () => SevenZip.Plan(paths, c.Archive));
        return done;
    }

    void FormatBox_SelectionChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e)
    {
        if (FormatBox.SelectedItem is null) return;
        var format = Selected;
        LevelBox.IsEnabled = SevenZip.HasLevels(format);
        PasswordPanel.Visibility = SevenZip.HasPassword(format) ? Visibility.Visible : Visibility.Collapsed;
        EncryptNamesBox.Visibility = format is Format.SevenZip or Format.Rar ? Visibility.Visible : Visibility.Collapsed;
        SfxPanel.Visibility = format == Format.SevenZip ? Visibility.Visible : Visibility.Collapsed;   // 7-Zip's .exe holds a 7z
        SfxBox_Changed(sender, e);
    }

    /// <summary>An .exe is one file: no parts. The name follows: report.7z becomes report.zip, or report.exe.</summary>
    void SfxBox_Changed(object sender, RoutedEventArgs e)
    {
        if (FormatBox.SelectedItem is null) return;
        SplitBox.IsEnabled = !SelfExtracting;
        if (SelfExtracting) SplitBox.SelectedIndex = 0;
        string text = PathBox.Text.Trim();
        var old = SevenZip.Formats.Select(f => f.Extension).Append(".exe").OrderByDescending(x => x.Length).FirstOrDefault(x => text.EndsWith(x, StringComparison.OrdinalIgnoreCase));
        if (old is not null) PathBox.Text = text.Substring(0, text.Length - old.Length) + Extension;
    }

    void Browse_Click(object sender, RoutedEventArgs e)
    {
        var format = Selected;
        var dialog = new Microsoft.Win32.SaveFileDialog
        {
            FileName = Path.GetFileName(PathBox.Text),
            InitialDirectory = Path.GetDirectoryName(PathBox.Text),
            Filter = $"{(SelfExtracting ? T("Self-extracting archive") : SevenZip.Formats.First(f => f.Format == format).Name)}|*{Extension}",
            OverwritePrompt = false,   // adding to an archive that exists is what this is for; Create asks when it would replace
        };
        if (dialog.ShowDialog(this) == true) PathBox.Text = dialog.FileName;
    }

    void Ok_Click(object sender, RoutedEventArgs e)
    {
        var format = Selected;
        string archive;
        try { archive = Path.GetFullPath(PathBox.Text.Trim()); }
        catch (Exception ex) when (ex is ArgumentException or NotSupportedException or PathTooLongException) { Fail(T("That is not a valid file name.")); return; }
        if (!archive.EndsWith(Extension, StringComparison.OrdinalIgnoreCase)) archive += Extension;
        if (!Directory.Exists(Path.GetDirectoryName(archive))) { Fail(T("That folder doesn't exist.")); return; }
        if (paths.Any(p => string.Equals(Compat.TrimEnd(p), archive, StringComparison.OrdinalIgnoreCase)))
        { Fail(T("An archive can't be added to itself.")); return; }

        string? password = null;
        if (SevenZip.HasPassword(format) && PasswordBox1.Password.Length > 0)
        {
            if (PasswordBox1.Password != PasswordBox2.Password) { Fail(T("The two passwords are not the same.")); return; }
            if (format == Format.Zip && !SevenZip.Ascii(PasswordBox1.Password)) { Fail(T(SevenZip.ZipPasswordRule)); return; }
            if (format == Format.Rar && !SevenZip.RarCanTake(PasswordBox1.Password)) { Fail(T(SevenZip.RarPasswordRule)); return; }
            password = PasswordBox1.Password;
        }
        long volume = ((Option<long>)SplitBox.SelectedItem).Value;
        if (volume > 0 && SevenZip.PartsOf(archive).Count > 0) { Fail(T("Parts can only be made for a new archive: choose another name.")); return; }
        if (File.Exists(archive))
        {
            if (!SevenZip.CanUpdate(format) || SelfExtracting)
            {
                if (!App.Confirm(this, T("{0} already exists. Replace it?", Path.GetFileName(archive)))) return;
                File.Delete(archive);
            }
            else if (password is not null && !App.Confirm(this, T("{0} already exists: the items are added to it. Its other files keep the password they have. Continue?", Path.GetFileName(archive)))) return;
        }

        int level = ((Option<int>)LevelBox.SelectedItem).Value;
        App.Settings.Format = format;
        App.Settings.Level = level;
        App.Settings.Save();
        choice = new AddChoice(archive, format, level, password, EncryptNamesBox.IsChecked == true, volume, SelfExtracting);
        DialogResult = true;
    }

    void Fail(string text)
    {
        ErrorText.Text = text;
        ErrorText.Visibility = Visibility.Visible;
    }
}
