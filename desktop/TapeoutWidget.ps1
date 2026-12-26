# Tapeout desktop widget for Windows. Plain WPF, no installs. With a sync code it reads your lesson days from api.github.com, and nothing else.
# The streak is saved in %LOCALAPPDATA%\TapeoutWidget\state.json. Right-click the widget for its menu.
param([switch]$Test)
$ErrorActionPreference = 'Stop'
$App = 'https://vedantsakre22-netizen.github.io/tapeout/'
$Dir = if ($Test) { Join-Path ([IO.Path]::GetTempPath()) 'TapeoutWidgetTest' } else { Join-Path $env:LOCALAPPDATA 'TapeoutWidget' }
$StateFile = Join-Path $Dir 'state.json'
$Questions = ConvertFrom-Json @'
[
["Why is CMOS so widely used? Where does it still burn power?","One network is off in steady state, so little static current; Full rail-to-rail swing and good noise margin; Dynamic switching power; Short-circuit and leakage power."],
["If latches allow time borrowing, why are most designs still flop based?","Flops make analysis and test simple; Borrowing links stages together; Transparency creates hold races; Latches are used in specific places."],
["What checks must be clean before tapeout?","STA across all modes and corners, with SI; DRC, LVS, ERC, antenna; IR drop and EM; LEC, and gate-level simulation; Waivers documented."],
["You need a fast 32-bit adder. What are your options and how do you choose?","Ripple is small and slow, linear delay; Prefix or lookahead has log N delay; Trade-off of speed against area and wiring; Synthesis picks from constraints; pipeline if needed."],
["How do you transfer a multi-bit bus between two asynchronous clock domains?","Per-bit synchronizers lose coherency; Gray code for counters stepping by one; Stable data with a synchronized enable or handshake; Async FIFO for streams."],
["What is latch-up and how is it prevented?","Parasitic PNP and NPN form a thyristor; Self-sustaining current from VDD to VSS; Triggered by noise, overshoot or ESD; Taps, guard rings and spacing; SOI removes the path."],
["What is clock skew? Is it always bad?","Difference in clock arrival between two flops; Late capture helps setup and hurts hold; Useful skew borrows time on purpose; Skew is not jitter."],
["How is logic equivalence checking different from simulation?","Formal proof over all inputs, no vectors; Maps and compares points between golden and revised; Run after each netlist change; Does not prove the RTL is correct; Does not check timing."],
["Why do you want to work in ASIC design, and what area interests you most?","A specific reason or story; A named area and why it interests you; Realistic view of the work; Link to this programme or team."],
["Explain OCV, AOCV, POCV and CPPR.","OCV: flat early and late derates; AOCV: depends on depth and distance; POCV: mean and sigma per cell, statistical; CPPR: removes pessimism on the common clock path."],
["What are DRC and LVS? Can a design pass one and fail the other?","DRC: geometry and manufacturability; LVS: layout matches the netlist; Independent: either can fail alone; Example of a short or an open; Both needed, plus antenna and ERC."],
["How do you detect signed overflow in an adder, and what can the hardware do about it?","Same-sign inputs, opposite-sign result; Carry-in to MSB XOR carry-out of MSB; Carry-out alone is unsigned overflow; A response: extend, saturate, flag or wrap."],
["How do you pass a single-cycle pulse from a fast clock domain to a slow one?","A simple synchronizer can miss the pulse; Toggle, synchronize, detect the edge; Or stretch the pulse, or use request/acknowledge; Minimum spacing between pulses."],
["What is the difference between stuck-at and transition fault testing?","Stuck-at: fixed value, speed does not matter; Transition: too slow, needs two vectors at speed; Launch-off-shift or launch-off-capture; Both are needed."],
["What are WNS and TNS, and how do you use them together?","WNS is the single worst path and limits frequency; TNS sums all failing endpoints; Big WNS, small TNS: a few specific paths; Small WNS, big TNS: a design-wide issue."],
["What cells and steps are needed to power gate a block?","Switches, isolation, retention, always-on cells; Isolate before power off, release after power is stable; Staged wake-up limits rush current; Break-even time; Described in UPF."],
["Tell me about a chip or RTL project you worked on. What was the hardest problem?","Clear goal in one or two sentences; Your own role; Real numbers; One hard problem with cause and fix; Result and what you would improve."],
["What is MMMC and why do we need it?","Several modes and several corners together; View = delay corner + constraint mode; A fix in one view may break another; Optimize with dominant views, sign off with all."],
["What is the difference between global and detailed routing?","Global: coarse regions and capacity; Detailed: exact tracks and vias, DRC-clean; Global gives the congestion map; Extraction and timing follow."],
["What is the difference between a latch and a flip-flop, and why do most ASICs use flops?","Level-sensitive versus edge-triggered; Flops make timing and test simpler; Latches are smaller and allow time borrowing; One real use of latches, such as clock gating."],
["What is metastability and how do you deal with it?","Input changes inside the setup-hold window; Resolves randomly in time and value; Cannot be eliminated, only made rare; Synchronizer gives time; MTBF is exponential in it."],
["Explain scan-based testing.","Mux in front of each flop, linked in chains; Shift in, capture, shift out; ATPG creates the patterns; Makes internal state controllable and observable; Cost in area and timing."],
["Explain setup and hold time. Why does hold not depend on the clock period?","Setup: stable before the edge; Hold: stable after the edge; Setup spans one clock period; Hold compares events at the same edge; A slower clock fixes setup, not hold."],
["Explain clock gating. Why is a latch used in the ICG cell?","Saves dynamic power in flops and clock buffers; AND alone can glitch; The latch holds enable stable while clock is high; Inferred from RTL enables; Test enable for scan."],
["How is Tcl used in an ASIC flow? Give an example of something you would automate.","EDA tools are driven by Tcl; SDC is Tcl-based; One concrete automation example; Repeatable and less error-prone."],
["What are PVT corners and which ones do you check for setup and hold?","Process, voltage and temperature; Setup: slow process, low voltage; Hold: fast process, high voltage; Temperature inversion at low voltage; RC corners are combined with PVT."],
["What are the goals of CTS and how do you judge a clock tree?","Low skew, low latency, sharp edges; Power and number of buffers; Local skew matters more than global; NDR and clock-specific cells; Judge by timing after CTS."],
["How would you build a full adder, and how does it relate to muxes and XORs?","Sum = a ^ b ^ cin; Carry = ab + cin(a ^ b), the majority function; Two half adders plus an OR; Carry as a mux selected by a ^ b."],
["How do you constrain a purely combinational block that has no clock?","set_max_delay from inputs to outputs; Or a virtual clock with input and output delays; Period minus both delays is the time left; Also give drive and load."],
["How does static timing analysis compute slack, and why is it so fast?","Graph of gates in topological order; Forward pass: latest arrival; Backward pass: earliest required; Linear time, no vectors; Pessimism from false paths."],
["Your block must run at 1 GHz but the critical path takes 1.8 ns. What can you do in RTL?","Confirm the path is real; Pipeline and balance stages; Keep control aligned with data; Feedback loops need restructuring; State the cost in latency, area or power."],
["What does logic synthesis do, and what do you check afterwards?","Translate, map, optimize; Inputs are RTL, libraries and SDC; Check log warnings such as latches; Check timing, area, power and unconstrained paths; Run equivalence checking."],
["How would you count failing paths and find the worst slack from a list of slacks in Tcl?","foreach loop over the list; Counter with incr; Compare and keep the minimum; lsort -real as an alternative; Think about an empty list."],
["What are input delay and output delay? How would you choose values for a block?","Input delay: time already used before the port; Output delay: time needed after the port; Values come from the neighbour or an agreed budget; Max for setup, min for hold."],
["What is IR drop and how do you reduce it?","Voltage lost in the resistance of the grid; Static versus dynamic; Slows cells and can fail timing; Stripes, vias, decaps, spreading cells; Mention EM as a related check."],
["What is in a Liberty (.lib) file, and why are there several for one library?","Function, pins and pin capacitance; Delay and slew tables indexed by input slew and output load; Setup and hold values, power and area; One file per PVT corner."],
["When do you need create_generated_clock, and what goes wrong without it?","For dividers, multipliers and clock muxes; It keeps the relationship to the master; Source latency is inherited; Missing it leaves paths unconstrained or wrongly timed."],
["How would you construct a clock tree with near-zero skew?","H-tree for symmetric top levels; Top-down or bottom-up topology; Tapping points balanced using a delay model; Buffers for slew and latency; Bounded or useful skew in practice."],
["What makes RTL code synthesizable, and what does not?","Combinational and clocked always blocks and assigns are fine; Delays and system tasks are testbench only; Initial blocks do not set ASIC flops; use reset; Loops must have a fixed bound."],
["What are recovery and removal times?","They concern the release of an async reset; Recovery is before the edge, like setup; Removal is after the edge, like hold; Reset synchronizer per clock domain."],
["In Tcl, what is the difference between double quotes and curly braces?","Both group words into one argument; Quotes substitute variables and commands; Braces do not substitute; Used for loop bodies, procs and expr."],
["What are the essential constraints in an SDC file for a simple block?","create_clock and generated clocks; Uncertainty and latency; Input and output delays, load and driving cell; Exceptions only when justified; Check for unconstrained paths."],
["What are well taps, decaps and tie cells for?","Taps bias the wells and prevent latch-up; Decaps reduce dynamic IR drop; Tie cells protect gate inputs held constant; Taps go before placement."]
]
'@

