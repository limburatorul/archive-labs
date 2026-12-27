using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Windows;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Threading;
using static ArchiveLabs.Strings;

namespace ArchiveLabs;

/// <summary>A row of the list: a file, or a folder with the sizes of everything in it.</summary>
public sealed record Row(string Name, string Path, bool IsFolder, long Size, long Packed, DateTime? Modified)
{
    public string SortName => (IsFolder ? "0" : "1") + Name;
    public string SizeText => MainWindow.Bytes(Size);
    public string PackedText => Packed > 0 ? MainWindow.Bytes(Packed) : "";   // a solid 7z packs files together: only the first has a size
    /// <summary>The folder it is in, shown beside the name in search results.</summary>
    public string Location { get; init; } = "";
    public ImageSource? Icon => ShellIcon.For(Name, IsFolder);
}

/// <summary>A line of the inspector.</summary>
public sealed record Fact(string Name, string Value);

public sealed record RecentItem(string Path)
{
    public string Name => System.IO.Path.GetFileName(Path);
    public string Folder => System.IO.Path.GetDirectoryName(Path) ?? "";
    public ImageSource? Icon => ShellIcon.For(Name, false);
}

public partial class MainWindow : Window
{
    sealed record Option(string Code, string Name);

    string? archive, password;
    Listing? listing;
    string folder = "";
    readonly Stack<string> back = new(), forward = new();   // the folders visited, as a browser's history
    Point? pressedAt;      // where the left button went down on a selected row: a drag may start
    Row? clickedRow;       // that row, to select alone if it turns out to be a click
    bool draggingOut;      // our own drag: not a drop of files into the archive
    Dictionary<string, List<Row>> children = new(StringComparer.OrdinalIgnoreCase);
    Dictionary<string, Entry> entries = new(StringComparer.OrdinalIgnoreCase);
    static readonly string Temps = Path.Combine(Path.GetTempPath(), "Archive Labs");
    // short: programs that can't take paths over 260 letters get the files dragged out from here
    readonly string temp = Path.Combine(Temps, Guid.NewGuid().ToString("N").Substring(0, 8));
    bool ready;

    public MainWindow(string? open)
    {
        InitializeComponent();
        var languages = Available.Select(l => new Option(l.Code, l.Name)).Prepend(new Option("auto", T("Windows language"))).ToList();
        LanguageBox.ItemsSource = languages;
        LanguageBox.SelectedItem = languages.FirstOrDefault(l => l.Code == App.Settings.Language) ?? languages[0];
        var themes = new List<Option> { new("auto", T("Automatic")), new("light", T("Light")), new("dark", T("Dark")) };
        ThemeBox.ItemsSource = themes;
        ThemeBox.SelectedItem = themes.FirstOrDefault(t => t.Code == App.Settings.Theme) ?? themes[0];
        RarHint.Visibility = SevenZip.RarExe is null ? Visibility.Collapsed : Visibility.Visible;
        InfoButton.IsChecked = true;   // the inspector shows once an archive is open
        ShowRecent();
        ready = true;
        _ = Task.Run(RemoveOldDrags);
        if (open is not null) Loaded += async (_, _) => await Open(open, null);
    }

    public static string Bytes(long n) => n switch
    {
        < 1024 => N(n, "{0:N0} byte", "{0:N0} bytes"),
        < 1024 * 1024 => T("{0:N1} KB", n / 1024.0),
        < 1024L * 1024 * 1024 => T("{0:N1} MB", n / 1024.0 / 1024),
        _ => T("{0:N1} GB", n / 1024.0 / 1024 / 1024),
    };

    static string ParentOf(string path) => path.LastIndexOf('\\') is var i and >= 0 ? path.Substring(0, i) : "";
    static string NameOf(string path) => path.Substring(path.LastIndexOf('\\') + 1);

    async Task Open(string path, string? pw)
    {
        string name = Path.GetFileName(path);
        StatusText.Text = T("Opening {0}…", name);
        Listing l;
        while (true)
        {
            try
            {
                l = await SevenZip.ListAsync(path, pw);
                break;
            }
            catch (PasswordNeededException e)
            {
                pw = PasswordWindow.Ask(this, name, e.Wrong);
                if (pw is null) { StatusText.Text = ""; return; }
            }
            catch (Exception e) when (e is ArchiveException or IOException or UnauthorizedAccessException)
            {
                StatusText.Text = "";
                App.Say(this, T("{0} can't be opened as an archive.", name) + "\n\n" + e.Message, MessageBoxImage.Error);
                return;
            }
        }
        bool same = string.Equals(path, archive, StringComparison.OrdinalIgnoreCase);
        if (!same) { back.Clear(); forward.Clear(); }
        archive = path;
        password = pw;
        listing = l;
        Build(l.Entries);
        Title = name + " - Archive Labs";
        EmptyState.Visibility = Visibility.Collapsed;
        ItemsGrid.Visibility = SearchBox.Visibility = InfoButton.Visibility = ArchiveActions.Visibility = Visibility.Visible;
        LockIcon.Visibility = l.Entries.Any(x => x.Encrypted) || pw is not null ? Visibility.Visible : Visibility.Collapsed;
        if (!same) SearchBox.Text = "";
        Remember(path);
        Show(same && children.ContainsKey(folder) ? folder : "");
        ShowArchive();
        ItemsGrid.Focus();
    }

