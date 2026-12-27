using System.Diagnostics;
using System.IO;
using System.Windows;
using System.Windows.Threading;
using static ArchiveLabs.Strings;

namespace ArchiveLabs;

/// <summary>
/// A job on an archive, with its progress and a Cancel button. Given what the job works through (a Work), it also shows
/// the file being worked on and its own progress, the sizes, the ratio, the speed and the time left.
/// </summary>
public partial class ProgressWindow : Window
{
    readonly CancellationTokenSource cancel = new();
    readonly Stopwatch clock = Stopwatch.StartNew();
    readonly DispatcherTimer timer = new() { Interval = TimeSpan.FromMilliseconds(250) };
    bool finished;
    Work? work;
    long[] starts = [];   // where each file starts, in bytes of all of them
    long total;
    bool outputExisted;
    int percent = -1;

    ProgressWindow(string heading)
    {
        InitializeComponent();
        Heading.Text = heading;
        timer.Tick += (_, _) => Refresh();
    }

    /// <summary>
    /// Runs the work under a progress window. When the archive asks for a password, asks the user and tries again.
    /// Errors and warnings are shown here. Returns whether it finished, and the password that worked.
    /// plan: what the job goes through, worked out beside it (a big folder takes a moment to walk).
    /// </summary>
    public static async Task<(bool Done, string? Password)> Run(Window? owner, string heading, string archive, string? password,
        Func<string?, IProgress<int>, CancellationToken, Task<string?>> work, Func<Work>? plan = null)
    {
        var w = new ProgressWindow(heading);
        if (owner is { IsVisible: true }) { w.Owner = owner; owner.IsEnabled = false; }
        else w.WindowStartupLocation = WindowStartupLocation.CenterScreen;
        w.Show();
        w.timer.Start();
        if (plan is not null) _ = w.Use(plan);
        var progress = new Progress<int>(p => { w.percent = p; w.Refresh(); });
        try
        {
            while (true)
            {
                try
                {
                    string? warnings = await work(password, progress, w.cancel.Token);
                    if (warnings is not null) App.Say(w, T("Finished, with warnings:") + "\n\n" + warnings, MessageBoxImage.Warning);
                    return (true, password);
                }
                catch (PasswordNeededException e)
                {
                    password = PasswordWindow.Ask(w, Path.GetFileName(archive), e.Wrong);
                    if (password is null) return (false, null);
                    w.clock.Restart();
                }
            }
        }
        catch (OperationCanceledException) { return (false, password); }
        catch (Exception e) when (e is ArchiveException or IOException or UnauthorizedAccessException)
        {
            App.Say(w, T("This couldn't be finished:") + "\n\n" + e.Message, MessageBoxImage.Error);
            return (false, password);
        }
        finally
        {
            w.timer.Stop();
            if (owner is not null) owner.IsEnabled = true;
            w.finished = true;
            w.Close();
            owner?.Activate();
        }
    }

    async Task Use(Func<Work> plan)
    {
        Work found;
        try { found = await Task.Run(plan); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or ArchiveException) { return; }   // the plain bar is still there
        if (finished || found.Files.Count == 0) return;
        work = found;
        starts = new long[found.Files.Count];
        for (int i = 0; i < found.Files.Count; i++) { starts[i] = total; total += found.Files[i].Size; }
        outputExisted = found.Output is not null && File.Exists(found.Output);
        bool compressing = found.Output is not null;
        SizeName.Text = compressing ? T("Original size") : T("Unpacked size");
        PackedName.Text = compressing ? T("Compressed") : T("Archive size");
        DoneName.Text = compressing ? T("Processed") : T("Extracted");
        FilePanel.Visibility = Stats.Visibility = Visibility.Visible;
        Refresh();
    }

    /// <summary>
    /// 7-Zip says only how far it is in percent of all the bytes; the file at that point is the one it works on (its own
    /// "current file" runs ahead, as it reads in advance). Small files go by within one percent.
    /// </summary>
    void Refresh()
    {
        if (percent >= 0)
        {
            Bar.IsIndeterminate = false;
            Bar.Value = percent;
            Percent.Text = percent + "%";
        }
        if (work is null) return;
        double seconds = clock.Elapsed.TotalSeconds;
        long done = (long)(Math.Max(percent, 0) / 100.0 * total);
        int i = Array.BinarySearch(starts, done);
        if (i < 0) i = ~i - 1;
        i = Math.Max(0, Math.Min(i, starts.Length - 1));
        // skip the empty files that start at the same byte: the one being read is the last of them
        while (i + 1 < starts.Length && starts[i + 1] <= done && work.Files[i + 1].Size == 0) i++;
        var file = work.Files[i];
        int filePercent = file.Size == 0 ? 100 : (int)Math.Min(100, (done - starts[i]) * 100 / file.Size);
        FileName.Text = percent >= 100 ? T("Finishing…") : file.Name;
        FileBar.Value = filePercent;
        FilePercent.Text = filePercent + "%";

        long packed = work.Packed;
        if (work.Output is not null)
        {
            // a new archive grows under its own name (or as its parts); one being added to is rewritten as name.tmp beside it
            packed = outputExisted ? Length(work.Output + ".tmp") ?? Length(work.Output) ?? 0
                : SevenZip.PartsOf(work.Output).Sum(p => Length(p) ?? 0);
        }
        SizeValue.Text = MainWindow.Bytes(total);
        PackedValue.Text = MainWindow.Bytes(packed);
        DoneValue.Text = T("{0} of {1}", MainWindow.Bytes(done), MainWindow.Bytes(total));
        RatioValue.Text = work.Output is null ? (total > 0 ? $"{packed * 100.0 / total:N0}%" : "")
            : done > 0 && packed > 0 ? $"{Math.Min(packed * 100.0 / done, 999):N0}%" : "…";
        FilesValue.Text = T("{0:N0} of {1:N0}", i + 1, work.Files.Count);
        SpeedValue.Text = seconds > 1 && done > 0 ? T("{0}/s", MainWindow.Bytes((long)(done / seconds))) : "…";
        ElapsedValue.Text = Time(seconds);
        LeftValue.Text = seconds > 2 && done > 0 && percent < 100 ? Time(seconds * (total - done) / done) : "…";
    }

    static long? Length(string path)
    {
        try { return File.Exists(path) ? new FileInfo(path).Length : null; }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return null; }
    }

    static string Time(double seconds)
    {
        var t = TimeSpan.FromSeconds(Math.Round(seconds));
        return t.TotalHours >= 1 ? t.ToString(@"h\:mm\:ss") : t.ToString(@"m\:ss");
    }

    void Cancel_Click(object sender, RoutedEventArgs e) => Stop();

    void Stop()
    {
        cancel.Cancel();
        Heading.Text = T("Stopping…");
        CancelButton.IsEnabled = false;
    }

    void Window_Closing(object? sender, System.ComponentModel.CancelEventArgs e)
    {
        if (finished) return;
        e.Cancel = true;   // closing means stop: the window goes once the work has
        Stop();
    }
}
