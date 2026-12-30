# Run after cargo build --locked --release -p screenhop-ui.
# Use a portable compiler so the runner's preinstalled Inno version doesn't affect the package.
$ErrorActionPreference = 'Stop'
$target = (Resolve-Path (Join-Path $PSScriptRoot '../target')).Path
$compiler = Join-Path $target 'inno-6.7.4'
$setup = Join-Path $target 'innosetup-6.7.4.exe'
$sha256 = 'a549929319f9120716677c685535ca4671e4b937b5fdc87e2585f32d8eb30e8c'
if (!(Test-Path -LiteralPath $setup)) {
    Invoke-WebRequest 'https://github.com/jrsoftware/issrc/releases/download/is-6_7_4/innosetup-6.7.4.exe' -OutFile $setup
}
if ((Get-FileHash -LiteralPath $setup -Algorithm SHA256).Hash -ne $sha256) {
    throw 'Inno Setup download failed checksum verification.'
}
$install = Start-Process -FilePath $setup -Wait -PassThru -WindowStyle Hidden -ArgumentList @(
    '/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', '/SP-', '/CURRENTUSER', '/PORTABLE=1',
    ('/DIR="{0}"' -f $compiler)
)
if ($install.ExitCode -ne 0) {
    throw "Portable Inno Setup failed with code $($install.ExitCode)."
}
& (Join-Path $compiler 'ISCC.exe') (Join-Path $PSScriptRoot 'screen-hop.iss')
if ($LASTEXITCODE -ne 0) { throw "ISCC failed with code $LASTEXITCODE." }