    /// <summary>The folders of the archive with what each holds, including folders that only appear in paths.</summary>
    void Build(IReadOnlyList<Entry> list)
    {
        var folders = new Dictionary<string, (long Size, long Packed, DateTime? Modified)>(StringComparer.OrdinalIgnoreCase);
        var files = new List<Row>();
        entries = new(StringComparer.OrdinalIgnoreCase);
        void AddFolder(string p)
        {
            for (; p.Length > 0 && !folders.ContainsKey(p); p = ParentOf(p)) folders[p] = (0, 0, null);
        }
        foreach (var e in list)
        {
            string p = e.Path.Replace('/', '\\').Trim('\\');
            if (p.Length == 0) continue;
            entries[p] = e;
            if (e.IsFolder)
            {
                AddFolder(p);
                folders[p] = folders[p] with { Modified = e.Modified };
                continue;
            }
            files.Add(new Row(NameOf(p), p, false, e.Size, e.Packed, e.Modified));
            AddFolder(ParentOf(p));
            for (string q = ParentOf(p); q.Length > 0; q = ParentOf(q))
                folders[q] = (folders[q].Size + e.Size, folders[q].Packed + e.Packed, folders[q].Modified);
        }
        children = files.Concat(folders.Select(f => new Row(NameOf(f.Key), f.Key, true, f.Value.Size, f.Value.Packed, f.Value.Modified)))
            .GroupBy(r => ParentOf(r.Path), StringComparer.OrdinalIgnoreCase)
            .ToDictionary(g => g.Key, g => g.OrderBy(r => r.SortName, StringComparer.CurrentCultureIgnoreCase).ToList(), StringComparer.OrdinalIgnoreCase);
    }

    string Query => SearchBox.Text.Trim();

    /// <summary>A folder of the archive; while searching, what matches in every folder.</summary>
    void Show(string inFolder)
    {
        folder = inFolder;
        string q = Query;
        var rows = q.Length == 0 ? children.GetValueOrDefault(folder) ?? []
            : children.Values.SelectMany(r => r).Where(r => r.Name.IndexOf(q, StringComparison.CurrentCultureIgnoreCase) >= 0)
                .Select(r => r with { Location = ParentOf(r.Path) }).OrderBy(r => r.SortName, StringComparer.CurrentCultureIgnoreCase).ToList();
        ItemsGrid.ItemsSource = rows;
        string file = Path.GetFileName(archive)!;
        TitleText.Text = q.Length > 0 ? T("Results for “{0}”", q) : folder.Length > 0 ? NameOf(folder) : file;
        SubtitleText.Text = q.Length > 0 || folder.Length == 0 ? file : file + "  ›  " + folder.Replace("\\", "  ›  ");
        BackButton.IsEnabled = back.Count > 0 || q.Length > 0;
        ForwardButton.IsEnabled = forward.Count > 0 && q.Length == 0;
        StatusText.Text = N(rows.Count, "{0:N0} item", "{0:N0} items") + "  ·  " + Bytes(rows.Sum(r => r.Size));
        UpdateButtons();
    }

    List<Row> Selected => ItemsGrid.SelectedItems.Cast<Row>().ToList();
    bool Writable => listing is not null && SevenZip.Writable(listing) is not null;

    void UpdateButtons()
    {
        int count = ItemsGrid.SelectedItems.Count;
        ExtractText.Text = count > 0 ? T("Extract selected") : T("Extract all");
        AddFilesButton.IsEnabled = Writable;
        RenameItem.IsEnabled = RowRenameItem.IsEnabled = Writable && count == 1;
        DeleteItem.IsEnabled = RowDeleteItem.IsEnabled = Writable && count > 0;
        ShowSelection();
    }

