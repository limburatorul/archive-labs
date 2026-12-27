; Inno Setup script for Archive Labs, modelled on Event Labs'. Build it through build-release.ps1, which runs the
; checks, builds the app and passes the version in. Nothing has to be on the computer before, from Windows 7 SP1 to
; Windows 11: the app runs on .NET Framework 4.8, and Setup brings it (and the Windows 7 update WPF needs) in
; packaging\prereqs, installing them only where they are missing.

#define AppName "Archive Labs"
#define AppExe "ArchiveLabs.exe"
#define AppPublisher "Protagonist Labs"

#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif

[Setup]
; Never change AppId: it is what ties an update to the installation it replaces.
AppId={{5C0E2D41-8B7A-4F63-9E1D-3A2B7C9F4E85}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher={#AppPublisher}
VersionInfoVersion={#AppVersion}
; Per machine, in the studio's common folder, like the other apps: the Explorer menu is there for every user.
PrivilegesRequired=admin
DefaultDirName={autopf}\ProtagonistLabs\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
DisableDirPage=auto
UninstallDisplayIcon={app}\{#AppExe}
UninstallDisplayName={#AppName}
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
ChangesAssociations=yes
CloseApplications=force
RestartApplications=no
OutputDir=..\publish
OutputBaseFilename=ArchiveLabs-v{#AppVersion}-setup
SetupIconFile=..\assets\archivelabs.ico
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
; the build passes the "certum" sign tool when the certificate is there; Inno signs the installer and the uninstaller
#ifdef Signed
SignTool=certum
SignedUninstaller=yes
#endif
; .NET Framework 4.8 needs Windows 7 SP1 at least
MinVersion=6.1sp1

[Languages]
; Setup picks the one that matches Windows; the app does the same on its own (Settings.Language = "auto").
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "de"; MessagesFile: "compiler:Languages\German.isl"
Name: "it"; MessagesFile: "compiler:Languages\Italian.isl"
Name: "ja"; MessagesFile: "compiler:Languages\Japanese.isl"
Name: "ru"; MessagesFile: "compiler:Languages\Russian.isl"
Name: "es"; MessagesFile: "compiler:Languages\Spanish.isl"
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"
Name: "pl"; MessagesFile: "compiler:Languages\Polish.isl"
Name: "tr"; MessagesFile: "compiler:Languages\Turkish.isl"
; Inno Setup ships no Chinese: on a Chinese Windows Setup and the Explorer menu are in English, the app itself in Chinese.

[CustomMessages]
; The Explorer menu's words, written into the registry at install time in Setup's language. This file is UTF-8 with
; a BOM, which Inno Setup needs to read these lines.
en.ArchiveType=Archive
en.MenuAdd=Add to archive…
en.Menu7z=Compress to .7z…
en.MenuZip=Compress to .zip…
en.MenuOpen=Open with Archive Labs
en.MenuExtractHere=Extract here
en.MenuExtractFolder=Extract to folder
en.DefaultApps=Choose Archive Labs for archives in Default apps
de.ArchiveType=Archiv
de.MenuAdd=Zum Archiv hinzufügen…
de.Menu7z=In .7z komprimieren…
de.MenuZip=In .zip komprimieren…
de.MenuOpen=Mit Archive Labs öffnen
de.MenuExtractHere=Hier extrahieren
de.MenuExtractFolder=In Ordner extrahieren
de.DefaultApps=Archive Labs in den Standard-Apps für Archive auswählen
it.ArchiveType=Archivio
it.MenuAdd=Aggiungi all'archivio…
it.Menu7z=Comprimi in .7z…
it.MenuZip=Comprimi in .zip…
it.MenuOpen=Apri con Archive Labs
it.MenuExtractHere=Estrai qui
it.MenuExtractFolder=Estrai in una cartella
it.DefaultApps=Scegli Archive Labs per gli archivi in App predefinite
ja.ArchiveType=書庫
ja.MenuAdd=書庫に追加…
ja.Menu7z=.7z に圧縮…
ja.MenuZip=.zip に圧縮…
ja.MenuOpen=Archive Labs で開く
ja.MenuExtractHere=ここに展開
ja.MenuExtractFolder=フォルダーに展開
ja.DefaultApps=既定のアプリで書庫に Archive Labs を選ぶ
ru.ArchiveType=Архив
ru.MenuAdd=Добавить в архив…
ru.Menu7z=Сжать в .7z…
ru.MenuZip=Сжать в .zip…
ru.MenuOpen=Открыть в Archive Labs
ru.MenuExtractHere=Извлечь сюда
ru.MenuExtractFolder=Извлечь в папку
ru.DefaultApps=Выбрать Archive Labs для архивов в приложениях по умолчанию
es.ArchiveType=Archivo comprimido
es.MenuAdd=Agregar al archivo…
es.Menu7z=Comprimir en .7z…
es.MenuZip=Comprimir en .zip…
es.MenuOpen=Abrir con Archive Labs
es.MenuExtractHere=Extraer aquí
es.MenuExtractFolder=Extraer en una carpeta
es.DefaultApps=Elegir Archive Labs para los archivos comprimidos en Aplicaciones predeterminadas
fr.ArchiveType=Archive
fr.MenuAdd=Ajouter à l’archive…
fr.Menu7z=Compresser en .7z…
fr.MenuZip=Compresser en .zip…
fr.MenuOpen=Ouvrir avec Archive Labs
fr.MenuExtractHere=Extraire ici
fr.MenuExtractFolder=Extraire dans un dossier
fr.DefaultApps=Choisir Archive Labs pour les archives dans Applications par défaut
pl.ArchiveType=Archiwum
pl.MenuAdd=Dodaj do archiwum…
pl.Menu7z=Kompresuj do .7z…
pl.MenuZip=Kompresuj do .zip…
pl.MenuOpen=Otwórz w Archive Labs
pl.MenuExtractHere=Wyodrębnij tutaj
pl.MenuExtractFolder=Wyodrębnij do folderu
pl.DefaultApps=Wybierz Archive Labs dla archiwów w Aplikacjach domyślnych
tr.ArchiveType=Arşiv
tr.MenuAdd=Arşive ekle…
tr.Menu7z=.7z olarak sıkıştır…
tr.MenuZip=.zip olarak sıkıştır…
tr.MenuOpen=Archive Labs ile aç
tr.MenuExtractHere=Buraya ayıkla
tr.MenuExtractFolder=Klasöre ayıkla
tr.DefaultApps=Varsayılan uygulamalarda arşivler için Archive Labs'i seçin

en.PrereqTitle=Getting Windows ready
en.PrereqNet=Installing .NET Framework 4.8, which Archive Labs runs on. This can take several minutes.
en.PrereqKb=Installing the Windows 7 update KB4019990 (D3DCompiler_47), which .NET needs to draw windows.
en.PrereqFailed=could not be installed (code %1). Install it from Windows Update, then run this Setup again.
de.PrereqTitle=Windows wird vorbereitet
de.PrereqNet=Installiert wird .NET Framework 4.8, auf dem Archive Labs läuft. Dies kann einige Minuten dauern.
de.PrereqKb=Installiert wird das Windows 7-Update KB4019990 (D3DCompiler_47), das .NET zum Zeichnen von Fenstern benötigt.
de.PrereqFailed=konnte nicht installiert werden (Code %1). Installieren Sie es über Windows Update und führen Sie dieses Setup erneut aus.
it.PrereqTitle=Preparazione di Windows
it.PrereqNet=Installazione di .NET Framework 4.8, su cui funziona Archive Labs. Può richiedere alcuni minuti.
it.PrereqKb=Installazione dell'aggiornamento di Windows 7 KB4019990 (D3DCompiler_47), necessario a .NET per disegnare le finestre.
it.PrereqFailed=non è stato possibile installarlo (codice %1). Installalo da Windows Update, poi esegui di nuovo questo programma di installazione.
ja.PrereqTitle=Windows を準備しています
ja.PrereqNet=Archive Labs の動作に必要な .NET Framework 4.8 をインストールしています。数分かかることがあります。
ja.PrereqKb=.NET がウィンドウを描画するのに必要な Windows 7 更新プログラム KB4019990 (D3DCompiler_47) をインストールしています。
ja.PrereqFailed=をインストールできませんでした (コード %1)。Windows Update からインストールしてから、このセットアップをもう一度実行してください。
ru.PrereqTitle=Подготовка Windows
ru.PrereqNet=Устанавливается .NET Framework 4.8, на котором работает Archive Labs. Это может занять несколько минут.
ru.PrereqKb=Устанавливается обновление Windows 7 KB4019990 (D3DCompiler_47), нужное .NET для отрисовки окон.
ru.PrereqFailed=не удалось установить (код %1). Установите его через Центр обновления Windows и снова запустите эту программу установки.
es.PrereqTitle=Preparando Windows
es.PrereqNet=Instalando .NET Framework 4.8, sobre el que funciona Archive Labs. Puede tardar varios minutos.
es.PrereqKb=Instalando la actualización de Windows 7 KB4019990 (D3DCompiler_47), que .NET necesita para dibujar ventanas.
es.PrereqFailed=no se pudo instalar (código %1). Instálelo desde Windows Update y vuelva a ejecutar este programa de instalación.
fr.PrereqTitle=Préparation de Windows
fr.PrereqNet=Installation de .NET Framework 4.8, sur lequel fonctionne Archive Labs. Cela peut prendre plusieurs minutes.
fr.PrereqKb=Installation de la mise à jour Windows 7 KB4019990 (D3DCompiler_47), dont .NET a besoin pour dessiner les fenêtres.
fr.PrereqFailed=n’a pas pu être installé (code %1). Installez-le depuis Windows Update, puis relancez ce programme d’installation.
pl.PrereqTitle=Przygotowywanie systemu Windows
pl.PrereqNet=Instalowanie .NET Framework 4.8, na którym działa Archive Labs. Może to potrwać kilka minut.
pl.PrereqKb=Instalowanie aktualizacji systemu Windows 7 KB4019990 (D3DCompiler_47), której .NET potrzebuje do rysowania okien.
pl.PrereqFailed=nie można zainstalować (kod %1). Zainstaluj go z usługi Windows Update, a następnie ponownie uruchom tę instalację.
tr.PrereqTitle=Windows hazırlanıyor
tr.PrereqNet=Archive Labs'in üzerinde çalıştığı .NET Framework 4.8 yükleniyor. Bu birkaç dakika sürebilir.
tr.PrereqKb=.NET'in pencere çizmek için ihtiyaç duyduğu Windows 7 güncelleştirmesi KB4019990 (D3DCompiler_47) yükleniyor.
tr.PrereqFailed=yüklenemedi (kod %1). Windows Update üzerinden yükleyin, ardından bu kurulumu yeniden çalıştırın.

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; the app, 7-Zip (7-Zip\7z.exe, 7z.dll, 7z.sfx for self-extracting archives, License.txt) and the archive icons (Icons\) in one folder
Source: "..\publish\stage\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "README.txt"; DestDir: "{app}"; Flags: ignoreversion
; Microsoft's own installers, signed by Microsoft, unpacked only when needed (InstallPrerequisites)
Source: "prereqs\ndp48-x86-x64-allos-enu.exe"; Flags: dontcopy
Source: "prereqs\windows6.1-kb4019990-x64.msu"; Flags: dontcopy

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{group}\{cm:UninstallProgram,{#AppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Registry]
; Generated: every extension here is one SevenZip.Extensions opens. Keep the two lists the same.
; "Open with" and double click: a ProgID per type, each with its own icon (Icons\<type>.ico, drawn by ShellIcon.Archive),
; offered for every archive type, the default only where nothing else is. ArchiveLabs.Archive, the one ProgID of 1.0,
; stays: a type the user gave to Archive Labs then still names it until chosen again in Default apps.
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.Archive"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.Archive\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.Archive\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""; Flags: uninsdeletekey
; Settings > Default apps > Archive Labs: lets the user make it the default for each type (Windows allows no app to do it itself)
Root: HKA; Subkey: "Software\RegisteredApplications"; ValueType: string; ValueName: "{#AppName}"; ValueData: "Software\ProtagonistLabs\{#AppName}\Capabilities"; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities"; ValueType: string; ValueName: "ApplicationName"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities"; ValueType: string; ValueName: "ApplicationDescription"; ValueData: "{cm:ArchiveType}"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.7z"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.7z\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\7z.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.7z\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.7z"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.7z"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.7z"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.7z"; Check: WasOurs('.7z')
Root: HKA; Subkey: "Software\Classes\.7z\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.7z\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.7z"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".7z"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".7z"; ValueData: "ArchiveLabs.7z"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.zip"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.zip\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\zip.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.zip\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.zip"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.zip"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.zip"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.zip"; Check: WasOurs('.zip')
Root: HKA; Subkey: "Software\Classes\.zip\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.zip\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.zip"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".zip"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".zip"; ValueData: "ArchiveLabs.zip"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.rar"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.rar\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\rar.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.rar\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.rar"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.rar"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.rar"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.rar"; Check: WasOurs('.rar')
Root: HKA; Subkey: "Software\Classes\.rar\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.rar\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.rar"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".rar"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".rar"; ValueData: "ArchiveLabs.rar"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.tar"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.tar\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\tar.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.tar\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.tar"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.tar"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.tar"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.tar"; Check: WasOurs('.tar')
Root: HKA; Subkey: "Software\Classes\.tar\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.tar\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.tar"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".tar"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".tar"; ValueData: "ArchiveLabs.tar"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.gz"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.gz\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\gz.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.gz\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.gz"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.gz"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.gz"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.gz"; Check: WasOurs('.gz')
Root: HKA; Subkey: "Software\Classes\.gz\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.gz\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.gz"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".gz"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".gz"; ValueData: "ArchiveLabs.gz"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.tgz"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.tgz\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\tgz.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.tgz\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.tgz"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.tgz"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.tgz"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.tgz"; Check: WasOurs('.tgz')
Root: HKA; Subkey: "Software\Classes\.tgz\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.tgz\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.tgz"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".tgz"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".tgz"; ValueData: "ArchiveLabs.tgz"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.xz"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.xz\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\xz.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.xz\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.xz"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.xz"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.xz"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.xz"; Check: WasOurs('.xz')
Root: HKA; Subkey: "Software\Classes\.xz\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.xz\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.xz"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".xz"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".xz"; ValueData: "ArchiveLabs.xz"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.txz"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.txz\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\txz.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.txz\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.txz"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.txz"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.txz"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.txz"; Check: WasOurs('.txz')
Root: HKA; Subkey: "Software\Classes\.txz\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.txz\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.txz"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".txz"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".txz"; ValueData: "ArchiveLabs.txz"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.bz2"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.bz2\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\bz2.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.bz2\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.bz2"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.bz2"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.bz2"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.bz2"; Check: WasOurs('.bz2')
Root: HKA; Subkey: "Software\Classes\.bz2\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.bz2\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.bz2"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".bz2"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".bz2"; ValueData: "ArchiveLabs.bz2"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.tbz2"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.tbz2\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\tbz2.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.tbz2\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.tbz2"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.tbz2"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.tbz2"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.tbz2"; Check: WasOurs('.tbz2')
Root: HKA; Subkey: "Software\Classes\.tbz2\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.tbz2\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.tbz2"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".tbz2"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".tbz2"; ValueData: "ArchiveLabs.tbz2"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.zst"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.zst\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\zst.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.zst\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.zst"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.zst"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.zst"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.zst"; Check: WasOurs('.zst')
Root: HKA; Subkey: "Software\Classes\.zst\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.zst\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.zst"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".zst"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".zst"; ValueData: "ArchiveLabs.zst"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.lz"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.lz\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\lz.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.lz\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.lz"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.lz"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.lz"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.lz"; Check: WasOurs('.lz')
Root: HKA; Subkey: "Software\Classes\.lz\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.lz\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.lz"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".lz"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".lz"; ValueData: "ArchiveLabs.lz"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.lzma"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.lzma\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\lzma.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.lzma\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.lzma"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.lzma"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.lzma"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.lzma"; Check: WasOurs('.lzma')
Root: HKA; Subkey: "Software\Classes\.lzma\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.lzma\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.lzma"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".lzma"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".lzma"; ValueData: "ArchiveLabs.lzma"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.cab"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.cab\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\cab.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.cab\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.cab"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.cab"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.cab"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.cab"; Check: WasOurs('.cab')
Root: HKA; Subkey: "Software\Classes\.cab\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.cab\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.cab"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".cab"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".cab"; ValueData: "ArchiveLabs.cab"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.iso"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.iso\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\iso.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.iso\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.iso"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.iso"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.iso"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.iso"; Check: WasOurs('.iso')
Root: HKA; Subkey: "Software\Classes\.iso\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.iso\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.iso"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".iso"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".iso"; ValueData: "ArchiveLabs.iso"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.wim"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.wim\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\wim.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.wim\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.wim"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.wim"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.wim"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.wim"; Check: WasOurs('.wim')
Root: HKA; Subkey: "Software\Classes\.wim\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.wim\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.wim"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".wim"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".wim"; ValueData: "ArchiveLabs.wim"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.arj"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.arj\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\arj.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.arj\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.arj"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.arj"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.arj"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.arj"; Check: WasOurs('.arj')
Root: HKA; Subkey: "Software\Classes\.arj\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.arj\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.arj"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".arj"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".arj"; ValueData: "ArchiveLabs.arj"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.z"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.z\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\z.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.z\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.z"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.z"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.z"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.z"; Check: WasOurs('.z')
Root: HKA; Subkey: "Software\Classes\.z\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.z\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.z"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".z"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".z"; ValueData: "ArchiveLabs.z"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.cpio"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.cpio\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\cpio.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.cpio\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.cpio"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.cpio"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.cpio"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.cpio"; Check: WasOurs('.cpio')
Root: HKA; Subkey: "Software\Classes\.cpio\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.cpio\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.cpio"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".cpio"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".cpio"; ValueData: "ArchiveLabs.cpio"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.rpm"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.rpm\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\rpm.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.rpm\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.rpm"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.rpm"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.rpm"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.rpm"; Check: WasOurs('.rpm')
Root: HKA; Subkey: "Software\Classes\.rpm\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.rpm\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.rpm"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".rpm"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".rpm"; ValueData: "ArchiveLabs.rpm"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.deb"; ValueType: string; ValueName: ""; ValueData: "{cm:ArchiveType}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.deb\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Icons\deb.ico"
Root: HKA; Subkey: "Software\Classes\ArchiveLabs.deb\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\.deb"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.deb"; Flags: createvalueifdoesntexist
Root: HKA; Subkey: "Software\Classes\.deb"; ValueType: string; ValueName: ""; ValueData: "ArchiveLabs.deb"; Check: WasOurs('.deb')
Root: HKA; Subkey: "Software\Classes\.deb\OpenWithProgids"; ValueType: none; ValueName: "ArchiveLabs.Archive"; Flags: deletevalue
Root: HKA; Subkey: "Software\Classes\.deb\OpenWithProgids"; ValueType: string; ValueName: "ArchiveLabs.deb"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Applications\{#AppExe}\SupportedTypes"; ValueType: string; ValueName: ".deb"; ValueData: ""
Root: HKA; Subkey: "Software\ProtagonistLabs\{#AppName}\Capabilities\FileAssociations"; ValueType: string; ValueName: ".deb"; ValueData: "ArchiveLabs.deb"
; Right click in Explorer (Windows 11: under "Show more options"). Explorer starts one copy per selected item; the app
; gathers them into one archive (App.Gather). Archives get their own menu, with the extract commands; other files and folders the add ones.
Root: HKA; Subkey: "Software\Classes\*\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\*\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\*\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\*\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\*\shell\ArchiveLabs"; ValueType: string; ValueName: "AppliesTo"; ValueData: "NOT (System.FileExtension:=.7z OR System.FileExtension:=.zip OR System.FileExtension:=.rar OR System.FileExtension:=.tar OR System.FileExtension:=.gz OR System.FileExtension:=.tgz OR System.FileExtension:=.xz OR System.FileExtension:=.txz OR System.FileExtension:=.bz2 OR System.FileExtension:=.tbz2 OR System.FileExtension:=.zst OR System.FileExtension:=.lz OR System.FileExtension:=.lzma OR System.FileExtension:=.cab OR System.FileExtension:=.iso OR System.FileExtension:=.wim OR System.FileExtension:=.arj OR System.FileExtension:=.z OR System.FileExtension:=.cpio OR System.FileExtension:=.rpm OR System.FileExtension:=.deb)"
Root: HKA; Subkey: "Software\Classes\*\shell\ArchiveLabs\shell\1add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\*\shell\ArchiveLabs\shell\1add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\*\shell\ArchiveLabs\shell\1add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\*\shell\ArchiveLabs\shell\2add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\*\shell\ArchiveLabs\shell\2add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\*\shell\ArchiveLabs\shell\2add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\*\shell\ArchiveLabs\shell\3addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\*\shell\ArchiveLabs\shell\3addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\*\shell\ArchiveLabs\shell\3addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\Directory\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\Directory\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\Directory\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\Directory\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\Directory\shell\ArchiveLabs\shell\1add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\Directory\shell\ArchiveLabs\shell\1add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\Directory\shell\ArchiveLabs\shell\1add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\Directory\shell\ArchiveLabs\shell\2add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\Directory\shell\ArchiveLabs\shell\2add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\Directory\shell\ArchiveLabs\shell\2add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\Directory\shell\ArchiveLabs\shell\3addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\Directory\shell\ArchiveLabs\shell\3addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\Directory\shell\ArchiveLabs\shell\3addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.7z\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zip\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rar\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tar\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.gz\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tgz\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.xz\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.txz\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.bz2\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.tbz2\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.zst\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lz\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.lzma\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cab\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.iso\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.wim\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.arj\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.z\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.cpio\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.rpm\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{#AppName}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#AppExe},0"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs"; ValueType: string; ValueName: "SubCommands"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuOpen}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs\shell\1open"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs\shell\1open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractHere}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs\shell\2here"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs\shell\2here\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-here ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuExtractFolder}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs\shell\3folder"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs\shell\3folder\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --extract-folder ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuAdd}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs\shell\4add"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs\shell\4add\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:Menu7z}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs\shell\5add7z"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs\shell\5add7z\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-7z ""%1"""
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MUIVerb"; ValueData: "{cm:MenuZip}"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs\shell\6addzip"; ValueType: string; ValueName: "MultiSelectModel"; ValueData: "Player"
Root: HKA; Subkey: "Software\Classes\SystemFileAssociations\.deb\shell\ArchiveLabs\shell\6addzip\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#AppExe}"" --add-zip ""%1"""

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent runasoriginaluser
Filename: "ms-settings:defaultapps?registeredAppMachine={#AppName}"; Description: "{cm:DefaultApps}"; Flags: postinstall shellexec skipifsilent unchecked runasoriginaluser; MinVersion: 10.0

[Code]
{ Files the running app holds open cannot be replaced: stop it first. }
procedure StopApp();
var
  ResultCode: Integer;
begin
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/F /IM {#AppExe}', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
end;

{ A type whose default is still 1.0's one ProgID moves to its own, and so gets its icon. }
function WasOurs(const Ext: String): Boolean;
var
  ProgId: String;
begin
  Result := RegQueryStringValue(HKA, 'Software\Classes\' + Ext, '', ProgId) and (ProgId = 'ArchiveLabs.Archive');
end;
{ .NET Framework 4.8 or later is there: Release 528040 or more (Microsoft's documented test). }
function HasNet48(): Boolean;
var
  Release: Cardinal;
begin
  Result := RegQueryDWordValue(HKLM, 'SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full', 'Release', Release) and (Release >= 528040);
end;

{ WPF on Windows 7 draws with D3DCompiler_47.dll, which Windows 8 and later have built in and Windows 7 gets from KB4019990. }
function NeedsD3DCompiler(): Boolean;
begin
  Result := (GetWindowsVersion < $06020000) and not FileExists(ExpandConstant('{sys}\D3DCompiler_47.dll'));
end;

{ Runs one of Microsoft's installers quietly; '' when it worked, or the reason it didn't. 3010 and 1641: done, after a restart. }
function RunPrereq(const FileName, Program_, Params, Name: String; var NeedsRestart: Boolean): String;
var
  ResultCode: Integer;
begin
  Result := '';
  ExtractTemporaryFile(FileName);
  if not Exec(Program_, Params, '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
    ResultCode := -1;
  { wusa: 2359302 (0x240006) = already installed }
  if (ResultCode = 3010) or (ResultCode = 1641) then
    NeedsRestart := True
  else if (ResultCode <> 0) and (ResultCode <> 2359302) then
    Result := Name + ': ' + FmtMessage(CustomMessage('PrereqFailed'), [IntToStr(ResultCode)]);
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  Page: TOutputMarqueeProgressWizardPage;
begin
  StopApp();
  Result := '';
  if not NeedsD3DCompiler() and HasNet48() then
    exit;
  Page := CreateOutputMarqueeProgressPage(CustomMessage('PrereqTitle'), '');
  Page.Show;
  try
    Page.Animate;
    if NeedsD3DCompiler() then
    begin
      Page.SetText(CustomMessage('PrereqKb'), '');
      Result := RunPrereq('windows6.1-kb4019990-x64.msu', ExpandConstant('{sys}\wusa.exe'),
        '"' + ExpandConstant('{tmp}\windows6.1-kb4019990-x64.msu') + '" /quiet /norestart', 'KB4019990', NeedsRestart);
    end;
    if (Result = '') and not HasNet48() then
    begin
      Page.SetText(CustomMessage('PrereqNet'), '');
      Result := RunPrereq('ndp48-x86-x64-allos-enu.exe', ExpandConstant('{tmp}\ndp48-x86-x64-allos-enu.exe'),
        '/q /norestart', '.NET Framework 4.8', NeedsRestart);
    end;
  finally
    Page.Hide;
  end;
end;

function InitializeUninstall(): Boolean;
begin
  StopApp();
  Result := True;
end;