# ---- Streak: the same rule as the app. A missed day uses a freeze. Start with 1, earn 1 every 7 days, hold 2.
function Get-DayNumber([datetime]$d) { [int][math]::Floor(($d.Date - [datetime]'1970-01-01').TotalDays) }
function Get-Run($log, [int]$today) {
  $n = 0; $ice = 1; $frozen = @{}
  if ($log.Count) {
    $first = [math]::Max([int]($log.Keys | Measure-Object -Minimum).Minimum, $today - 1500)
    for ($day = $first; $day -le $today; $day++) {
      if ($log.ContainsKey($day)) { $n++; if ($n % 7 -eq 0) { $ice = [math]::Min(2, $ice + 1) } }
      elseif ($day -lt $today) { if ($n -and $ice) { $ice--; $frozen[$day] = $true } else { $n = 0 } }
    }
  }
  @{ N = $n; Ice = $ice; Frozen = $frozen; Done = $log.ContainsKey($today) }
}
function Test-Code($c) { "$c" -cmatch '^[0-9a-f]{20,40}$' }
# The finished days in the progress file that the app keeps in your gist
function Read-Cloud([string]$text) {
  $file = (ConvertFrom-Json $text).files.'tapeout-progress.json'
  if (-not $file -or $file.truncated) { throw 'No Tapeout progress there' }
  $data = (ConvertFrom-Json $file.content).data; $log = @{}; $limit = (Get-DayNumber (Get-Date)) + 1
  if ($data.D) { foreach ($p in $data.D.PSObject.Properties) {
    if ($p.Name -match '^\d{4}-\d{2}-\d{2}$' -and $p.Value.k) { $d = Get-DayNumber ([datetime]::ParseExact($p.Name, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)); if ($d -le $limit) { $log[$d] = $true } }
  } }
  $log
}
function Read-State {
  $s = @{ Log = @{}; Left = $null; Top = $null; Code = $null }
  if (Test-Path -LiteralPath $StateFile) {
    try {
      $j = Get-Content -LiteralPath $StateFile -Raw | ConvertFrom-Json
      foreach ($d in @($j.log)) { if ($null -ne $d) { $s.Log[[int]$d] = $true } }
      if ($null -ne $j.left -and $null -ne $j.top) { $s.Left = [double]$j.left; $s.Top = [double]$j.top }
      if (Test-Code $j.code) { $s.Code = [string]$j.code }
    } catch { Copy-Item -LiteralPath $StateFile -Destination "$StateFile.unreadable" -Force; $s = @{ Log = @{}; Left = $null; Top = $null; Code = $null } }
  }
  $s
}
function Save-State($s) {
  New-Item -ItemType Directory -Force -Path $Dir | Out-Null
  $json = ConvertTo-Json @{ log = @($s.Log.Keys | Sort-Object); left = $s.Left; top = $s.Top; code = $s.Code }
  [IO.File]::WriteAllText("$StateFile.new", $json)
  Move-Item -LiteralPath "$StateFile.new" -Destination $StateFile -Force
}

