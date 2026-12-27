using System.Windows;
using System.Windows.Automation;
using static ArchiveLabs.Strings;

namespace ArchiveLabs;

/// <summary>Asks for one thing: an archive's password, or a line of text (a new name).</summary>
public partial class PasswordWindow : Window
{
    readonly bool text;

    PasswordWindow(string heading, bool wrong, string? field = null, string? value = null)
    {
        InitializeComponent();
        Heading.Text = heading;
        WrongText.Visibility = wrong ? Visibility.Visible : Visibility.Collapsed;
        text = field is not null;
        if (text)
        {
            FieldName.Text = field;
            AutomationProperties.SetName(TextField, field);
            Box.Visibility = Visibility.Collapsed;
            TextField.Visibility = Visibility.Visible;
            TextField.Text = value ?? "";
        }
        Loaded += (_, _) =>
        {
            if (!text) { Box.Focus(); return; }
            TextField.Focus();
            // the name without its extension, as Explorer and Finder select it
            int dot = TextField.Text!.LastIndexOf('.');
            TextField.Select(0, dot > 0 ? dot : TextField.Text.Length);
        };
    }

    static PasswordWindow Show(Window? owner, PasswordWindow w)
    {
        if (owner is { IsVisible: true }) w.Owner = owner;
        else w.WindowStartupLocation = WindowStartupLocation.CenterScreen;
        return w;
    }

    /// <summary>The password typed, or null when the user cancelled.</summary>
    public static string? Ask(Window? owner, string archive, bool wrong)
    {
        var w = Show(owner, new PasswordWindow(T("Enter the password for {0}", archive), wrong));
        return w.ShowDialog() == true ? w.Box.Password : null;
    }

    /// <summary>The text typed (trimmed), or null when the user cancelled.</summary>
    public static string? AskText(Window? owner, string heading, string field, string value)
    {
        var w = Show(owner, new PasswordWindow(heading, false, field, value));
        return w.ShowDialog() == true ? w.TextField.Text.Trim() : null;
    }

    void Ok_Click(object sender, RoutedEventArgs e)
    {
        if (text ? TextField.Text.Trim().Length == 0 : Box.Password.Length == 0) { (text ? (UIElement)TextField : Box).Focus(); return; }
        DialogResult = true;
    }
}
