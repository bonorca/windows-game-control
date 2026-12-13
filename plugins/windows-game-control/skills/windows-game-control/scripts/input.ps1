# Keyboard (scancode) and camera-turn input for games that ignore cua-driver's key presses.
# Games often read only hardware scancodes; VK-only SendInput (what most tools send) is dropped.
#
# Usage:
#   input.ps1 -Process ZenlessZoneZero -Keys W -HoldMs 2000            # hold W for 2 s
#   input.ps1 -Process ZenlessZoneZero -Keys W,D -HoldMs 2000 -Together # hold W+D together
#   input.ps1 -Process ZenlessZoneZero -Keys Esc                         # tap Esc
#   input.ps1 -Process ZenlessZoneZero -TurnX 470                        # turn camera right (negative = left)
#   input.ps1 -Hwnd 461482 -Keys F                                       # target an exact window instead
param(
  [string]$Process, [int64]$Hwnd = 0,
  [string[]]$Keys = @(), [int]$HoldMs = 80, [switch]$Together,
  [int]$TurnX = 0
)
$ErrorActionPreference = 'Stop'

if ($Hwnd -eq 0) {
  if (-not $Process) { throw "pass -Process <name without .exe> or -Hwnd <window handle>" }
  $p = Get-Process -Name $Process | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
  if (-not $p) { throw "no window found for process '$Process'" }
  $Hwnd = [int64]$p.MainWindowHandle
}

Add-Type -Namespace GameInput -Name Native -MemberDefinition @'
[DllImport("user32.dll", EntryPoint="SendInput")] public static extern uint SendRaw(uint n, byte[] i, int size);
[DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
[DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
[DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, IntPtr p);
[DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
[DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool attach);
public static void Focus(IntPtr h) {
  // Windows refuses SetForegroundWindow from a background process; attaching to the foreground thread lifts that.
  uint fg = GetWindowThreadProcessId(GetForegroundWindow(), IntPtr.Zero), me = GetCurrentThreadId();
  AttachThreadInput(me, fg, true); SetForegroundWindow(h); AttachThreadInput(me, fg, false);
}
'@
$N = [GameInput.Native]

# Scancode set 1. Arrow keys need the E0 extended prefix and are not included.
$sc = @{
  Esc=0x01; '1'=0x02; '2'=0x03; '3'=0x04; '4'=0x05; '5'=0x06; '6'=0x07; '7'=0x08; '8'=0x09; '9'=0x0A; '0'=0x0B
  Backspace=0x0E; Tab=0x0F; Q=0x10; W=0x11; E=0x12; R=0x13; T=0x14; Y=0x15; U=0x16; I=0x17; O=0x18; P=0x19
  Enter=0x1C; LCtrl=0x1D; A=0x1E; S=0x1F; D=0x20; F=0x21; G=0x22; H=0x23; J=0x24; K=0x25; L=0x26
  LShift=0x2A; Z=0x2C; X=0x2D; C=0x2E; V=0x2F; B=0x30; N=0x31; M=0x32; LAlt=0x38; Space=0x39
  F1=0x3B; F2=0x3C; F3=0x3D; F4=0x3E; F5=0x3F; F6=0x40; F7=0x41; F8=0x42; F9=0x43; F10=0x44
}
foreach ($k in $Keys) { if (-not $sc.ContainsKey($k)) { throw "unknown key: $k (known: $($sc.Keys -join ' '))" } }

# Input goes to whatever window is in front, and cua-driver hands the foreground back after each of its own actions.
if ($N::GetForegroundWindow() -ne [IntPtr]$Hwnd) { $N::Focus([IntPtr]$Hwnd); Start-Sleep -Milliseconds 300 }
if ($N::GetForegroundWindow() -ne [IntPtr]$Hwnd) { throw "target window is not in the foreground; nothing sent" }

# INPUT is 40 bytes on x64: type at 0, then the union at 8.
function Send-Key([string]$k, [bool]$up) {
  $b = [byte[]]::new(40); $b[0] = 1                                    # INPUT_KEYBOARD
  [BitConverter]::GetBytes([uint16]$sc[$k]).CopyTo($b, 10)            # wScan
  [BitConverter]::GetBytes([uint32](0x8 -bor ($(if ($up) { 0x2 } else { 0 })))).CopyTo($b, 12)  # SCANCODE | KEYUP
  [void]$N::SendRaw(1, $b, 40)
}
function Send-MouseMove([int]$dx) {
  $b = [byte[]]::new(40)                                               # INPUT_MOUSE
  [BitConverter]::GetBytes($dx).CopyTo($b, 8)                          # dx (relative)
  [BitConverter]::GetBytes([uint32]1).CopyTo($b, 20)                   # MOUSEEVENTF_MOVE
  [void]$N::SendRaw(1, $b, 40)
}

if ($TurnX -ne 0) {
  $steps = 20; $dx = [int]($TurnX / $steps)                            # small steps so the game sees a smooth turn
  for ($n = 0; $n -lt $steps; $n++) { Send-MouseMove $dx; Start-Sleep -Milliseconds 10 }
}
if ($Keys.Count -eq 0) { "turned: $TurnX"; return }

try {
  if ($Together) {
    foreach ($k in $Keys) { Send-Key $k $false }
    Start-Sleep -Milliseconds $HoldMs
  } else {
    foreach ($k in $Keys) { Send-Key $k $false; Start-Sleep -Milliseconds $HoldMs; Send-Key $k $true; Start-Sleep -Milliseconds 120 }
  }
} finally {
  foreach ($k in $Keys) { Send-Key $k $true }                          # always release, so no key stays stuck
}
"sent: $($Keys -join ',') hold=$HoldMs together=$Together turn=$TurnX"
