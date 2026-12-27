# Builds publish\ArchiveLabs-v<version>-setup.exe: runs the checks, builds the app (.NET Framework 4.8), then runs Inno Setup.
# Setup carries Microsoft's installers for what Windows 7 may lack, kept in packaging\prereqs (not in git):
#   ndp48-x86-x64-allos-enu.exe       .NET Framework 4.8 offline, download.visualstudio.microsoft.com
#   windows6.1-kb4019990-x64.msu      D3DCompiler_47 for Windows 7 x64, catalog.update.microsoft.com
#
#   packaging\build-release.ps1
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
# Signs with the studio's certificate; a checkout without the tools folder beside it builds unsigned.
$sign = "$(Split-Path $root)\tools\sign.ps1"; if (Test-Path $sign) { . $sign } else { $innoSign = @(); function Set-Signature { } }
$version = ([xml](Get-Content "$root\src\ArchiveLabs\ArchiveLabs.csproj")).Project.PropertyGroup.Version | Where-Object { $_ } | Select-Object -First 1
if (-not $version) { throw 'No <Version> in ArchiveLabs.csproj' }
"Archive Labs $version"

dotnet run --project "$root\tests\ArchiveLabs.Check" | Select-Object -Last 1
if ($LASTEXITCODE -ne 0) { throw 'the checks failed: nothing is built from a failing tree' }

$stage = "$root\publish\stage"
Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue
foreach ($f in 'ndp48-x86-x64-allos-enu.exe', 'windows6.1-kb4019990-x64.msu') {
    $sig = Get-AuthenticodeSignature "$PSScriptRoot\prereqs\$f"
    if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notlike 'CN=Microsoft Corporation*') { throw "packaging\prereqs\$f missing or not signed by Microsoft" }
}
dotnet publish "$root\src\ArchiveLabs" -c Release -o $stage -p:DebugType=none --nologo -v quiet
if ($LASTEXITCODE -ne 0) { throw 'publish failed' }
if (-not (Test-Path "$stage\7-Zip\7z.exe")) { throw '7-Zip missing from the publish folder' }
# the archive icons Explorer shows (ArchiveLabs.<type>\DefaultIcon), drawn by the app's own code
dotnet run --project "$root\tests\ArchiveLabs.Check" -- --icons "$stage\Icons"
if ($LASTEXITCODE -ne 0 -or -not (Test-Path "$stage\Icons\7z.ico")) { throw 'the archive icons were not made' }

$iscc = @("$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe", "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe", "$env:ProgramFiles\Inno Setup 6\ISCC.exe") |
    Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $iscc) { throw 'ISCC.exe not found - install Inno Setup 6' }
Set-Signature "$stage\ArchiveLabs.exe"
& $iscc /Q @innoSign "/DAppVersion=$version" "$PSScriptRoot\ArchiveLabs.iss"
if ($LASTEXITCODE -ne 0) { throw 'Inno Setup failed' }

$exe = "$root\publish\ArchiveLabs-v$version-setup.exe"
"$exe  $([math]::Round((Get-Item $exe).Length / 1MB, 1)) MB  sha256 $((Get-FileHash $exe -Algorithm SHA256).Hash)"
