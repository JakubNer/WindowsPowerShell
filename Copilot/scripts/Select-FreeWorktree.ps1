param(
    [Parameter(Mandatory)][string] $Repository,
    [Parameter(Mandatory)][ValidatePattern('^[A-Za-z][A-Za-z0-9_-]*$')][string] $ServicePrefix,
    [string[]] $OpenWorkspacePaths
)
$ErrorActionPreference = 'Stop'
if (!('WorktreeCanonicalPath' -as [type])) {
    Add-Type @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;
using System.Text;
public static class WorktreeCanonicalPath {
    [DllImport("kernel32.dll", CharSet=CharSet.Unicode, SetLastError=true)]
    static extern IntPtr CreateFile(string path, uint access, uint share, IntPtr security, uint mode, uint flags, IntPtr template);
    [DllImport("kernel32.dll", CharSet=CharSet.Unicode, SetLastError=true)]
    static extern uint GetFinalPathNameByHandle(IntPtr handle, StringBuilder path, uint length, uint flags);
    [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr handle);
    public static string Resolve(string path) {
        IntPtr handle=CreateFile(path, 0, 7, IntPtr.Zero, 3, 0x02000000, IntPtr.Zero);
        if (handle==new IntPtr(-1)) throw new Win32Exception(Marshal.GetLastWin32Error(), path);
        try {
            var result=new StringBuilder(32768);
            uint length=GetFinalPathNameByHandle(handle, result, (uint)result.Capacity, 0);
            if (length==0 || length>=result.Capacity) throw new Win32Exception(Marshal.GetLastWin32Error());
            string value=result.ToString();
            if (value.StartsWith(@"\\?\UNC\")) value=@"\\"+value.Substring(8);
            else if (value.StartsWith(@"\\?\")) value=value.Substring(4);
            return value.TrimEnd('\\');
        } finally { CloseHandle(handle); }
    }
}
'@
}
function Get-CanonicalWorkspacePath([string] $Path) {
    return [WorktreeCanonicalPath]::Resolve([IO.Path]::GetFullPath($Path))
}
function Convert-WorkspaceUri([string] $Value) {
    $uri = [Uri] $Value
    if (!$uri.IsFile) { throw "Cannot resolve non-file VS Code workspace: $Value" }
    $path = [Uri]::UnescapeDataString($uri.LocalPath).Replace('/', '\')
    if ($path -match '^\\[A-Za-z]:\\') { $path = $path.Substring(1) }
    return $path
}
function Get-WorkspaceFolderPaths($Folders, [string] $ConfigPath) {
    foreach ($folder in $Folders) {
        if ($folder.uri) { Convert-WorkspaceUri $folder.uri }
        elseif ([IO.Path]::IsPathRooted($folder.path)) { $folder.path }
        else { Join-Path ([IO.Path]::GetDirectoryName($ConfigPath)) $folder.path }
    }
}
function Get-OpenVsCodeWorkspacePaths {
    Add-Type -AssemblyName UIAutomationClient
    $windows = @([Windows.Automation.AutomationElement]::RootElement.FindAll(
        [Windows.Automation.TreeScope]::Children, [Windows.Automation.Condition]::TrueCondition) |
        Where-Object {
            $process = Get-Process -Id $_.Current.ProcessId -ErrorAction Stop
            $process.ProcessName -in @('Code', 'Code - Insiders')
        })
    if (!$windows.Count) { return @() }
    $profiles = @{}
    foreach ($window in $windows) {
        $process = Get-CimInstance Win32_Process -Filter "ProcessId = $($window.Current.ProcessId)"
        $match = [regex]::Match($process.CommandLine, '--user-data-dir(?:=|\s+)(?:"([^"]+)"|(\S+))')
        if ($match.Success) {
            $dataPath = if ($match.Groups[1].Success) { $match.Groups[1].Value } else { $match.Groups[2].Value }
        }
        else {
            $product = if ($process.ExecutablePath -match 'Code - Insiders') { 'Code - Insiders' } else { 'Code' }
            $dataPath = Join-Path $env:APPDATA $product
        }
        $storage = Join-Path $dataPath 'User\globalStorage\storage.json'
        if (!$profiles.ContainsKey($storage)) {
            $state = (Get-Content -LiteralPath $storage -Raw | ConvertFrom-Json).windowsState
            if (!$state) { throw "VS Code open-window state is unavailable: $storage" }
            $entries = @()
            foreach ($entry in @($state.openedWindows) + @($state.lastActiveWindow)) {
                if ($entry.folder) {
                    $folder = Convert-WorkspaceUri $entry.folder
                    $entries += [pscustomobject]@{ Name = Split-Path $folder -Leaf; Paths = @($folder) }
                }
                elseif ($entry.workspaceIdentifier.configURIPath) {
                    $config = Convert-WorkspaceUri $entry.workspaceIdentifier.configURIPath
                    $workspace = Get-Content -LiteralPath $config -Raw | ConvertFrom-Json
                    $paths = @(Get-WorkspaceFolderPaths $workspace.folders $config)
                    $entries += [pscustomobject]@{ Name = [IO.Path]::GetFileNameWithoutExtension($config); Paths = @($paths) }
                }
            }
            $profiles[$storage] = @($entries | Sort-Object Name, { $_.Paths -join '|' } -Unique)
        }
        $matching = @($profiles[$storage] | Where-Object {
            $window.Current.Name -match ('(?:^| - )' + [regex]::Escape($_.Name) + '(?: - | \[| \(|$)')
        })
        if ($matching.Count -gt 1) { throw "Ambiguous VS Code workspace identity: $($window.Current.Name)" }
        if (!$matching.Count) {
            if ($window.Current.Name -match 'Untitled|Welcome|^Visual Studio Code$') { continue }
            throw "Cannot verify current VS Code workspace path: $($window.Current.Name)"
        }
        foreach ($path in $matching[0].Paths) { Get-CanonicalWorkspacePath $path }
    }
}
function Select-UnopenedWorktree($Worktrees, [string[]] $OpenPaths) {
    return $Worktrees | Where-Object {
        $worktree = $_
        !(@($OpenPaths | Where-Object {
            $null -ne $_ -and (
                $_.Equals($worktree.CanonicalPath, [StringComparison]::OrdinalIgnoreCase) -or
                $_.StartsWith($worktree.CanonicalPath + '\', [StringComparison]::OrdinalIgnoreCase)
            )
        }).Count)
    } | Sort-Object Index | Select-Object -First 1
}
$listing = @(& git --no-pager -C $Repository worktree list --porcelain)
if ($LASTEXITCODE -ne 0) { throw 'Cannot list registered repository worktrees.' }
$paths = @($listing | Where-Object { $_.StartsWith('worktree ') } | ForEach-Object {
    $_.Substring(9).Replace('/', '\')
})
$worktrees = @($paths | ForEach-Object {
    $path = $_
    $name = Split-Path $path -Leaf
    $match = [regex]::Match($name, '^' + [regex]::Escape($ServicePrefix) + '(\d+)$', 'IgnoreCase')
    if ($match.Success) {
        if (!(Test-Path -LiteralPath $path -PathType Container)) { throw "Registered worktree is missing: $path" }
        [pscustomobject]@{
            Name = $name
            Index = [int] $match.Groups[1].Value
            Path = $path
            CanonicalPath = Get-CanonicalWorkspacePath $path
        }
    }
})
$openPaths = if ($PSBoundParameters.ContainsKey('OpenWorkspacePaths')) {
    @($OpenWorkspacePaths | ForEach-Object { Get-CanonicalWorkspacePath $_ })
}
else { @(Get-OpenVsCodeWorkspacePaths | Select-Object -Unique) }
$selected = Select-UnopenedWorktree $worktrees $openPaths
$inventoryVerified = !$PSBoundParameters.ContainsKey('OpenWorkspacePaths')
$displayPath = if ($selected) { $selected.Path } else { $null }
[pscustomobject]@{
    Name = if ($selected) { $selected.Name } else { $null }
    Workspace = $displayPath
    Index = if ($selected) { $selected.Index } else { $null }
    InventoryVerified = $inventoryVerified
    NeedsNewWorktree = !$selected -and $inventoryVerified
    OpenWorkspacePaths = $openPaths
    MatchingRegisteredWorktrees = $worktrees.Name
}
