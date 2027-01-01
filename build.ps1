$ErrorActionPreference = "Stop"
$framework = Join-Path $env:WINDIR "Microsoft.NET\Framework64\v4.0.30319"
$wpf = Join-Path $framework "WPF"
& "$framework\csc.exe" /nologo /target:winexe /optimize+ "/out:$PSScriptRoot\SilkLaunch.exe" "/r:$wpf\WindowsBase.dll" "/r:$wpf\PresentationCore.dll" "/r:$wpf\PresentationFramework.dll" "/r:$framework\System.Xaml.dll" "$PSScriptRoot\SilkLaunch.cs"
if ($LASTEXITCODE -ne 0) { throw "C# build failed" }