if ($Test) {
  $t = 20000; $bad = 0
  function Check($name, $got, $want) { if ("$got" -ne "$want") { $script:bad++; "FAIL $name : got $got, want $want" } else { "ok   $name" } }
  function Log($days) { $h = @{}; foreach ($d in $days) { $h[[int]$d] = $true }; $h }
  Check 'empty' (Get-Run @{} $t).N 0
  Check 'today only' (Get-Run (Log $t) $t).N 1
  Check 'yesterday, today still open' (Get-Run (Log ($t - 1)) $t).N 1
  Check 'one missed day is frozen' (Get-Run (Log ($t - 2), $t) $t).N 2
  Check 'two missed days break it' (Get-Run (Log ($t - 3), $t) $t).N 1
  Check 'seven days earn a freeze' (Get-Run (Log (($t - 6)..$t)) $t).Ice 2
  Check 'day number' (Get-DayNumber ([datetime]'2026-12-26 23:59')) 20813
  Check 'questions' $Questions.Count 43
  if (Test-Path $Dir) { Remove-Item -LiteralPath $StateFile -ErrorAction SilentlyContinue }
  Save-State @{ Log = (Log 5, 6); Left = 10.5; Top = 20 }; $r = Read-State
  Check 'saved and read back' "$(($r.Log.Keys | Sort-Object) -join ',') $($r.Left) $($r.Top)" '5,6 10.5 20'
  Save-State @{ Log = (Log 7); Left = $null; Top = $null }; Check 'one day' ((Read-State).Log.Keys -join ',') '7'
  Save-State @{ Log = @{}; Left = $null; Top = $null }; Check 'no day' (Read-State).Log.Count 0
  [IO.File]::WriteAllText($StateFile, '{broken'); Check 'unreadable file' (Read-State).Log.Count 0
  Save-State @{ Log = @{}; Left = $null; Top = $null; Code = 'abcdef0123456789abcdef0123456789' }; Check 'sync code kept' (Read-State).Code 'abcdef0123456789abcdef0123456789'
  Check 'a token is no code' (Test-Code 'github_pat_abcdefabcdefabcdefabcdef') 'False'
  $inner = '{"app":"tapeout","v":1,"data":{"L":{},"D":{"2026-12-25":{"x":30,"k":1},"2026-12-24":{"x":5},"2199-01-01":{"x":5,"k":1},"junk":{"k":1}}}}'
  $c = Read-Cloud (ConvertTo-Json @{ files = @{ 'tapeout-progress.json' = @{ content = $inner; truncated = $false } } } -Depth 5)
  Check 'finished days from the app' ($c.Keys -join ',') 20812
  $threw = $false; try { [void](Read-Cloud '{"files":{}}') } catch { $threw = $true }; Check 'another gist is refused' $threw 'True'
  exit $bad
}