    void Grid_SelectionChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e) => UpdateButtons();

    // ---- inspector

    void InfoButton_Changed(object sender, RoutedEventArgs e) => Inspector.Visibility = listing is not null && InfoButton.IsChecked == true ? Visibility.Visible : Visibility.Collapsed;

    static string Percent(long part, long whole) => whole > 0 ? $"{part * 100.0 / whole:N0}%" : "";

    void ShowArchive()
    {
        InfoButton_Changed(this, new RoutedEventArgs());
        var l = listing!;
        string Prop(string key) => l.Props?.GetValueOrDefault(key, "") ?? "";
        var files = l.Entries.Where(e => !e.IsFolder).ToList();
        long size = files.Sum(e => e.Size);
        long onDisk = SevenZip.PartsOf(archive!).Sum(p => new FileInfo(p).Length);
        var facts = new List<Fact> { new(T("Type"), l.Compound ? "TAR · " + l.Type : l.Type) };
        if (Prop("Method") is { Length: > 0 } method) facts.Add(new(T("Method"), method));
        if (Prop("Solid") is { Length: > 0 } solid) facts.Add(new(T("Solid"), solid == "+" ? T("Yes") : T("No")));
        facts.Add(new(T("Encrypted"), LockIcon.Visibility == Visibility.Visible ? T("Yes") : T("No")));
        if (Prop("Volumes") is { Length: > 0 } volumes && volumes != "1") facts.Add(new(T("Parts"), volumes));
        facts.Add(new(T("Files"), files.Count.ToString("N0")));
        facts.Add(new(T("Folders"), (children.Values.Sum(r => r.Count(x => x.IsFolder))).ToString("N0")));
        facts.Add(new(T("Size"), Bytes(size)));
        facts.Add(new(T("Archive size"), Bytes(onDisk)));
        if (size > 0) facts.Add(new(T("Ratio"), Percent(onDisk, size)));
        facts.Add(new(T("Modified"), File.GetLastWriteTime(archive!).ToString("g")));
        facts.Add(new(T("Location"), Path.GetDirectoryName(archive)!));
        ArchiveIcon.Source = ShellIcon.For(archive!, false);
        ArchiveName.Text = Path.GetFileName(archive);
        ArchiveFacts.ItemsSource = facts;
    }

    void ShowSelection()
    {
        var rows = Selected;
        SelectionPanel.Visibility = rows.Count > 0 ? Visibility.Visible : Visibility.Collapsed;
        if (rows.Count == 0) return;
        var facts = new List<Fact>();
        if (rows.Count == 1)
        {
            var r = rows[0];
            facts.Add(new(T("Name"), r.Name));
            facts.Add(new(T("Kind"), r.IsFolder ? T("Folder") : Path.GetExtension(r.Name) is { Length: > 1 } x ? T("{0} file", x.Substring(1).ToUpperInvariant()) : T("File")));
            facts.Add(new(T("Size"), Bytes(r.Size)));
            if (r.Packed > 0) facts.Add(new(T("Packed"), Bytes(r.Packed) + "  (" + Percent(r.Packed, r.Size) + ")"));
            if (r.IsFolder) facts.Add(new(T("Files"), children.Values.SelectMany(x => x).Count(x => !x.IsFolder && x.Path.StartsWith(r.Path + "\\", StringComparison.OrdinalIgnoreCase)).ToString("N0")));
            if (r.Modified is { } m) facts.Add(new(T("Modified"), m.ToString("g")));
            if (entries.GetValueOrDefault(r.Path) is { } e)
            {
                if (e.Method.Length > 0) facts.Add(new(T("Method"), e.Method));
                if (e.Crc.Length > 0) facts.Add(new("CRC", e.Crc));
                if (e.Encrypted) facts.Add(new(T("Encrypted"), T("Yes")));
            }
            facts.Add(new(T("Path"), r.Path));
        }
        else
        {
            facts.Add(new(T("Items"), rows.Count.ToString("N0")));
            facts.Add(new(T("Size"), Bytes(rows.Sum(r => r.Size))));
        }
        SelectionFacts.ItemsSource = facts;
    }

    // ---- recent archives

    void Remember(string path)
    {
        var recent = App.Settings.Recent;
        recent.RemoveAll(p => string.Equals(p, path, StringComparison.OrdinalIgnoreCase));
        recent.Insert(0, path);
        if (recent.Count > 12) recent.RemoveRange(12, recent.Count - 12);
        App.Settings.Save();
        ShowRecent();
    }

    void ShowRecent()
    {
        var items = App.Settings.Recent.Where(File.Exists).Select(p => new RecentItem(p)).ToList();
        ready = false;   // selecting the open one isn't opening it again
        RecentList.ItemsSource = items;
        RecentList.SelectedItem = items.FirstOrDefault(i => string.Equals(i.Path, archive, StringComparison.OrdinalIgnoreCase));
        ready = true;
        Sidebar.Visibility = items.Count > 0 ? Visibility.Visible : Visibility.Collapsed;
    }

    async void RecentList_SelectionChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e)
    {
        if (ready && RecentList.SelectedItem is RecentItem item && !string.Equals(item.Path, archive, StringComparison.OrdinalIgnoreCase))
            await Open(item.Path, null);
    }

    // ---- what can be done

    async Task Extract(IReadOnlyList<string>? items)
    {
        if (FolderPicker.Pick(this, T("Extract to"), Path.GetDirectoryName(archive)) is not { } destination) return;
        var (done, pw) = await ProgressWindow.Run(this, T("Extracting {0}", Path.GetFileName(archive)!), archive!, password,
            (p, progress, ct) => SevenZip.ExtractAsync(archive!, listing!.Compound, destination, items, p, progress, ct),
            () => SevenZip.Plan(listing!, items, archive!));
        if (!done) return;
        password = pw;
        StatusText.Text = T("Extracted to {0}", destination);
    }

    async void Extract_Click(object sender, RoutedEventArgs e)
    {
        if (listing is null) return;
        await Extract(Selected is { Count: > 0 } rows ? rows.Select(r => r.Path).ToList() : null);
    }

    async void Delete_Click(object sender, RoutedEventArgs e) => await Delete();

    async Task Delete()
    {
        var rows = Selected;
        if (rows.Count == 0 || !Writable) return;
        if (!App.Confirm(this, T("Delete {0} from the archive? This can't be undone.", rows.Count == 1 ? rows[0].Name : N(rows.Count, "{0:N0} item", "{0:N0} items")))) return;
        var (done, pw) = await ProgressWindow.Run(this, T("Deleting from {0}", Path.GetFileName(archive)!), archive!, password, async (p, _, ct) =>
        {
            await SevenZip.DeleteAsync(archive!, rows.Select(r => r.Path).ToList(), p, ct);
            return null;
        });
        if (done) await Open(archive!, pw);
    }

    async void Rename_Click(object sender, RoutedEventArgs e) => await Rename();

    async Task Rename()
    {
        if (Selected is not { Count: 1 } rows || !Writable) return;
        var row = rows[0];
        string? name = PasswordWindow.AskText(this, T("Rename {0}", row.Name), T("New name"), row.Name);
        if (name is null || name == row.Name) return;
        if (name.IndexOfAny(['\\', '/', ':', '*', '?', '"', '<', '>', '|']) >= 0 || name.Trim('.', ' ').Length == 0)
        { App.Say(this, T("That is not a valid file name."), MessageBoxImage.Warning); return; }
        if (children.GetValueOrDefault(ParentOf(row.Path))?.Any(r => r != row && string.Equals(r.Name, name, StringComparison.OrdinalIgnoreCase)) == true)
        { App.Say(this, T("There is already an item named {0} here.", name), MessageBoxImage.Warning); return; }
        var pairs = SevenZip.RenamePairs(listing!, row.Path, name);
        var (done, pw) = await ProgressWindow.Run(this, T("Renaming {0}", row.Name), archive!, password, async (p, _, ct) =>
        {
            await SevenZip.RenameAsync(archive!, pairs, p, ct);
            return null;
        });
        if (done) await Open(archive!, pw);
    }

    async void Test_Click(object sender, RoutedEventArgs e)
    {
        if (listing is null) return;
        bool warned = false;
        var (done, pw) = await ProgressWindow.Run(this, T("Testing {0}", Path.GetFileName(archive)!), archive!, password, async (p, progress, ct) =>
        {
            string? warnings = await SevenZip.TestAsync(archive!, p, progress, ct);
            warned = warnings is not null;
            return warnings;
        }, () => SevenZip.Plan(listing!, null, archive!));
        if (!done) return;
        password = pw;
        if (!warned) App.Say(this, T("{0} is intact: every file matches its checksum.", Path.GetFileName(archive)!));
    }

    /// <summary>Unpacks the archive to a temporary folder and makes a new one from it, in the format chosen.</summary>
    async void Convert_Click(object sender, RoutedEventArgs e)
    {
        if (listing is null) return;
        string unpacked = Path.Combine(temp, "convert-" + Guid.NewGuid().ToString("N").Substring(0, 8));
        try
        {
            var (done, pw) = await ProgressWindow.Run(this, T("Extracting {0}", Path.GetFileName(archive)!), archive!, password,
                (p, progress, ct) => SevenZip.ExtractAsync(archive!, listing.Compound, unpacked, null, p, progress, ct),
                () => SevenZip.Plan(listing, null, archive!));
            if (!done) return;
            password = pw;
            var items = Directory.GetFileSystemEntries(unpacked);
            if (items.Length == 0) return;
            var choice = AddWindow.Ask(this, items, null, Path.Combine(Path.GetDirectoryName(archive)!, SevenZip.BaseName(archive!)));
            if (choice is null) return;
            if (string.Equals(choice.Archive, archive, StringComparison.OrdinalIgnoreCase))
            { App.Say(this, T("That is the archive being converted: choose another name."), MessageBoxImage.Warning); return; }
            if (await AddWindow.Compress(this, items, choice) && SevenZip.PartsOf(choice.Archive).FirstOrDefault() is { } made) await Open(made, choice.Password);
        }
        finally
        {
            Remove(unpacked);   // or else Window_Closed tries again
        }
    }

    async void AddFiles_Click(object sender, RoutedEventArgs e)
    {
        var dialog = new Microsoft.Win32.OpenFileDialog { Multiselect = true, Title = T("Choose the files to put in the archive") };
        if (dialog.ShowDialog(this) == true) await AddInto(dialog.FileNames);
    }

    /// <summary>Puts files in the archive open, at its top, with its password (and names hidden when its names are).</summary>
    async Task AddInto(IReadOnlyList<string> paths)
    {
        if (SevenZip.Writable(listing!) is not { } format) return;
        bool namesHidden = false;
        if (password is not null)
            try { await SevenZip.ListAsync(archive!, null); }
            catch (PasswordNeededException) { namesHidden = true; }
        var (done, pw) = await ProgressWindow.Run(this, T("Adding to {0}", Path.GetFileName(archive)!), archive!, password,
            (p, progress, ct) => SevenZip.AddAsync(archive!, paths, format, App.Settings.Level, p, namesHidden, progress, ct),
            () => SevenZip.Plan(paths, archive!));
        if (done) await Open(archive!, pw);
    }

    async Task OpenRow(Row row)
    {
        if (row.IsFolder) { Go(row.Path); return; }
        // a file is opened from a copy in a temporary folder, deleted when the window closes
        string destination = Path.Combine(temp, Guid.NewGuid().ToString("N").Substring(0, 8));
        var (done, pw) = await ProgressWindow.Run(this, T("Opening {0}…", row.Name), archive!, password,
            (p, progress, ct) => SevenZip.ExtractAsync(archive!, listing!.Compound, destination, [row.Path], p, progress, ct));
        if (!done) return;
        password = pw;
        try { Process.Start(new ProcessStartInfo(Path.Combine(destination, row.Path)) { UseShellExecute = true }); }
        catch (System.ComponentModel.Win32Exception ex) { App.Say(this, ex.Message, MessageBoxImage.Error); }   // no app for this kind of file
    }

    async void OpenSelected_Click(object sender, RoutedEventArgs e)
    {
        if (ItemsGrid.SelectedItem is Row row) await OpenRow(row);
    }

    async void Grid_MouseDoubleClick(object sender, MouseButtonEventArgs e)
    {
        if ((e.OriginalSource as FrameworkElement)?.DataContext is Row row) await OpenRow(row);
    }

    async void Grid_PreviewKeyDown(object sender, KeyEventArgs e)
    {
        switch (e.Key)
        {
            case Key.Enter when ItemsGrid.SelectedItem is Row row: e.Handled = true; await OpenRow(row); break;
            case Key.Back: e.Handled = true; Up(); break;
            case Key.Delete: e.Handled = true; await Delete(); break;
            case Key.F2: e.Handled = true; await Rename(); break;
        }
    }

    /// <summary>Every main action has its key, shown in its tooltip or menu.</summary>
    void Window_PreviewKeyDown(object sender, KeyEventArgs e)
    {
        if (e.Key == Key.Escape && SearchBox.IsKeyboardFocusWithin) { SearchBox.Text = ""; ItemsGrid.Focus(); e.Handled = true; return; }
        if (Keyboard.Modifiers == ModifierKeys.Alt && listing is not null && e.SystemKey is Key.Left or Key.Right or Key.Up)
        {
            if (e.SystemKey == Key.Left) GoBack(); else if (e.SystemKey == Key.Right) GoForward(); else Up();
            e.Handled = true;
            return;
        }
        if (Keyboard.Modifiers != ModifierKeys.Control) return;
        switch (e.Key)
        {
            case Key.O: Open_Click(this, e); break;
            case Key.N: New_Click(this, e); break;
            case Key.F when listing is not null: SearchBox.Focus(); SearchBox.SelectAll(); break;
            case Key.E when listing is not null: Extract_Click(this, e); break;
            case Key.T when listing is not null: Test_Click(this, e); break;
            case Key.I when listing is not null: InfoButton.IsChecked = InfoButton.IsChecked != true; break;
            default: return;
        }
        e.Handled = true;
    }

    void SearchBox_TextChanged(object sender, System.Windows.Controls.TextChangedEventArgs e)
    {
        if (listing is not null) Show(folder);
    }

    // ---- going between folders: Back and Forward (toolbar, Alt+Left/Right, the mouse's side buttons), Up (Backspace, Alt+Up)

    /// <summary>To another folder, leaving the search; the one left goes in the history.</summary>
    void Go(string to)
    {
        if (to == folder && Query.Length == 0) return;
        back.Push(folder);
        forward.Clear();
        folder = to;
        SearchBox.Text = "";   // shows the folder, through TextChanged, when there was a search
        Show(to);
    }

    void Up()
    {
        if (Query.Length > 0) SearchBox.Text = "";
        else if (folder.Length > 0) Go(ParentOf(folder));
    }

    /// <summary>Out of a search first; then to the folder before. Folders that went away (a delete) are skipped.</summary>
    void GoBack()
    {
        if (Query.Length > 0) { SearchBox.Text = ""; return; }
        while (back.Count > 0)
        {
            string to = back.Pop();
            if (to.Length > 0 && !children.ContainsKey(to)) continue;
            forward.Push(folder);
            Show(to);
            return;
        }
    }

    void GoForward()
    {
        while (forward.Count > 0)
        {
            string to = forward.Pop();
            if (to.Length > 0 && !children.ContainsKey(to)) continue;
            back.Push(folder);
            Show(to);
            return;
        }
    }

    void Back_Click(object sender, RoutedEventArgs e) => GoBack();
    void Forward_Click(object sender, RoutedEventArgs e) => GoForward();

    void Window_PreviewMouseUp(object sender, MouseButtonEventArgs e)
    {
        if (listing is null || e.ChangedButton is not (MouseButton.XButton1 or MouseButton.XButton2)) return;
        if (e.ChangedButton == MouseButton.XButton1) GoBack(); else GoForward();
        e.Handled = true;
    }

    // ---- dragging out: what is selected goes to Explorer (or any app) as files. The drag starts at once, with the paths
    // the files will have in a temporary folder; they are unpacked there when the button is released over something that
    // takes them, just before it gets them, as 7-Zip's own window does. Small jobs unpack quietly; big ones under the
    // progress window.

    void Grid_PreviewMouseLeftButtonDown(object sender, MouseButtonEventArgs e)
    {
        pressedAt = null;
        clickedRow = null;
        if (e.ClickCount != 1 || (e.OriginalSource as FrameworkElement)?.DataContext is not Row row) return;
        pressedAt = e.GetPosition(ItemsGrid);
        // an unselected row: the grid selects it as usual, and moving on drags it out
        if (Keyboard.Modifiers != ModifierKeys.None || !ItemsGrid.SelectedItems.Contains(row)) return;
        // a press on a selection keeps it, so several items can be dragged; a plain click selects the row alone on release
        clickedRow = row;
        ItemsGrid.Focus();
        e.Handled = true;
    }

    void Grid_PreviewMouseLeftButtonUp(object sender, MouseButtonEventArgs e)
    {
        if (clickedRow is not null && pressedAt is not null)
        {
            ItemsGrid.SelectedItem = clickedRow;
            ItemsGrid.CurrentCell = new System.Windows.Controls.DataGridCellInfo(clickedRow, ItemsGrid.Columns[0]);
        }
        pressedAt = null;
        clickedRow = null;
    }

    void Grid_PreviewMouseMove(object sender, MouseEventArgs e)
    {
        // while unpacking for a drop, the grid must not select the rows the pointer passes over
        if (draggingOut) { e.Handled = true; return; }
        if (pressedAt is not { } start || e.LeftButton != MouseButtonState.Pressed) return;
        var at = e.GetPosition(ItemsGrid);
        if (Math.Abs(at.X - start.X) < SystemParameters.MinimumHorizontalDragDistance && Math.Abs(at.Y - start.Y) < SystemParameters.MinimumVerticalDragDistance) return;
        pressedAt = null;
        clickedRow = null;
        e.Handled = true;
        Mouse.Capture(null);
        draggingOut = true;
        try { DragOut(Selected); }
        finally { draggingOut = false; }
    }

    void DragOut(List<Row> rows)
    {
        if (rows.Count == 0 || listing is null) return;
        string destination = Path.Combine(temp, "drag-" + Guid.NewGuid().ToString("N").Substring(0, 8));
        var items = rows.Select(r => r.Path).ToList();
        var effect = DragDropEffects.None;   // what the window under the pointer would do with the files
        bool released = false, unpacked = false, explorer = false;

        void Feedback(object sender, GiveFeedbackEventArgs e) => effect = e.Effects;
        void Continue(object sender, QueryContinueDragEventArgs e)
        {
            const DragDropKeyStates buttons = DragDropKeyStates.LeftMouseButton | DragDropKeyStates.RightMouseButton | DragDropKeyStates.MiddleMouseButton;
            if (e.EscapePressed || (e.KeyStates & buttons) != 0) return;
            if (!released)
            {
                // after a quick flick Windows hasn't asked the window under the pointer yet: one more turn, and effect is its answer
                released = true;
                e.Action = DragAction.Continue;
                e.Handled = true;
                return;
            }
            if (effect == DragDropEffects.None) return;
            // released over something that takes files: Windows waits for this answer before it hands them over
            explorer = OverExplorer();
            var frame = new DispatcherFrame();
            async void Go()
            {
                try { unpacked = await UnpackForDrop(rows, items, destination); }
                finally { frame.Continue = false; }
            }
            Go();
            Dispatcher.PushFrame(frame);
            if (unpacked) return;
            e.Action = DragAction.Cancel;
            e.Handled = true;
        }

        ItemsGrid.GiveFeedback += Feedback;
        ItemsGrid.QueryContinueDrag += Continue;
        try
        {
            var files = items.Select(i => Path.Combine(destination, i)).ToArray();
            DragDrop.DoDragDrop(ItemsGrid, new DataObject(DataFormats.FileDrop, files), DragDropEffects.Copy);
        }
        finally
        {
            ItemsGrid.GiveFeedback -= Feedback;
            ItemsGrid.QueryContinueDrag -= Continue;
        }
        // Explorer has its own copy once the drop is over. Another program may go on reading these (a browser uploading
        // them, say), and doesn't tell when it is done: they stay until the window closes.
        if (!unpacked) Remove(destination);   // stopped or failed: what was unpacked until then
        else if (explorer) RemoveDropped(destination);
    }

    static async void RemoveDropped(string folder)
    {
        string done = folder + "-done";
        while (Directory.Exists(folder))
        {
            await Task.Delay(TimeSpan.FromSeconds(10));   // dropped on a program's icon, that program opens them now
            try { Directory.Move(folder, done); }   // refused while any file in it is open: then none is deleted
            catch (Exception e) when (e is IOException or UnauthorizedAccessException) { continue; }
            await Task.Run(() => Remove(done));
        }
    }

    /// <summary>What drags left behind when the app was stopped before it could clean up, unless another window may be using it.</summary>
    void RemoveOldDrags()
    {
        using var me = Process.GetCurrentProcess();
        if (Process.GetProcessesByName(me.ProcessName).Length > 1 || !Directory.Exists(Temps)) return;
        foreach (string old in Directory.GetDirectories(Temps).Where(d => d != temp))
        {
            foreach (string drag in Directory.GetDirectories(old, "drag-*")) Remove(drag);
            if (!Directory.EnumerateFileSystemEntries(old).Any()) Remove(old);
        }
    }

    /// <summary>
    /// Deletes a temporary folder, also with what stops Directory.Delete: read-only files, and paths over 260 letters
    /// (7-Zip writes both). What is still open in a program stays.
    /// </summary>
    static void Remove(string folder)
    {
        static void MakeWritable(DirectoryInfo dir)
        {
            foreach (var item in dir.GetFileSystemInfos())
            {
                if ((item.Attributes & FileAttributes.ReparsePoint) != 0) continue;   // a link: what it points to is not ours
                if ((item.Attributes & FileAttributes.ReadOnly) != 0) item.Attributes &= ~FileAttributes.ReadOnly;
                if (item is DirectoryInfo sub) MakeWritable(sub);
            }
        }
        var root = new DirectoryInfo(@"\\?\" + folder);
        try
        {
            if (!root.Exists) return;
            MakeWritable(root);
            root.Delete(recursive: true);
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { }
    }

    /// <summary>Whether the pointer is over a window of Explorer: a folder or the desktop.</summary>
    static bool OverExplorer()
    {
        GetCursorPos(out var at);
        GetWindowThreadProcessId(WindowFromPoint(at), out int id);
        using var p = Process.GetProcessById(id);
        return p.ProcessName.Equals("explorer", StringComparison.OrdinalIgnoreCase);
    }

    [StructLayout(LayoutKind.Sequential)]
    struct ScreenPoint { public int X, Y; }
    [DllImport("user32.dll")] static extern bool GetCursorPos(out ScreenPoint at);
    [DllImport("user32.dll")] static extern IntPtr WindowFromPoint(ScreenPoint at);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr window, out int process);

    async Task<bool> UnpackForDrop(List<Row> rows, List<string> items, string destination)
    {
        const long small = 64L << 20;
        // a small file can still take long to reach in a big solid archive
        bool quiet = rows.Sum(r => r.Size) < small && new FileInfo(archive!) is { Exists: true, Length: < small }
            && !rows.Any(r => entries.GetValueOrDefault(r.Path)?.Encrypted == true && password is null);
        if (!quiet)
        {
            var (done, pw) = await ProgressWindow.Run(this, T("Extracting {0}", Path.GetFileName(archive)!), archive!, password,
                (p, progress, ct) => SevenZip.ExtractAsync(archive!, listing!.Compound, destination, items, p, progress, ct),
                () => SevenZip.Plan(listing!, items, archive!));
            if (done) password = pw;
            return done;
        }
        Mouse.OverrideCursor = Cursors.AppStarting;
        try
        {
            await SevenZip.ExtractAsync(archive!, listing!.Compound, destination, items, password, null);
            return true;
        }
        catch (Exception ex) when (ex is ArchiveException or IOException or UnauthorizedAccessException)
        {
            Mouse.OverrideCursor = null;
            App.Say(this, T("This couldn't be finished:") + "\n\n" + ex.Message, MessageBoxImage.Error);
            return false;
        }
        finally { Mouse.OverrideCursor = null; }
    }

    void More_Click(object sender, RoutedEventArgs e)
    {
        MoreMenu.PlacementTarget = MoreButton;
        MoreMenu.Placement = System.Windows.Controls.Primitives.PlacementMode.Bottom;
        MoreMenu.IsOpen = true;
    }

    void Settings_Click(object sender, RoutedEventArgs e) => SettingsPopup.IsOpen = true;

    async void Open_Click(object sender, RoutedEventArgs e)
    {
        var dialog = new Microsoft.Win32.OpenFileDialog
        {
            Filter = T("Archives") + "|" + string.Join(";", SevenZip.Extensions.Select(x => "*" + x)) + "|" + T("All files") + "|*.*",
        };
        if (dialog.ShowDialog(this) == true) await Open(dialog.FileName, null);
    }

    async void New_Click(object sender, RoutedEventArgs e)
    {
        var dialog = new Microsoft.Win32.OpenFileDialog { Multiselect = true, Title = T("Choose the files to put in the archive") };
        if (dialog.ShowDialog(this) == true) await Add(dialog.FileNames);
    }

    async Task Add(IReadOnlyList<string> paths)
    {
        var choice = AddWindow.Ask(this, paths);
        if (choice is not null && await AddWindow.Compress(this, paths, choice) && SevenZip.PartsOf(choice.Archive).FirstOrDefault() is { } made)
            await Open(made, choice.Password);
    }

    void Window_DragOver(object sender, DragEventArgs e)
    {
        e.Effects = !draggingOut && e.Data.GetDataPresent(DataFormats.FileDrop) ? DragDropEffects.Copy : DragDropEffects.None;
        e.Handled = true;
    }

    /// <summary>An archive dropped opens; files dropped go into the archive open (after asking), or into a new one.</summary>
    async void Window_Drop(object sender, DragEventArgs e)
    {
        if (draggingOut || e.Data.GetData(DataFormats.FileDrop) is not string[] { Length: > 0 } paths) return;
        if (paths.Length == 1 && File.Exists(paths[0]) && SevenZip.IsArchive(paths[0])) await Open(paths[0], null);
        else if (Writable && App.Confirm(this, T("Add {0} to {1}?", paths.Length == 1 ? Path.GetFileName(Compat.TrimEnd(paths[0])) : N(paths.Length, "{0:N0} item", "{0:N0} items"), Path.GetFileName(archive)!)))
            await AddInto(paths);
        else if (!Writable) await Add(paths);
    }

    void ThemeBox_SelectionChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e)
    {
        if (!ready || ThemeBox.SelectedItem is not Option o || o.Code == App.Settings.Theme) return;
        App.Settings.Theme = o.Code;
        App.Settings.Save();
        App.ApplyTheme();
    }

    void LanguageBox_SelectionChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e)
    {
        if (!ready || LanguageBox.SelectedItem is not Option o || o.Code == App.Settings.Language) return;
        App.Settings.Language = o.Code;
        App.Settings.Save();
        // every window reads its words once: start again in the new language, with the same archive open
        Process.Start(System.Reflection.Assembly.GetEntryAssembly()!.Location, archive is null ? "" : Compat.Quote(archive));
        Close();
    }

    void Window_Closed(object? sender, EventArgs e) => Remove(temp);   // not what is still open in its app
}
