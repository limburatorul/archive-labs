# Archive Labs

Opens, extracts and makes archives on Windows. One window to look inside, one right-click menu in Explorer, built on 7-Zip.

![Archive Labs with a 7z archive open: its folders and files, the recent archives on the left, details on the right](assets/screenshot.png)

**Opens** 7z, ZIP, RAR (RAR5 too), TAR, GZ, XZ, BZ2, ZST, ISO, CAB, WIM, ARJ, CPIO, RPM, DEB, LZMA and split archives.

**Creates** 7z, ZIP, TAR, TAR.GZ and TAR.XZ, whole or split into parts, and self-extracting `.exe` files. 7z and ZIP take an
AES-256 password; 7z can hide the file names too. RAR is created only on a computer where WinRAR is installed, through its
`Rar.exe`: the format is closed, and no other program may write it. Opening RAR needs nothing else.

- **Drag files out** of the window into a folder, and drop files in. Dragged files are unpacked when you let go.
- **Change an archive** without unpacking it: add, rename and delete inside it, convert it to another format, test it.
- **Explorer's right-click menu**: Extract here, Extract to folder, Add to archive, Compress to .7z, Compress to .zip
  (on Windows 11 under *Show more options*).
- **Extracting never overwrites**: when a name is taken, the extracted file gets a numbered name.
- The progress window shows the file at work, sizes, ratio, speed and time left.
- Search in the whole archive, details of the archive and of the selection, light and dark.
- English, Deutsch, Español, Français, Italiano, 日本語, Polski, Русский, Türkçe, 简体中文, 繁體中文. The translations have
  not been checked by native speakers; corrections are welcome.

Free, MIT licence. Windows 7 SP1 to 11, x64. It never connects to the internet.

## Install

Download `ArchiveLabs-v<version>-setup.exe` from [Releases](https://github.com/limburatorul/archive-labs/releases/latest).
It installs to `C:\Program Files\ProtagonistLabs\Archive Labs`. Setup is large because it carries Microsoft's .NET Framework 4.8
and one Windows 7 update, installed only where they are missing.

Archive Labs does not update itself. [Launchpad](https://protagonistlabs.app/launchpad/) shows and installs new versions.

## Run, check, release

```
dotnet run --project src/ArchiveLabs
```

```
dotnet run --project tests/ArchiveLabs.Check
```

Makes, opens, splits, converts, changes and extracts real archives in a temporary folder, and checks the translations.

```
powershell -File packaging\build-release.ps1
```

Runs the checks, publishes the app and builds `publish\ArchiveLabs-v<version>-setup.exe` (Inno Setup 6). It needs Microsoft's two
installers in `packaging\prereqs`; the script names them and where they come from. The version is `<Version>` in
`src/ArchiveLabs/ArchiveLabs.csproj`.

## Code

| File | What is in it |
|---|---|
| `SevenZip.cs` | everything done to an archive, through `7z.exe` (and WinRAR's `Rar.exe` when it is there) |
| `MainWindow.xaml.cs` | the window: browsing, search, drag in and out |
| `AddWindow`, `ProgressWindow`, `PasswordWindow` | the dialogs |
| `App.xaml.cs` | the command line Explorer's menu uses |
| `ShellIcon.cs` | file icons, and the archive icons Explorer shows |
| `Strings.cs`, `Lang/` | the languages |

## 7-Zip

`engine/7-Zip` holds files of [7-Zip](https://www.7-zip.org/) 26.06, Copyright (C) 1999-2026 Igor Pavlov, under the
GNU LGPL with the unRAR licence restriction: see [its licence](engine/7-Zip/License.txt). Source code: https://www.7-zip.org/.

Part of [Protagonist Labs](https://protagonistlabs.app/?utm_source=github&utm_medium=readme&utm_campaign=archivelabs).
