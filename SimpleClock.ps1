#requires -Version 5.0
# Simple round analog clock. No features. Drag to move, right-click for menu.
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

$settingsPath = Join-Path $env:APPDATA 'SimpleClock\pos.txt'

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Simple Clock" Width="220" Height="220"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        Topmost="True" ShowInTaskbar="False" ResizeMode="NoResize"
        WindowStartupLocation="Manual" Left="100" Top="100">
  <Grid>
    <Grid.ContextMenu>
      <ContextMenu>
        <MenuItem x:Name="TopmostItem" Header="Always on top" IsCheckable="True" IsChecked="True"/>
        <Separator/>
        <MenuItem x:Name="CloseItem" Header="Close clock"/>
      </ContextMenu>
    </Grid.ContextMenu>
    <Ellipse Width="200" Height="200" HorizontalAlignment="Center" VerticalAlignment="Center">
      <Ellipse.Fill>
        <RadialGradientBrush>
          <GradientStop Color="#FFFFFFFF" Offset="0.0"/>
          <GradientStop Color="#FFF2F4F7" Offset="1.0"/>
        </RadialGradientBrush>
      </Ellipse.Fill>
      <Ellipse.Stroke>
        <SolidColorBrush Color="#FF2B2F36"/>
      </Ellipse.Stroke>
      <Ellipse.StrokeThickness>6</Ellipse.StrokeThickness>
      <Ellipse.Effect>
        <DropShadowEffect BlurRadius="18" ShadowDepth="3" Opacity="0.35" Color="#FF000000"/>
      </Ellipse.Effect>
    </Ellipse>
    <Canvas x:Name="Face" Width="200" Height="200" HorizontalAlignment="Center" VerticalAlignment="Center"/>
  </Grid>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$win = [Windows.Markup.XamlReader]::Load($reader)
$face = $win.FindName('Face')
$closeItem = $win.FindName('CloseItem')
$topmostItem = $win.FindName('TopmostItem')

$cx = 100.0; $cy = 100.0

function New-Line($x1,$y1,$x2,$y2,$thick,$colorHex,$capRound) {
  $ln = New-Object Windows.Shapes.Line
  $ln.X1 = $x1; $ln.Y1 = $y1; $ln.X2 = $x2; $ln.Y2 = $y2
  $ln.StrokeThickness = $thick
  $ln.Stroke = New-Object Windows.Media.SolidColorBrush ([Windows.Media.ColorConverter]::ConvertFromString($colorHex))
  if ($capRound) { $ln.StrokeStartLineCap = 'Round'; $ln.StrokeEndLineCap = 'Round' }
  return $ln
}

# numerals 1-12
$numFont = New-Object Windows.Media.FontFamily 'Segoe UI'
for ($n = 1; $n -le 12; $n++) {
  $ang = $n * 30 * [Math]::PI / 180.0
  $rad = 68.0
  $tb = New-Object Windows.Controls.TextBlock
  $tb.Text = "$n"
  $tb.FontFamily = $numFont
  $tb.FontSize = 17
  $tb.FontWeight = 'SemiBold'
  $tb.Foreground = New-Object Windows.Media.SolidColorBrush ([Windows.Media.ColorConverter]::ConvertFromString('#FF2B2F36'))
  $tb.Measure([Windows.Size]::new([double]::PositiveInfinity, [double]::PositiveInfinity))
  $w = $tb.DesiredSize.Width; $h = $tb.DesiredSize.Height
  $x = $cx + $rad * [Math]::Sin($ang)
  $y = $cy - $rad * [Math]::Cos($ang)
  [Windows.Controls.Canvas]::SetLeft($tb, $x - $w / 2)
  [Windows.Controls.Canvas]::SetTop($tb, $y - $h / 2)
  [void]$face.Children.Add($tb)
}

# tick marks
for ($i = 0; $i -lt 60; $i++) {
  $ang = $i * 6 * [Math]::PI / 180.0
  $outer = 92.0
  $isHour = ($i % 5 -eq 0)
  $len = if ($isHour) { 12.0 } else { 5.0 }
  $inner = $outer - $len
  $sin = [Math]::Sin($ang); $cos = [Math]::Cos($ang)
  $x1 = $cx + $inner * $sin; $y1 = $cy - $inner * $cos
  $x2 = $cx + $outer * $sin; $y2 = $cy - $outer * $cos
  $thick = if ($isHour) { 3.0 } else { 1.0 }
  $col = if ($isHour) { '#FF2B2F36' } else { '#FF9AA1AC' }
  [void]$face.Children.Add((New-Line $x1 $y1 $x2 $y2 $thick $col $false))
}

# hands (created once, rotated each tick)
$hour = New-Line $cx $cy $cx ($cy - 48) 6 '#FF2B2F36' $true
$min  = New-Line $cx $cy $cx ($cy - 72) 4 '#FF2B2F36' $true
$rotH = New-Object Windows.Media.RotateTransform 0, $cx, $cy
$rotM = New-Object Windows.Media.RotateTransform 0, $cx, $cy
$hour.RenderTransform = $rotH
$min.RenderTransform  = $rotM
[void]$face.Children.Add($hour)
[void]$face.Children.Add($min)

# center cap
$cap = New-Object Windows.Shapes.Ellipse
$cap.Width = 12; $cap.Height = 12
$cap.Fill = New-Object Windows.Media.SolidColorBrush ([Windows.Media.ColorConverter]::ConvertFromString('#FF2B2F36'))
[Windows.Controls.Canvas]::SetLeft($cap, $cx - 6)
[Windows.Controls.Canvas]::SetTop($cap, $cy - 6)
[void]$face.Children.Add($cap)

$timer = New-Object Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(200)
$timer.Add_Tick({
  $now = Get-Date
  $m = $now.Minute + $now.Second / 60.0
  $h = ($now.Hour % 12) + $m / 60.0
  $rotM.Angle = $m * 6.0
  $rotH.Angle = $h * 30.0
})
$timer.Start()

# drag to move anywhere
$win.Add_MouseLeftButtonDown({ try { $win.DragMove() } catch {} })

# restore saved position
if (Test-Path $settingsPath) {
  try {
    $parts = (Get-Content $settingsPath -Raw).Trim() -split ','
    if ($parts.Count -eq 2) { $win.Left = [double]$parts[0]; $win.Top = [double]$parts[1] }
  } catch {}
}

$topmostItem.Add_Click({ $win.Topmost = $topmostItem.IsChecked })
$closeItem.Add_Click({ $win.Close() })

# save position on close
$win.Add_Closing({
  try {
    $dir = Split-Path $settingsPath
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    "$($win.Left),$($win.Top)" | Set-Content -Path $settingsPath -Encoding ASCII
  } catch {}
})

[void]$win.ShowDialog()
