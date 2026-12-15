param([string]$Directory = 'packages', [switch]$NugetOrgOnly)
$ErrorActionPreference = 'Stop'
$packages = @(Get-ChildItem "$Directory/*.nupkg")
if (!$packages.Count) { throw 'パッケージがありません。' }
$work = New-Item -ItemType Directory -Path (Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid()))
$config = [xml](Get-Content "$PSScriptRoot/../NuGet.Config" -Raw)
if ($NugetOrgOnly) {
    $sources = $config.configuration.packageSources
    $null = $sources.RemoveChild($sources.SelectSingleNode("add[@key='ateliers']"))
    $null = $config.configuration.RemoveChild($config.configuration.packageSourceMapping)
}
foreach ($package in $packages) {
    $zip = [IO.Compression.ZipFile]::OpenRead($package.FullName)
    try {
        $entry = $zip.Entries | Where-Object Name -like '*.nuspec'
        $reader = [IO.StreamReader]::new($entry.Open())
        $meta = ([xml]$reader.ReadToEnd()).package.metadata
        $reader.Dispose()
        if (!$zip.GetEntry('README.md') -or $meta.repository.url -ne 'https://github.com/Ateliers-Dev/ateliers-voice-engines' -or $meta.projectUrl -ne $meta.repository.url) {
            throw "パッケージ情報に誤りがあります: $package"
        }
    } finally { $zip.Dispose() }
    $id = $meta.id
    $version = $meta.version
    $consumer = Join-Path $work "Consumer.$id.csproj"
    "<Project Sdk='Microsoft.NET.Sdk'><PropertyGroup><TargetFramework>net10.0</TargetFramework></PropertyGroup><ItemGroup><PackageReference Include='$id' Version='[$version]' /></ItemGroup></Project>" | Set-Content $consumer
    $config.Save("$work/NuGet.Config")
    dotnet nuget add source $package.DirectoryName --name local --configfile "$work/NuGet.Config"
    if ($LASTEXITCODE) { throw 'ローカルソースを登録できません。' }
    $local = [xml](Get-Content "$work/NuGet.Config" -Raw)
    if (!$NugetOrgOnly) {
        $mapping = $local.CreateElement('packageSource')
        $mapping.SetAttribute('key','local')
        foreach ($file in $packages) {
            $pattern = $local.CreateElement('package')
            $pattern.SetAttribute('pattern',($file.Name -replace '\.\d+\.\d+\.\d+.*$',''))
            $null = $mapping.AppendChild($pattern)
        }
        $null = $local.configuration.packageSourceMapping.AppendChild($mapping)
        $local.Save("$work/NuGet.Config")
    }
    dotnet restore -m:1 $consumer --configfile "$work/NuGet.Config" --packages "$work/cache" --force --no-http-cache
    if ($LASTEXITCODE) { throw "復元失敗: $id" }
    dotnet build -m:1 $consumer --no-restore -c Release
    if ($LASTEXITCODE) { throw "ビルド失敗: $id" }
}