# ---- One widget at a time
$mutex = New-Object Threading.Mutex($false, 'Local\TapeoutWidget')
try { if (-not $mutex.WaitOne(0)) { exit } } catch [Threading.AbandonedMutexException] { }

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
# Owned by the desktop, so it stays there with "Show desktop" and lies under your other windows.
Add-Type -Namespace Tapeout -Name Native -MemberDefinition @'
[DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindow(string c, string n);
[DllImport("user32.dll", EntryPoint = "SetWindowLongPtrW")] public static extern IntPtr SetOwner64(IntPtr h, int i, IntPtr v);
[DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int w, int hh, uint f);
'@

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
  Title="Tapeout" Width="340" SizeToContent="Height" WindowStyle="None" AllowsTransparency="True" Background="Transparent"
  ResizeMode="NoResize" ShowInTaskbar="False" ShowActivated="False" FontFamily="Segoe UI Variable Text, Segoe UI" UseLayoutRounding="True">
  <Window.Resources>
    <Style TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/><Setter Property="FontSize" Value="14"/><Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
        <Border x:Name="b" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="10" Padding="{TemplateBinding Padding}">
          <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Opacity" Value="0.88"/></Trigger>
          <Trigger Property="IsPressed" Value="True"><Setter TargetName="b" Property="Opacity" Value="0.7"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="#F3F1EA"/><Setter TargetName="b" Property="BorderThickness" Value="2"/></Trigger>
        </ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
    </Style>
  </Window.Resources>
  <Border x:Name="Card" CornerRadius="22" Background="#0F2B28" Padding="20">
    <StackPanel>
      <DockPanel>
        <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Top">
          <Button x:Name="Open" Height="40" MinWidth="76" Padding="14,0" Background="#D9B67C" Foreground="#0B2422"/>
          <Button x:Name="Tick" Height="40" Width="40" Margin="8,0,0,0" BorderBrush="#D9B67C" BorderThickness="2">
            <Path x:Name="Check" Data="M 2,9 L 7,14 L 17,3" StrokeThickness="3" Stroke="#0B2422" Width="19" Height="17"/></Button>
        </StackPanel>
        <StackPanel>
          <TextBlock Text="Lesson streak" Foreground="#CCF3F1EA" FontSize="14"/>
          <TextBlock x:Name="Count" Foreground="#F3F1EA" FontSize="32" FontWeight="Bold"/>
        </StackPanel>
      </DockPanel>
      <TextBlock x:Name="Status" FontSize="14" FontWeight="SemiBold"/>
      <Canvas x:Name="Trace" Width="300" Height="62" Margin="0,14,0,0"/>
      <TextBlock Text="Interview question of the day" Foreground="#CCF3F1EA" FontSize="13" Margin="0,16,0,4"/>
      <TextBlock x:Name="Question" Foreground="#F3F1EA" FontSize="16" FontWeight="SemiBold" TextWrapping="Wrap"/>
      <StackPanel x:Name="Answer" Margin="0,8,0,0" Visibility="Collapsed"/>
      <DockPanel Margin="0,14,0,0">
        <Path DockPanel.Dock="Right" VerticalAlignment="Center" Stroke="#D9B67C" StrokeThickness="2.6" Width="28" Height="28"
          Data="M 0,1.4 L 28,1.4 M 0,6.7 L 9.5,6.7 L 11.6,8.8 L 11.6,28 M 28,6.7 L 18.5,6.7 L 16.4,8.8 L 16.4,28"/>
        <Button x:Name="Show" Height="34" Padding="12,0" HorizontalAlignment="Left" Background="Transparent" BorderBrush="#4DF3F1EA" BorderThickness="1" Foreground="#F3F1EA"/>
      </DockPanel>
    </StackPanel>
  </Border>
</Window>
'@
$win = [Windows.Markup.XamlReader]::Load((New-Object Xml.XmlNodeReader $xaml))
$ui = @{}; foreach ($n in 'Card', 'Open', 'Tick', 'Check', 'Count', 'Status', 'Trace', 'Question', 'Answer', 'Show') { $ui[$n] = $win.FindName($n) }
$brush = New-Object Windows.Media.BrushConverter
function Brush($c) { $brush.ConvertFromString($c) }
$script:state = Read-State
$script:open = $false
$script:drawn = ''

function Add-Shape($shape, $x, $y) { [Windows.Controls.Canvas]::SetLeft($shape, $x); [Windows.Controls.Canvas]::SetTop($shape, $y); [void]$ui.Trace.Children.Add($shape) }
function Draw {
  $now = Get-Date; $today = Get-DayNumber $now; $log = $script:state.Log; $r = Get-Run $log $today; $late = $now.Hour -ge 20
  $script:drawn = "$today $late"
  $ui.Count.Text = if ($r.N -eq 1) { '1 day' } else { "$($r.N) days" }
  $ui.Status.Text = if ($r.Done) { 'Done today' } elseif ($late) { if ($r.N) { 'Streak ends tonight' } else { 'Lesson due now' } } else { 'Lesson waiting' }
  $ui.Status.Foreground = Brush $(if ($r.Done -or $late) { '#D9B67C' } else { '#F3F1EA' })
  $ui.Open.Content = if ($r.Done) { 'Open' } else { 'Start' }
  $ui.Tick.Background = Brush $(if ($r.Done) { '#D9B67C' } else { '#091F1D' })
  $ui.Check.Visibility = if ($r.Done) { 'Visible' } else { 'Hidden' }
  $say = if ($script:state.Code) { if ($r.Done) { 'Today is done in the app' } else { 'Ticks itself after a lesson in the app. Click to open it' } } elseif ($r.Done) { 'Today is done. Click to undo' } else { "Mark today's lesson as done" }
  $ui.Tick.ToolTip = $say; [Windows.Automation.AutomationProperties]::SetName($ui.Tick, $say)

  # The week as a routed metal trace with seven vias, Monday first
  $ui.Trace.Children.Clear()
  $first = $today - ((([int]$now.DayOfWeek) + 6) % 7); $via = 28; $step = (300 - $via) / 6.0
  $ok = { param($i) $log.ContainsKey($first + $i) -or $r.Frozen.ContainsKey($first + $i) }
  foreach ($i in 0..5) {
    $x1 = $via / 2 + $i * $step; $x2 = $x1 + $step; $y1 = $via / 2 + 10 * ($i % 2); $y2 = $via / 2 + 10 * (($i + 1) % 2); $mid = ($x1 + $x2) / 2
    $p = New-Object Windows.Shapes.Polyline; $p.StrokeThickness = 5
    $p.Stroke = Brush $(if ((& $ok $i) -and (& $ok ($i + 1))) { '#D9B67C' } else { '#33FFFFFF' })
    foreach ($q in @($x1, $y1), @($mid, $y1), @($mid, $y2), @($x2, $y2)) { $p.Points.Add((New-Object Windows.Point $q[0], $q[1])) }
    Add-Shape $p 0 0
  }
  foreach ($i in 0..6) {
    $day = $first + $i; $x = $i * $step; $y = 10 * ($i % 2); $done = $log.ContainsKey($day); $ice = $r.Frozen.ContainsKey($day)
    $b = New-Object Windows.Shapes.Rectangle; $b.Width = $via; $b.Height = $via; $b.RadiusX = 6; $b.RadiusY = 6
    $b.Fill = Brush $(if ($done) { '#D9B67C' } elseif ($ice) { '#8DB2C0' } else { '#40473A' })
    if ($day -eq $today -and -not $done) { $b.Stroke = Brush '#D9B67C'; $b.StrokeThickness = 2 }
    Add-Shape $b $x $y
    if ($done) { $c = New-Object Windows.Shapes.Path; $c.Data = [Windows.Media.Geometry]::Parse('M 0,5 L 4,9 L 12,0'); $c.Stroke = Brush '#0B2422'; $c.StrokeThickness = 2.5; Add-Shape $c ($x + 8) ($y + 9.5) }
    elseif ($ice) { $c = New-Object Windows.Shapes.Path; $c.Data = [Windows.Media.Geometry]::Parse('M 6,0 L 6,12 M 0.8,3 L 11.2,9 M 0.8,9 L 11.2,3'); $c.Stroke = Brush '#0B2422'; $c.StrokeThickness = 2; Add-Shape $c ($x + 8) ($y + 8) }
    $l = New-Object Windows.Controls.TextBlock; $l.Text = 'MTWTFSS'.Substring($i, 1); $l.Width = $via; $l.TextAlignment = 'Center'; $l.FontSize = 12; $l.Foreground = Brush '#F3F1EA'
    if ($day -eq $today) { $l.FontWeight = 'Bold' }
    Add-Shape $l $x 43
  }

  $q = $Questions[$today % $Questions.Count]; $ui.Question.Text = $q[0]
  $ui.Answer.Children.Clear()
  foreach ($point in ($q[1].TrimEnd('.') -split '; ')) {
    $line = New-Object Windows.Controls.TextBlock; $line.Text = $point.Substring(0, 1).ToUpper() + $point.Substring(1); $line.TextWrapping = 'Wrap'; $line.FontSize = 14; $line.Foreground = Brush '#E0F3F1EA'; $line.Margin = '0,0,0,5'
    [void]$ui.Answer.Children.Add($line)
  }
  $ui.Answer.Visibility = if ($script:open) { 'Visible' } else { 'Collapsed' }
  $ui.Show.Content = if ($script:open) { 'Hide answer' } else { 'Show answer' }
}

$ui.Open.Add_Click({ Start-Process $App })
$ui.Tick.Add_Click({
  if ($script:state.Code) { Start-Process $App; return }
  $d = Get-DayNumber (Get-Date)
  if ($script:state.Log.ContainsKey($d)) { $script:state.Log.Remove($d) } else { $script:state.Log[$d] = $true }
  Save-State $script:state; Draw
})
$ui.Show.Add_Click({ $script:open = -not $script:open; Draw })
$ui.Card.Add_MouseLeftButtonDown({ $win.DragMove(); $script:state.Left = $win.Left; $script:state.Top = $win.Top; Save-State $script:state })

# ---- Right-click menu
$startup = Join-Path ([Environment]::GetFolderPath('Startup')) 'Tapeout Widget.lnk'
$link = Join-Path $Dir 'Tapeout Widget.lnk'
$menu = New-Object Windows.Controls.ContextMenu
$auto = New-Object Windows.Controls.MenuItem; $auto.Header = 'Start with Windows'; $auto.IsCheckable = $true; $auto.IsChecked = Test-Path -LiteralPath $startup
$auto.Add_Click({ if ($auto.IsChecked) { Copy-Item -LiteralPath $link -Destination $startup -Force } else { Remove-Item -LiteralPath $startup -ErrorAction SilentlyContinue } })
$paste = New-Object Windows.Controls.MenuItem
function Set-PasteText { $paste.Header = if ($script:state.Code) { 'Stop syncing with the app' } else { 'Paste widget code' } }
Set-PasteText
$paste.Add_Click({
  if ($script:state.Code) { $script:state.Code = $null; Save-State $script:state; Set-PasteText; Draw; return }
  $c = ''; try { $c = [Windows.Clipboard]::GetText().Trim() } catch { }
  if (Test-Code $c) { $script:asked = $true; Start-Sync $c }
  else { [void][Windows.MessageBox]::Show('In Tapeout, open Progress, turn on sync and choose "Copy widget code". Then choose "Paste widget code" here again.', 'Tapeout') }
})
$quit = New-Object Windows.Controls.MenuItem; $quit.Header = 'Close widget'; $quit.Add_Click({ $win.Close() })
[void]$menu.Items.Add($paste); [void]$menu.Items.Add($auto); [void]$menu.Items.Add($quit); $ui.Card.ContextMenu = $menu

# ---- Sync: reads the gist every 5 minutes, without a password or token. If that fails, the last known days stay.
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.Net.Http
$http = New-Object Net.Http.HttpClient; $http.Timeout = [TimeSpan]::FromSeconds(20)
[void]$http.DefaultRequestHeaders.TryAddWithoutValidation('User-Agent', 'Tapeout-Widget')
$script:task = $null; $script:asked = $false; $script:trying = $null; $script:next = [datetime]::MinValue
function Start-Sync($code) { if (-not $script:task) { $script:trying = $code; $script:next = (Get-Date).AddMinutes(5); $script:task = $http.GetStringAsync("https://api.github.com/gists/$code") } }
function Complete-Sync {
  $t = $script:task; $script:task = $null; $first = $script:asked; $script:asked = $false
  try {
    if ($t.Status -ne 'RanToCompletion') { throw 'No answer' }
    $log = Read-Cloud $t.Result
    if ($first -or $script:state.Code -eq $script:trying) {
      $new = $first -or ((@($log.Keys | Sort-Object) -join ',') -ne (@($script:state.Log.Keys | Sort-Object) -join ','))
      if ($new) { $script:state.Log = $log; $script:state.Code = $script:trying; Save-State $script:state; Set-PasteText; Draw }
    }
  } catch { if ($first) { [void][Windows.MessageBox]::Show('Could not read your progress with that code. Check the connection, copy the code from Tapeout again and retry.', 'Tapeout') } }
}
$poll = New-Object Windows.Threading.DispatcherTimer; $poll.Interval = [TimeSpan]::FromMilliseconds(500)
$poll.Add_Tick({ if ($script:task) { if ($script:task.IsCompleted) { Complete-Sync } } elseif ($script:state.Code -and (Get-Date) -ge $script:next) { Start-Sync $script:state.Code } }); $poll.Start()

# ---- Place: where you left it, if that is still on a screen, else the top right corner
$area = [Windows.SystemParameters]::WorkArea
$vl = [Windows.SystemParameters]::VirtualScreenLeft; $vt = [Windows.SystemParameters]::VirtualScreenTop
$vr = $vl + [Windows.SystemParameters]::VirtualScreenWidth; $vb = $vt + [Windows.SystemParameters]::VirtualScreenHeight
$s = $script:state
if ($null -ne $s.Left -and $s.Left -ge $vl - 200 -and $s.Left -le $vr - 80 -and $s.Top -ge $vt -and $s.Top -le $vb - 80) { $win.Left = $s.Left; $win.Top = $s.Top }
else { $win.Left = $area.Right - 340 - 24; $win.Top = $area.Top + 24 }

$sink = { [void][Tapeout.Native]::SetWindowPos($script:handle, [IntPtr]1, 0, 0, 0, 0, 0x13) }   # to the bottom, no move, no focus
$win.Add_SourceInitialized({
  $script:handle = (New-Object Windows.Interop.WindowInteropHelper $win).Handle
  if ([IntPtr]::Size -eq 8) { [void][Tapeout.Native]::SetOwner64($script:handle, -8, [Tapeout.Native]::FindWindow('Progman', $null)) }
})
$win.Add_ContentRendered($sink); $win.Add_Deactivated($sink)

# A new day or the evening redraws it
$timer = New-Object Windows.Threading.DispatcherTimer; $timer.Interval = [TimeSpan]::FromSeconds(30)
$timer.Add_Tick({ $n = Get-Date; if ($script:drawn -ne "$(Get-DayNumber $n) $($n.Hour -ge 20)") { $script:open = $false; Draw } }); $timer.Start()
Draw
[void]$win.ShowDialog()
$timer.Stop(); $poll.Stop(); $http.Dispose(); $mutex.ReleaseMutex()
