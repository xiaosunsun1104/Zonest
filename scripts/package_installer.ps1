[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$PortableZip,
    [string]$ChecksumFile,
    [string]$MakeNsis = 'makensis.exe'
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$version = (Get-Content -LiteralPath (Join-Path $repo 'version.json') -Raw | ConvertFrom-Json).version
if ($version -notmatch '^([1-9][0-9]*\.[0-9]+\.[0-9]+)\.0$') {
    throw 'version.json must contain an A.B.C.0 release version.'
}
$productVersion = $Matches[1]
$zip = Get-Item -LiteralPath $PortableZip
if (!$ChecksumFile) { $ChecksumFile = [IO.Path]::ChangeExtension($zip.FullName, '.sha256') }
$checksum = (Get-Content -LiteralPath $ChecksumFile -Raw).Trim()
$hash = (Get-FileHash -LiteralPath $zip.FullName -Algorithm SHA256).Hash
if ($checksum -ine "$hash  $($zip.Name)") {
    throw 'The portable archive does not match its SHA-256 checksum.'
}
$compiler = (Get-Command $MakeNsis -CommandType Application).Source
$compilerLicense = Join-Path (Split-Path -Parent $compiler) 'COPYING'

$archive = [IO.Compression.ZipFile]::OpenRead($zip.FullName)
try {
    foreach ($entry in $archive.Entries) {
        $path = $entry.FullName.Replace('\','/')
        if ($path -cnotmatch '^Zonest/' -or $path -match '(^|/)\.\.?(/|$)|[:"$*?<>|\x00-\x1f]' -or
            $path -match '^Zonest/(data|data\.debug)(/|$)|^Zonest/Uninstall\.exe$') {
            throw "Unexpected portable archive entry: $path"
        }
    }
} finally {
    $archive.Dispose()
}

$tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\')
$stage = [IO.Path]::GetFullPath((Join-Path $tempRoot ('zonest-installer-' + [guid]::NewGuid().ToString('N'))))
if (!$stage.StartsWith($tempRoot + '\',[StringComparison]::OrdinalIgnoreCase)) {
    throw 'Invalid installer staging directory.'
}
New-Item -ItemType Directory -Path $stage | Out-Null
try {
    Expand-Archive -LiteralPath $zip.FullName -DestinationPath $stage
    $payload = Join-Path $stage 'Zonest'
    $exe = Get-Item -LiteralPath (Join-Path $payload 'Zonest.exe')
    if ($exe.VersionInfo.FileVersion -ne $version -or $exe.VersionInfo.OriginalFilename -cne 'Zonest.exe' -or
        !(Test-Path -LiteralPath (Join-Path $payload 'Zonest.Runtime\Zonest.Runtime.manifest'))) {
        throw 'The portable input is not a complete Zonest build of the requested version.'
    }
    Copy-Item -LiteralPath $compilerLicense -Destination (Join-Path $payload 'licenses\NSIS-COPYING.txt')

    # Uninstall only files shipped in the package and remove empty directories.
    $uninstallLines = @(
        Get-ChildItem -LiteralPath $payload -File -Force -Recurse | Sort-Object FullName | ForEach-Object {
            'Delete "$INSTDIR\' + $_.FullName.Substring($payload.Length + 1) + '"'
        }
        Get-ChildItem -LiteralPath $payload -Directory -Force -Recurse | Sort-Object {$_.FullName.Length} -Descending | ForEach-Object {
            'RMDir "$INSTDIR\' + $_.FullName.Substring($payload.Length + 1) + '"'
        }
    )
    $uninstallList = Join-Path $stage 'uninstall.nsh'
    [IO.File]::WriteAllLines($uninstallList, $uninstallLines, [Text.UTF8Encoding]::new($true))

    $name = "Zonest-$productVersion-Setup-x64.exe"
    $stagedInstaller = Join-Path $stage $name
    $icon = Join-Path $repo 'assets\icon\icon.ico'
    & $compiler /INPUTCHARSET UTF8 "/DAppVersion=$productVersion" "/DWindowsVersion=$version" `
        "/DPayloadDir=$payload" "/DInstallerOutput=$stagedInstaller" "/DAppIcon=$icon" `
        "/DUninstallList=$uninstallList" (Join-Path $repo 'packaging\Zonest.nsi')
    if ($LASTEXITCODE -ne 0) { throw "NSIS compilation failed with exit code $LASTEXITCODE." }

    $installer = Join-Path $zip.DirectoryName $name
    Copy-Item -LiteralPath $stagedInstaller -Destination $installer
    $installerHash = (Get-FileHash -LiteralPath $installer -Algorithm SHA256).Hash
    "$installerHash  $name" | Set-Content -LiteralPath ([IO.Path]::ChangeExtension($installer, '.sha256')) -Encoding ascii
    Write-Output $installer
} finally {
    Remove-Item -LiteralPath $stage -Recurse -Force
}
