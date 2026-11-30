$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)

$source = Get-Content -Raw (Join-Path $PSScriptRoot 'WinGui.cs')
$hash = [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($source))).Replace('-', '').Substring(0, 12)
$dll = Join-Path $PSScriptRoot "WinGui-$hash.dll"
if (-not (Test-Path $dll)) {
  $wpf = Join-Path ([Runtime.InteropServices.RuntimeEnvironment]::GetRuntimeDirectory()) 'WPF'
  Add-Type -TypeDefinition $source -OutputAssembly $dll -OutputType Library -ReferencedAssemblies @(
    'System.Drawing', 'System.Windows.Forms', 'System.Core',
    (Join-Path $wpf 'UIAutomationClient.dll'), (Join-Path $wpf 'UIAutomationTypes.dll'), (Join-Path $wpf 'WindowsBase.dll')
  )
}
Add-Type -Path $dll
[WinGui.Cli]::Dir = $PSScriptRoot

function Wait-WinRT($operation, [Type]$type) {
  $asTask = [WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
    $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
  } | Select-Object -First 1
  $task = $asTask.MakeGenericMethod($type).Invoke($null, @($operation))
  $task.Wait()
  $task.Result
}

function Invoke-Ocr([string[]]$rest) {
  Add-Type -AssemblyName System.Runtime.WindowsRuntime
  $null = [Windows.Storage.StorageFile, Windows.Storage, ContentType = WindowsRuntime]
  $null = [Windows.Graphics.Imaging.BitmapDecoder, Windows.Graphics, ContentType = WindowsRuntime]
  $null = [Windows.Media.Ocr.OcrEngine, Windows.Foundation, ContentType = WindowsRuntime]
  $opts = [WinGui.Opts]::Parse($rest)
  $region = [WinGui.Cli]::Region($opts)
  $scale = [Math]::Min(2.0, [Windows.Media.Ocr.OcrEngine]::MaxImageDimension / [Math]::Max($region.Width, $region.Height))
  $path = [WinGui.Cli]::SaveRegion($region, (Join-Path $PSScriptRoot 'ocr.png'), $scale)
  $file = Wait-WinRT ([Windows.Storage.StorageFile]::GetFileFromPathAsync($path)) ([Windows.Storage.StorageFile])
  $stream = Wait-WinRT ($file.OpenAsync([Windows.Storage.FileAccessMode]::Read)) ([Windows.Storage.Streams.IRandomAccessStream])
  try {
    $decoder = Wait-WinRT ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($stream)) ([Windows.Graphics.Imaging.BitmapDecoder])
    $bitmap = Wait-WinRT ($decoder.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
    $engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
    if (-not $engine) { throw 'no OCR language installed' }
    $result = Wait-WinRT ($engine.RecognizeAsync($bitmap)) ([Windows.Media.Ocr.OcrResult])
  } finally { $stream.Dispose() }
  $find = $opts.Get('find', $null)
  "ocr region $($region.Left),$($region.Top),$($region.Right),$($region.Bottom) (centerX,centerY (w x h) text):"
  foreach ($line in $result.Lines) {
    if ($find -and $line.Text -notlike "*$find*") { continue }
    $words = $line.Words | ForEach-Object BoundingRect
    $x0 = ($words | Measure-Object X -Minimum).Minimum
    $y0 = ($words | Measure-Object Y -Minimum).Minimum
    $x1 = ($words | ForEach-Object { $_.X + $_.Width } | Measure-Object -Maximum).Maximum
    $y1 = ($words | ForEach-Object { $_.Y + $_.Height } | Measure-Object -Maximum).Maximum
    $cx = [int]($region.Left + ($x0 + $x1) / 2 / $scale)
    $cy = [int]($region.Top + ($y0 + $y1) / 2 / $scale)
    '{0},{1} ({2}x{3}) {4}' -f $cx, $cy, [int](($x1 - $x0) / $scale), [int](($y1 - $y0) / $scale), $line.Text
  }
}

$limit = 15000
try {
  if ($args.Count -gt 0 -and $args[0] -eq 'ocr') {
    $out = (Invoke-Ocr ([string[]]($args | Select-Object -Skip 1))) -join "`n"
  } else {
    $out = [WinGui.Cli]::Run([string[]]$args)
  }
  if ($out.Length -gt $limit) {
    $full = Join-Path $PSScriptRoot 'last-output.txt'
    [IO.File]::WriteAllText($full, $out)
    $out = $out.Substring(0, $limit) + "`n… output cut at $limit chars; full text in $full"
  }
  [Console]::Out.Write($out)
} catch {
  $e = $_.Exception
  while ($e.InnerException -and ($e -is [Management.Automation.MethodInvocationException] -or $e -is [Reflection.TargetInvocationException])) { $e = $e.InnerException }
  [Console]::Error.WriteLine("error: " + $e.Message)
  exit 1
}
