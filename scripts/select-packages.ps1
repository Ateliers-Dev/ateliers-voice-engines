param([Parameter(Mandatory)][string]$Tag)
$ErrorActionPreference = 'Stop'
if ($Tag -cnotmatch '^v(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)(-[0-9A-Za-z-]+(\.[0-9A-Za-z-]+)*)?$') {
    throw 'タグは v<版> 形式で指定してください。'
}
$version = $Tag.Substring(1)
$base = 'Ateliers.Voice.Engines'
$projects = @(foreach ($id in $base, "$base.VoicevoxTools", "$base.VoicePeakTools") {
    $path = "src/$id/$id.csproj"
    $xml = [xml](Get-Content "$PSScriptRoot/../$path" -Raw)
    if ($xml.Project.PropertyGroup.Version -ccontains $version) { $path }
})
if (!$projects.Count) { throw "版が $version のプロジェクトがありません。" }
ConvertTo-Json -InputObject $projects -Compress
