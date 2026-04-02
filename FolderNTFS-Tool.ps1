<#
    FolderNTFS-Tool v2.8.1
    WPF GUI tool for folder structure and NTFS permissions export/import.
    UI texts and comments in English.
#>

$script:AppVersion = "2.8.1"

Add-Type -AssemblyName PresentationCore,PresentationFramework,WindowsBase,System.Windows.Forms

# --- XAML definition ---
$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Folder-NTFS Tool" Height="650" Width="1000"
        WindowStartupLocation="CenterScreen"
        Background="#FFF7F7F7"
        FontFamily="Segoe UI">
    <Grid Margin="12">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/>
        </Grid.ColumnDefinitions>

        <!-- Top menu bar -->
        <Border Grid.Row="0" Background="#FFF5F5F5" Padding="4" Margin="0,0,0,8" BorderBrush="#FFE0E0E0" BorderThickness="0,0,0,1">
            <Menu Height="26" VerticalAlignment="Center">
                <MenuItem Header="_File">
                    <MenuItem x:Name="MenuFileExit" Header="Exit"/>
                </MenuItem>
                <MenuItem Header="_Info">
                    <MenuItem x:Name="MenuInfoModules" Header="Modules status"/>
                    <MenuItem x:Name="MenuInfoAbout" Header="About"/>
                </MenuItem>
            </Menu>
        </Border>

        <!-- Main tabs -->
        <TabControl Grid.Row="1" Margin="0,0,0,8" x:Name="MainTabs">
            <!-- Tab 1: Folder structure -->
            <TabItem Header="Folder structure export">
                <Border CornerRadius="8" Background="White" Padding="16" Margin="0"
                        BorderBrush="#FFE0E0E0" BorderThickness="1">
                    <StackPanel>
                        <TextBlock Text="Folder structure export" FontSize="18" FontWeight="Bold" Margin="0,0,0,10"/>

                        <Grid Margin="0,0,0,8">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="180"/>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="Auto"/>
                            </Grid.ColumnDefinitions>
                            <TextBlock Text="Folder to scan:" VerticalAlignment="Center" />
                            <TextBox x:Name="TxtFS_ScanFolder" Grid.Column="1" Margin="8,0" IsReadOnly="True"
                                     Background="#FFF0F0F0"/>
                            <Button x:Name="BtnFS_BrowseScan" Grid.Column="2" Content="Select folder"
                                    Padding="16,4" Margin="4,0,0,0"/>
                        </Grid>

                        <Grid Margin="0,0,0,8">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="180"/>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="Auto"/>
                            </Grid.ColumnDefinitions>
                            <TextBlock Text="Output folder:" VerticalAlignment="Center" />
                            <TextBox x:Name="TxtFS_OutputFolder" Grid.Column="1" Margin="8,0" IsReadOnly="True"
                                     Background="#FFF0F0F0"/>
                            <Button x:Name="BtnFS_BrowseOutput" Grid.Column="2" Content="Select folder"
                                    Padding="16,4" Margin="4,0,0,0"/>
                        </Grid>

                        <Grid Margin="0,0,0,8">
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="180"/>
                                <ColumnDefinition Width="220"/>
                                <ColumnDefinition Width="*"/>
                            </Grid.ColumnDefinitions>
                            <StackPanel Orientation="Horizontal" Grid.Column="0" VerticalAlignment="Center">
                                <TextBlock Text="Depth:" VerticalAlignment="Center" Margin="0,0,6,0"/>
                                <TextBox x:Name="TxtFS_Depth" Width="50" Text="1" HorizontalContentAlignment="Center"/>
                            </StackPanel>

                            <StackPanel Orientation="Horizontal" Grid.Column="1" VerticalAlignment="Center">
                                <TextBlock Text="Format:" VerticalAlignment="Center" Margin="0,0,6,0"/>
                                <RadioButton x:Name="RbFS_Txt" Content="TXT" IsChecked="False" Margin="0,0,6,0"/>
                                <RadioButton x:Name="RbFS_Csv" Content="CSV" IsChecked="True"/>
                            </StackPanel>
                        </Grid>

                        <!-- Options for folder export behavior -->
                        <StackPanel Orientation="Horizontal" Margin="0,6,0,12">
                            <CheckBox x:Name="ChkFS_IgnoreMissing" Content="Ignore missing paths" Margin="0,0,16,0" IsChecked="True"/>
                            <CheckBox x:Name="ChkFS_Silent" Content="Silent mode (no popups)" Margin="0,0,16,0" IsChecked="True"/>
                            <CheckBox x:Name="ChkFS_Truncate" Content="Auto-truncate long paths (&gt;260 chars)" Margin="0,0,16,0" IsChecked="True"/>
                            <CheckBox x:Name="ChkFS_Rename" Content="Auto-rename invalid filenames" Margin="0,0,0,0" IsChecked="False"/>
                        </StackPanel>

                        <Button x:Name="BtnFS_Run" Content="Run folder structure export"
                                HorizontalAlignment="Right" Padding="20,6"
                                Background="#FF0078D4" Foreground="White" BorderThickness="0"
                                Cursor="Hand"/>
                    </StackPanel>
                </Border>
            </TabItem>

            <!-- Tab 2: NTFS permissions -->
            <TabItem Header="NTFS permissions">
                <Border CornerRadius="8" Background="White" Padding="16" Margin="0"
                        BorderBrush="#FFE0E0E0" BorderThickness="1">
                    <Grid>
                        <Grid.RowDefinitions>
                            <RowDefinition Height="Auto"/>
                            <RowDefinition Height="*"/>
                        </Grid.RowDefinitions>
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="*"/>
                        </Grid.ColumnDefinitions>

                        <TextBlock Text="NTFS permissions" FontSize="18" FontWeight="Bold" Margin="0,0,0,10"
                                   Grid.Row="0" Grid.ColumnSpan="2"/>

                        <!-- Left: Export -->
                        <StackPanel Grid.Row="1" Grid.Column="0" Margin="0,0,8,0">
                            <TextBlock Text="Export" FontWeight="Bold" Margin="0,0,0,8"/>

                            <Grid Margin="0,0,0,8">
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="180"/>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="Auto"/>
                                </Grid.ColumnDefinitions>
                                <TextBlock Text="Folder to scan:" VerticalAlignment="Center" />
                                <TextBox x:Name="TxtNTFS_ScanFolder" Grid.Column="1" Margin="8,0" IsReadOnly="True"
                                         Background="#FFF0F0F0"/>
                                <Button x:Name="BtnNTFS_BrowseScan" Grid.Column="2" Content="Select folder"
                                        Padding="16,4" Margin="4,0,0,0"/>
                            </Grid>

                            <Grid Margin="0,0,0,8">
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="180"/>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="Auto"/>
                                </Grid.ColumnDefinitions>
                                <TextBlock Text="Output folder for CSV:" VerticalAlignment="Center" />
                                <TextBox x:Name="TxtNTFS_OutputFolder" Grid.Column="1" Margin="8,0" IsReadOnly="True"
                                         Background="#FFF0F0F0"/>
                                <Button x:Name="BtnNTFS_BrowseOutput" Grid.Column="2" Content="Select folder"
                                        Padding="16,4" Margin="4,0,0,0"/>
                            </Grid>

                            <!-- Export options -->
                            <StackPanel Margin="0,0,0,8">
                                <WrapPanel Margin="0,0,0,4">
                                    <CheckBox x:Name="ChkNTFS_Exp_IgnoreMissing" Content="Ignore missing paths" Margin="0,0,16,0" IsChecked="True"/>
                                    <CheckBox x:Name="ChkNTFS_Exp_Silent" Content="Silent mode (no popups)" Margin="0,0,16,0" IsChecked="True"/>
                                </WrapPanel>
                                <WrapPanel Margin="0,0,0,4">
                                    <CheckBox x:Name="ChkNTFS_Exp_Truncate" Content="Auto-truncate long paths (&gt;260 chars)" Margin="0,0,16,0" IsChecked="True"/>
                                    <CheckBox x:Name="ChkNTFS_Exp_Continue" Content="Always continue on errors" Margin="0,0,16,0" IsChecked="True"/>
                                </WrapPanel>
                                <WrapPanel>
                                    <CheckBox x:Name="ChkNTFS_Exp_SkipInherited" Content="Skip inherited ACEs" Margin="0,0,16,0" IsChecked="False"/>
                                    <CheckBox x:Name="ChkNTFS_Exp_SkipSystemAdmins" Content="Skip SYSTEM/Administrators ACEs" Margin="0,0,0,0" IsChecked="False"/>
                                </WrapPanel>
                            </StackPanel>

                            <Button x:Name="BtnNTFS_Run" Content="Run NTFS permissions export (CSV)"
                                    HorizontalAlignment="Right" Padding="20,6"
                                    Background="#FF0078D4" Foreground="White" BorderThickness="0"
                                    Cursor="Hand"/>
                        </StackPanel>

                        <!-- Right: Import -->
                        <StackPanel Grid.Row="1" Grid.Column="1" Margin="8,0,0,0">
                            <TextBlock Text="Import" FontWeight="Bold" Margin="0,0,0,8"/>

                            <Grid Margin="0,0,0,8">
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="180"/>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="Auto"/>
                                </Grid.ColumnDefinitions>
                                <TextBlock Text="CSV file to import:" VerticalAlignment="Center" />
                                <TextBox x:Name="TxtNTFS_ImportCsv" Grid.Column="1" Margin="8,0" IsReadOnly="True"
                                         Background="#FFF0F0F0"/>
                                <Button x:Name="BtnNTFS_BrowseCsv" Grid.Column="2" Content="Select CSV"
                                        Padding="16,4" Margin="4,0,0,0"/>
                            </Grid>

                            <Grid Margin="0,0,0,8">
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="180"/>
                                    <ColumnDefinition Width="*"/>
                                    <ColumnDefinition Width="Auto"/>
                                </Grid.ColumnDefinitions>
                                <TextBlock Text="Target root folder (optional):" VerticalAlignment="Center" />
                                <TextBox x:Name="TxtNTFS_TargetRoot" Grid.Column="1" Margin="8,0" IsReadOnly="True"
                                         Background="#FFF0F0F0"/>
                                <Button x:Name="BtnNTFS_BrowseTargetRoot" Grid.Column="2" Content="Select folder"
                                        Padding="16,4" Margin="4,0,0,0"/>
                            </Grid>

                            <StackPanel Margin="0,0,0,4">
                                <CheckBox x:Name="ChkNTFS_Apply"
                                          Content="Apply permissions to filesystem (restore ACLs)"
                                          Margin="0,0,0,4"/>
                                <CheckBox x:Name="ChkNTFS_Reset"
                                          Content="Reset existing permissions before applying (overwrite explicit ACLs)"
                                          Margin="0,0,0,8"/>
                            </StackPanel>

                            <!-- Import options -->
                            <StackPanel Margin="0,0,0,8">
                                <WrapPanel Margin="0,0,0,4">
                                    <CheckBox x:Name="ChkNTFS_Imp_IgnoreMissing" Content="Ignore missing paths" Margin="0,0,16,0" IsChecked="True"/>
                                    <CheckBox x:Name="ChkNTFS_Imp_Silent" Content="Silent mode (no popups)" Margin="0,0,16,0" IsChecked="True"/>
                                </WrapPanel>
                                <WrapPanel Margin="0,0,0,4">
                                    <CheckBox x:Name="ChkNTFS_Imp_Truncate" Content="Auto-truncate long paths (&gt;260 chars) in log" Margin="0,0,16,0" IsChecked="True"/>
                                    <CheckBox x:Name="ChkNTFS_Imp_Continue" Content="Always continue on errors" Margin="0,0,16,0" IsChecked="True"/>
                                </WrapPanel>
                                <WrapPanel>
                                    <CheckBox x:Name="ChkNTFS_Imp_SkipInherited" Content="Skip inherited ACEs from CSV" Margin="0,0,16,0" IsChecked="False"/>
                                    <CheckBox x:Name="ChkNTFS_Imp_SkipSystemAdmins" Content="Skip SYSTEM/Administrators ACEs" Margin="0,0,0,0" IsChecked="False"/>
                                </WrapPanel>
                            </StackPanel>

                            <Button x:Name="BtnNTFS_ImportRun" Content="Run NTFS permissions import"
                                    HorizontalAlignment="Right" Padding="20,6"
                                    Background="#FF0078D4" Foreground="White" BorderThickness="0"
                                    Cursor="Hand"/>
                        </StackPanel>
                    </Grid>
                </Border>
            </TabItem>
        </TabControl>

        <!-- Status -->
        <Border Grid.Row="2" CornerRadius="8" Background="White" Padding="12"
                BorderBrush="#FFE0E0E0" BorderThickness="1">
            <StackPanel>
                <TextBlock Text="Status" FontWeight="Bold" Margin="0,0,0,6"/>
                <TextBox x:Name="TxtStatus" Height="140" IsReadOnly="True" TextWrapping="Wrap"
                         VerticalScrollBarVisibility="Auto" Background="#FFFDFDFD"/>
            </StackPanel>
        </Border>
    </Grid>
</Window>
"@

# --- Load XAML ---
[xml]$xamlXml = $xaml
$reader = New-Object System.Xml.XmlNodeReader $xamlXml
$window = [Windows.Markup.XamlReader]::Load($reader)

function Get-Control {
    param([string]$Name)
    $window.FindName($Name)
}

# Controls
$MenuFileExit          = Get-Control "MenuFileExit"
$MenuInfoModules       = Get-Control "MenuInfoModules"
$MenuInfoAbout         = Get-Control "MenuInfoAbout"

$TxtFS_ScanFolder      = Get-Control "TxtFS_ScanFolder"
$TxtFS_OutputFolder    = Get-Control "TxtFS_OutputFolder"
$TxtFS_Depth           = Get-Control "TxtFS_Depth"
$RbFS_Txt              = Get-Control "RbFS_Txt"
$RbFS_Csv              = Get-Control "RbFS_Csv"
$BtnFS_BrowseScan      = Get-Control "BtnFS_BrowseScan"
$BtnFS_BrowseOutput    = Get-Control "BtnFS_BrowseOutput"
$BtnFS_Run             = Get-Control "BtnFS_Run"

$ChkFS_IgnoreMissing   = Get-Control "ChkFS_IgnoreMissing"
$ChkFS_Silent          = Get-Control "ChkFS_Silent"
$ChkFS_Truncate        = Get-Control "ChkFS_Truncate"
$ChkFS_Rename          = Get-Control "ChkFS_Rename"

$TxtNTFS_ScanFolder    = Get-Control "TxtNTFS_ScanFolder"
$TxtNTFS_OutputFolder  = Get-Control "TxtNTFS_OutputFolder"
$BtnNTFS_BrowseScan    = Get-Control "BtnNTFS_BrowseScan"
$BtnNTFS_BrowseOutput  = Get-Control "BtnNTFS_BrowseOutput"
$BtnNTFS_Run           = Get-Control "BtnNTFS_Run"

$TxtNTFS_ImportCsv     = Get-Control "TxtNTFS_ImportCsv"
$TxtNTFS_TargetRoot    = Get-Control "TxtNTFS_TargetRoot"
$BtnNTFS_BrowseCsv     = Get-Control "BtnNTFS_BrowseCsv"
$BtnNTFS_BrowseTargetRoot = Get-Control "BtnNTFS_BrowseTargetRoot"
$ChkNTFS_Apply         = Get-Control "ChkNTFS_Apply"
$ChkNTFS_Reset         = Get-Control "ChkNTFS_Reset"
$BtnNTFS_ImportRun     = Get-Control "BtnNTFS_ImportRun"

$ChkNTFS_Exp_IgnoreMissing   = Get-Control "ChkNTFS_Exp_IgnoreMissing"
$ChkNTFS_Exp_Silent          = Get-Control "ChkNTFS_Exp_Silent"
$ChkNTFS_Exp_Truncate        = Get-Control "ChkNTFS_Exp_Truncate"
$ChkNTFS_Exp_SkipInherited   = Get-Control "ChkNTFS_Exp_SkipInherited"
$ChkNTFS_Exp_SkipSystemAdmins= Get-Control "ChkNTFS_Exp_SkipSystemAdmins"
$ChkNTFS_Exp_Continue        = Get-Control "ChkNTFS_Exp_Continue"

$ChkNTFS_Imp_IgnoreMissing   = Get-Control "ChkNTFS_Imp_IgnoreMissing"
$ChkNTFS_Imp_Silent          = Get-Control "ChkNTFS_Imp_Silent"
$ChkNTFS_Imp_Truncate        = Get-Control "ChkNTFS_Imp_Truncate"
$ChkNTFS_Imp_SkipInherited   = Get-Control "ChkNTFS_Imp_SkipInherited"
$ChkNTFS_Imp_SkipSystemAdmins= Get-Control "ChkNTFS_Imp_SkipSystemAdmins"
$ChkNTFS_Imp_Continue        = Get-Control "ChkNTFS_Imp_Continue"

$TxtStatus             = Get-Control "TxtStatus"

# --- Logging support ---
$global:FolderNTFS_LogFile = $null
$global:FolderNTFS_LogDir  = $null

function Initialize-Log {
    try {
        # Determine base directory (script or EXE directory)
        $baseDir = $null
        if ($PSCommandPath) {
            $baseDir = Split-Path -Parent $PSCommandPath
        } elseif ($PSScriptRoot) {
            $baseDir = $PSScriptRoot
        } else {
            $baseDir = [Environment]::CurrentDirectory
        }

        $logDir = Join-Path $baseDir "FolderNTFS-Tool_Logs"
        if (-not (Test-Path $logDir)) {
            New-Item -Path $logDir -ItemType Directory -Force | Out-Null
        }

        $global:FolderNTFS_LogDir  = $logDir
        $global:FolderNTFS_LogFile = $null
    } catch {
        # If something fails, just keep logging only in UI
        $global:FolderNTFS_LogDir  = $null
        $global:FolderNTFS_LogFile = $null
    }
}

Initialize-Log

function Set-Status {
    param([string]$Message)
    $timestamp = (Get-Date).ToString("HH:mm:ss")
    $line = "[{0}] {1}" -f $timestamp, $Message

    # UI
    $TxtStatus.AppendText($line + "`r`n")
    $TxtStatus.ScrollToEnd()

    # File
    if ($global:FolderNTFS_LogFile) {
        try {
            Add-Content -Path $global:FolderNTFS_LogFile -Value $line
        } catch {
            # ignore file logging errors
        }
    }
}

function Show-ErrorDialog {
    param(
        [string]$Message,
        [string]$Title = "Error"
    )
    [System.Windows.MessageBox]::Show($Message, $Title, 'OK', 'Error') | Out-Null
    Set-Status $Message
}

function Show-InfoDialog {
    param(
        [string]$Message,
        [string]$Title = "Information"
    )
    [System.Windows.MessageBox]::Show($Message, $Title, 'OK', 'Information') | Out-Null
    Set-Status $Message
}

function Show-FolderDialog {
    param([string]$InitialPath)

    $ofd = New-Object System.Windows.Forms.OpenFileDialog
    $ofd.CheckFileExists = $false
    $ofd.CheckPathExists = $true
    $ofd.ValidateNames   = $false
    $ofd.Multiselect     = $false
    $ofd.FileName        = "Select folder"

    if ([string]::IsNullOrWhiteSpace($InitialPath)) {
        $ofd.InitialDirectory = [Environment]::GetFolderPath('Desktop')
    } else {
        $ofd.InitialDirectory = $InitialPath
    }

    if ($ofd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $folderPath = [System.IO.Path]::GetDirectoryName($ofd.FileName)
        # GetDirectoryName returns empty string for drive roots (e.g. D:\)
        # In that case, fall back to the path root of the selected file
        if ([string]::IsNullOrWhiteSpace($folderPath)) {
            $folderPath = [System.IO.Path]::GetPathRoot($ofd.FileName)
        }
        if (-not [string]::IsNullOrWhiteSpace($folderPath)) { return $folderPath }
    }
    return $null
}

function Show-FileDialog {
    param(
        [string]$InitialPath,
        [string]$Filter = "CSV files (*.csv)|*.csv|All files (*.*)|*.*"
    )

    $ofd = New-Object System.Windows.Forms.OpenFileDialog
    $ofd.CheckFileExists = $true
    $ofd.CheckPathExists = $true
    $ofd.ValidateNames   = $true
    $ofd.Multiselect     = $false
    $ofd.Filter          = $Filter

    if ([string]::IsNullOrWhiteSpace($InitialPath)) {
        $ofd.InitialDirectory = [Environment]::GetFolderPath('Desktop')
    } else {
        try {
            if (Test-Path $InitialPath) {
                if (Test-Path $InitialPath -PathType Container) {
                    $ofd.InitialDirectory = $InitialPath
                } else {
                    $ofd.InitialDirectory = Split-Path $InitialPath -Parent
                    $ofd.FileName = Split-Path $InitialPath -Leaf
                }
            }
        } catch {
            $ofd.InitialDirectory = [Environment]::GetFolderPath('Desktop')
        }
    }

    if ($ofd.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        return $ofd.FileName
    }
    return $null
}

function Ensure-Folder {
    param([string]$Path)
    if (-not (Test-Path $Path)) {
        New-Item -Path $Path -ItemType Directory -Force | Out-Null
    }
    (Resolve-Path $Path).ProviderPath
}

# ---------- Folder structure export (RAM-safe) ----------

function Get-FolderStructureSafe {
    param(
        [string]$BasePath,
        [int]$MaxDepth,
        [bool]$IgnoreMissing,
        [bool]$SilentMode,
        [bool]$AutoTruncate,
        [bool]$AutoRename
    )

    $resolvedBase = $null
    try {
        $resolvedBase = (Resolve-Path $BasePath -ErrorAction Stop).ProviderPath
    } catch {
        $msg = "[ERROR] Base path not found: {0}" -f $BasePath
        Set-Status $msg
        if (-not $SilentMode) {
            [System.Windows.MessageBox]::Show($msg, "Folder-NTFS Tool", 'OK', 'Error') | Out-Null
        }
        return
    }

    $stack = New-Object 'System.Collections.Generic.Stack[object]'
    $stack.Push([System.Tuple]::Create($resolvedBase, 0))

    while ($stack.Count -gt 0) {
        $entry = $stack.Pop()
        $currentPath = $entry.Item1
        $depth       = $entry.Item2

        if (-not (Test-Path $currentPath)) {
            $msg = "[SKIP] Path not found: {0}" -f $currentPath
            Set-Status $msg
            if (-not $SilentMode -and -not $IgnoreMissing) {
                [System.Windows.MessageBox]::Show($msg, "Folder-NTFS Tool", 'OK', 'Warning') | Out-Null
            }
            continue
        }

        $outputPath = $currentPath

        if ($AutoTruncate -and $outputPath.Length -gt 260) {
            $orig      = $outputPath
            $outputPath = $outputPath.Substring(0,260)
            $msg = "[TRUNCATE] {0} -> {1}" -f $orig, $outputPath
            Set-Status $msg
        }

        if ($AutoRename) {
            $invalid = [System.IO.Path]::GetInvalidFileNameChars()
            if ($invalid.Count -gt 0) {
                $pattern = "[{0}]" -f [RegEx]::Escape(($invalid -join ''))
                $clean   = [RegEx]::Replace($outputPath, $pattern, "_")
                if ($clean -ne $outputPath) {
                    $msg = "[RENAME] {0} -> {1}" -f $outputPath, $clean
                    Set-Status $msg
                    $outputPath = $clean
                }
            }
        }

        [pscustomobject]@{
            FullName = $outputPath
            Level    = $depth
        }

        if ($depth -ge $MaxDepth) {
            continue
        }

        try {
            foreach ($dir in [System.IO.Directory]::EnumerateDirectories($currentPath)) {
                $stack.Push([System.Tuple]::Create($dir, $depth + 1))
            }
        } catch {
            $msg = "[ERROR] Cannot enumerate: {0} - {1}" -f $currentPath, $_.Exception.Message
            Set-Status $msg
            if (-not $SilentMode) {
                [System.Windows.MessageBox]::Show($msg, "Folder-NTFS Tool", 'OK', 'Warning') | Out-Null
            }
        }
    }
}

function Export-FolderStructure {
    param(
        [string]$BasePath,
        [int]$MaxDepth,
        [string]$OutputFolder,
        [ValidateSet("TXT","CSV")][string]$Format,
        [bool]$IgnoreMissing,
        [bool]$SilentMode,
        [bool]$AutoTruncate,
        [bool]$AutoRename
    )

    Set-Status "Started folder structure export..."

    $timestamp  = Get-Date -Format "yyyyMMdd_HHmmss"
    if ($Format -eq "TXT") {
        $outputFile = Join-Path $OutputFolder ("FolderStructure_{0}.txt" -f $timestamp)
        Get-FolderStructureSafe -BasePath $BasePath -MaxDepth $MaxDepth `
                                -IgnoreMissing:$IgnoreMissing `
                                -SilentMode:$SilentMode `
                                -AutoTruncate:$AutoTruncate `
                                -AutoRename:$AutoRename |
            Select-Object -ExpandProperty FullName |
            Out-File $outputFile -Encoding UTF8
    } else {
        $outputFile = Join-Path $OutputFolder ("FolderStructure_{0}.csv" -f $timestamp)
        Get-FolderStructureSafe -BasePath $BasePath -MaxDepth $MaxDepth `
                                -IgnoreMissing:$IgnoreMissing `
                                -SilentMode:$SilentMode `
                                -AutoTruncate:$AutoTruncate `
                                -AutoRename:$AutoRename |
            Select-Object FullName,Level |
            Export-Csv -Path $outputFile -Encoding UTF8 -NoTypeInformation
    }

    Set-Status ("Folder structure export completed: {0}" -f $outputFile)
    Show-InfoDialog ("Folder structure export completed.`r`n{0}" -f $outputFile)
}

# ---------- NTFS permissions: helper ----------

function Get-RemappedPath {
    param(
        [string]$OriginalPath,
        [string]$TargetRoot
    )

    if ([string]::IsNullOrWhiteSpace($TargetRoot)) { return $OriginalPath }

    try {
        $origRoot = [System.IO.Path]::GetPathRoot($OriginalPath)
        if ([string]::IsNullOrWhiteSpace($origRoot)) {
            return (Join-Path $TargetRoot $OriginalPath)
        }
        $relative = $OriginalPath.Substring($origRoot.Length).TrimStart('\')
        return (Join-Path $TargetRoot $relative)
    } catch {
        return $OriginalPath
    }
}

# ---------- NTFS permissions export (streaming, RAM-safe) ----------

function Export-NtfsPermissions {
    <#
        Export-NtfsPermissions
        Recursively reads NTFS ACLs and streams each ACE row directly to CSV.
        Uses [IO.Directory]::EnumerateFileSystemEntries() for RAM-safe enumeration
        instead of Get-ChildItem -Recurse (which loads the full tree into memory).
    #>
    param(
        [string]$BasePath,
        [string]$OutputCsv,
        [bool]$IgnoreMissing,
        [bool]$SilentMode,
        [bool]$AutoTruncate,
        [bool]$SkipInherited,
        [bool]$SkipSystemAdmins,
        [bool]$AlwaysContinue
    )

    Set-Status "Started NTFS permissions export..."

    try {
        $resolvedBase = (Resolve-Path $BasePath -ErrorAction Stop).ProviderPath
    } catch {
        $msg = "[ERROR] Base path not found: {0}" -f $BasePath
        if (-not $SilentMode) { Show-ErrorDialog $msg }
        else { Set-Status $msg }
        return
    }

    if (Test-Path $OutputCsv) {
        try { Remove-Item -Path $OutputCsv -Force -ErrorAction SilentlyContinue } catch {}
    }

    $firstRow = $true
    $success  = 0
    $errors   = 0
    $skipped  = 0

    # --- Helper: process a single filesystem path and write its ACEs to CSV ---
    function Write-AcesToCsv {
        param([string]$ItemPath)

        if (-not (Test-Path -LiteralPath $ItemPath)) {
            Set-Status ("[SKIP] Path not found during export: {0}" -f $ItemPath)
            return @{ s = 0; e = 0; k = 1 }
        }

        $localSuccess = 0; $localErrors = 0; $localSkipped = 0

        try {
            $acl = Get-Acl -LiteralPath $ItemPath -ErrorAction Stop
        } catch {
            $msg = "[ERROR] Get-Acl failed: {0} - {1}" -f $ItemPath, $_.Exception.Message
            Set-Status $msg
            if (-not $AlwaysContinue -and -not $SilentMode) { Show-ErrorDialog $msg }
            return @{ s = 0; e = 1; k = 0 }
        }

        $isDir = [System.IO.Directory]::Exists($ItemPath)
        $typeValue = if ($isDir) { "Directory" } else { "File" }

        foreach ($ace in $acl.Access) {

            # Skip inherited ACEs if requested
            if ($SkipInherited -and $ace.IsInherited) {
                $localSkipped++
                continue
            }

            # Skip SYSTEM / Administrators if requested
            if ($SkipSystemAdmins) {
                $id = $ace.IdentityReference.Value
                if ($id -eq "NT AUTHORITY\SYSTEM" -or $id -like "*\Administrators") {
                    $localSkipped++
                    continue
                }
            }

            $exportPath = $ItemPath
            if ($AutoTruncate -and $exportPath.Length -gt 260) {
                $origPath  = $exportPath
                $exportPath = $exportPath.Substring(0,260)
                Set-Status ("[TRUNCATE] {0} -> {1}" -f $origPath, $exportPath)
            }

            $row = [pscustomobject]@{
                Path              = $exportPath
                Type              = $typeValue
                IdentityReference = $ace.IdentityReference.Value
                FileSystemRights  = $ace.FileSystemRights
                AccessControlType = $ace.AccessControlType
                InheritanceFlags  = $ace.InheritanceFlags
                PropagationFlags  = $ace.PropagationFlags
                IsInherited       = $ace.IsInherited
            }

            if ($firstRow) {
                $row | Export-Csv -Path $OutputCsv -Encoding UTF8 -NoTypeInformation
                Set-Variable -Name firstRow -Value $false -Scope 1
            } else {
                $row | Export-Csv -Path $OutputCsv -Encoding UTF8 -NoTypeInformation -Append
            }
            $localSuccess++
        }

        return @{ s = $localSuccess; e = $localErrors; k = $localSkipped }
    }

    # --- Process the root item ---
    $result = Write-AcesToCsv -ItemPath $resolvedBase
    $success += $result.s; $errors += $result.e; $skipped += $result.k

    # --- Enumerate all descendants using .NET (RAM-safe, streams one path at a time) ---
    $stack = New-Object 'System.Collections.Generic.Stack[string]'
    $stack.Push($resolvedBase)

    while ($stack.Count -gt 0) {
        $current = $stack.Pop()

        # Enumerate child entries (files + directories) in current folder
        $entries = $null
        try {
            $entries = [System.IO.Directory]::EnumerateFileSystemEntries($current)
        } catch {
            $errors++
            $msg = "[ERROR] Cannot enumerate: {0} - {1}" -f $current, $_.Exception.Message
            Set-Status $msg
            if (-not $AlwaysContinue -and -not $SilentMode) { Show-ErrorDialog $msg }
            if (-not $AlwaysContinue) { break }
            continue
        }

        foreach ($entry in $entries) {
            # Process ACLs for this entry
            $result = Write-AcesToCsv -ItemPath $entry
            $success += $result.s; $errors += $result.e; $skipped += $result.k

            if (-not $AlwaysContinue -and $result.e -gt 0) { break }

            # If it's a directory, push it for further enumeration
            if ([System.IO.Directory]::Exists($entry)) {
                $stack.Push($entry)
            }
        }
    }

    if ($firstRow) {
        $msg = "No NTFS entries exported (no ACEs matched filters or errors occurred)."
        if (-not $SilentMode) { Show-InfoDialog $msg } else { Set-Status $msg }
        return
    }

    $summary = "NTFS permissions export completed.`r`nFile: {0}`r`nExported ACEs: {1}`r`nSkipped: {2}`r`nErrors: {3}" -f $OutputCsv, $success, $skipped, $errors
    if (-not $SilentMode) { Show-InfoDialog $summary } else { Set-Status $summary }
}

# ---------- NTFS permissions import ----------

function Import-NtfsPermissions {
    param(
        [string]$CsvPath,
        [string]$TargetRoot,
        [bool]$ApplyChanges,
        [bool]$ResetExisting,
        [bool]$IgnoreMissing,
        [bool]$SilentMode,
        [bool]$AutoTruncate,
        [bool]$SkipInheritedFromCsv,
        [bool]$SkipSystemAdmins,
        [bool]$AlwaysContinue
    )

    Set-Status "Started NTFS permissions import..."

    if (-not (Test-Path $CsvPath)) {
        Show-ErrorDialog ("CSV file not found: {0}" -f $CsvPath)
        return
    }

    try {
        $rows = Import-Csv -Path $CsvPath -ErrorAction Stop
    } catch {
        Show-ErrorDialog ("Error reading CSV file.`r`n{0}" -f $_.Exception.Message)
        return
    }

    if (-not $rows -or $rows.Count -eq 0) {
        Show-InfoDialog "CSV file contains no rows."
        return
    }

    # Ensure log directory is initialized
    if (-not $global:FolderNTFS_LogDir) {
        Initialize-Log
    }

    # Create per-import log file name including folder and CSV
    if ($global:FolderNTFS_LogDir) {
        try {
            $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
            $csvName   = Split-Path $CsvPath -Leaf
            $csvNameEnc = $csvName -replace '[^0-9A-Za-z_\.\-]','_'

            $samplePath = $rows[0].Path
            if ([string]::IsNullOrWhiteSpace($samplePath)) {
                $samplePath = $TargetRoot
            }
            if (-not [string]::IsNullOrWhiteSpace($samplePath)) {
                if ($TargetRoot) {
                    $rootForName = $TargetRoot
                } else {
                    try {
                        $rootForName = Split-Path $samplePath -Parent
                    } catch {
                        $rootForName = $samplePath
                    }
                }
            } else {
                $rootForName = "UnknownRoot"
            }

            $encodedRoot = $rootForName -replace '[:\\/]', '_'
            if ([string]::IsNullOrWhiteSpace($encodedRoot)) {
                $encodedRoot = "Root"
            }

            $logFileName = "log_{0}_{1}__{2}.txt" -f $timestamp, $encodedRoot, $csvNameEnc
            $global:FolderNTFS_LogFile = Join-Path $global:FolderNTFS_LogDir $logFileName

            "[{0}] Log started - FolderNTFS-Tool" -f (Get-Date).ToString("yyyy-MM-dd HH:mm:ss") | Out-File -FilePath $global:FolderNTFS_LogFile -Encoding UTF8 -Force
        } catch {
            $global:FolderNTFS_LogFile = $null
        }
    }

    $modeText = if ($ApplyChanges) { "APPLY mode" } else { "PREVIEW mode (no changes)" }
    Set-Status ("NTFS import running in {0}." -f $modeText)

    $success = 0; $skipped = 0; $errors = 0
    $resetDone = @{}

    foreach ($row in $rows) {
        $origPath = $row.Path
        if ([string]::IsNullOrWhiteSpace($origPath)) { $skipped++; continue }

        $targetPath = Get-RemappedPath -OriginalPath $origPath -TargetRoot $TargetRoot

        if (-not (Test-Path $targetPath)) {
            $skipped++
            $msg = "[SKIP] Target path does not exist: {0}" -f $targetPath
            Set-Status $msg
            if (-not $IgnoreMissing -and -not $SilentMode -and -not $AlwaysContinue) {
                Show-ErrorDialog $msg
                break
            }
            if (-not $AlwaysContinue -and -not $IgnoreMissing) {
                break
            }
            continue
        }

        # Skip inherited ACEs from CSV if requested
        if ($SkipInheritedFromCsv) {
            $isInh = "$($row.IsInherited)"
            if ($isInh -match '^(True|true)$') {
                $skipped++
                Set-Status ("[SKIP] Inherited ACE from CSV ignored on {0}" -f $targetPath)
                continue
            }
        }

        # Skip SYSTEM/Administrators ACEs from CSV if requested
        if ($SkipSystemAdmins) {
            $csvId = "$($row.IdentityReference)"
            if ($csvId -eq "NT AUTHORITY\SYSTEM" -or $csvId -like "*\Administrators") {
                $skipped++
                Set-Status ("[SKIP] SYSTEM/Administrators ACE from CSV ignored on {0}" -f $targetPath)
                continue
            }
        }

        # Optional reset of explicit permissions once per path
        if ($ApplyChanges -and $ResetExisting -and -not $resetDone.ContainsKey($targetPath)) {
            try {
                $existingAcl = Get-Acl -Path $targetPath
                foreach ($ace in @($existingAcl.Access)) {
                    if (-not $ace.IsInherited) {
                        $null = $existingAcl.RemoveAccessRule($ace)
                    }
                }
                Set-Acl -Path $targetPath -AclObject $existingAcl
                Set-Status ("[RESET] Cleared explicit permissions on {0}" -f $targetPath)
                $resetDone[$targetPath] = $true
            } catch {
                $errors++
                $msg = "[ERROR] Failed to reset permissions on {0}: {1}" -f $targetPath, $_.Exception.Message
                Set-Status $msg
                if (-not $AlwaysContinue -and -not $SilentMode) {
                    Show-ErrorDialog $msg
                    break
                }
                if (-not $AlwaysContinue) { break }
            }
        }

        $idRef     = $row.IdentityReference
        $rights    = $row.FileSystemRights
        $accType   = $row.AccessControlType
        $inhFlags  = $row.InheritanceFlags
        $propFlags = $row.PropagationFlags

        if (-not $idRef -or -not $rights -or -not $accType) {
            $skipped++
            Set-Status ("[SKIP] Missing required fields in CSV for path: {0}" -f $targetPath)
            continue
        }

        $displayPath = $targetPath
        if ($AutoTruncate -and $displayPath.Length -gt 260) {
            $origDP = $displayPath
            $displayPath = $displayPath.Substring(0,260)
            Set-Status ("[TRUNCATE] (log only) {0} -> {1}" -f $origDP, $displayPath)
        }

        if (-not $ApplyChanges) {
            Set-Status ("[PREVIEW] Would set rule for {0} on {1} with rights {2}" -f $idRef, $displayPath, $rights)
            $success++
            continue
        }

        try {
            $acl      = Get-Acl -Path $targetPath
            $fsRights = [System.Enum]::Parse([System.Security.AccessControl.FileSystemRights], $rights)
            $acType   = [System.Enum]::Parse([System.Security.AccessControl.AccessControlType], $accType)

            $inherit = [System.Security.AccessControl.InheritanceFlags]::None
            if ($inhFlags -and $inhFlags -ne "None") {
                $inherit = [System.Enum]::Parse([System.Security.AccessControl.InheritanceFlags], $inhFlags)
            }

            $prop = [System.Security.AccessControl.PropagationFlags]::None
            if ($propFlags -and $propFlags -ne "None") {
                $prop = [System.Enum]::Parse([System.Security.AccessControl.PropagationFlags], $propFlags)
            }

            $rule = New-Object System.Security.AccessControl.FileSystemAccessRule(
                $idRef,
                $fsRights,
                $inherit,
                $prop,
                $acType
            )

            $acl.SetAccessRule($rule)
            Set-Acl -Path $targetPath -AclObject $acl

            Set-Status ("[APPLY] Set rule for {0} on {1} with rights {2}" -f $idRef, $displayPath, $rights)
            $success++
        } catch {
            $errors++
            $msg = "[ERROR] Failed to apply rule on {0}: {1}" -f $displayPath, $_.Exception.Message
            Set-Status $msg
            if (-not $AlwaysContinue -and -not $SilentMode) {
                Show-ErrorDialog $msg
                break
            }
            if (-not $AlwaysContinue) { break }
        }
    }

    $summary = "NTFS import finished.`r`nSuccess: {0}`r`nSkipped: {1}`r`nErrors: {2}" -f $success, $skipped, $errors
    if (-not $SilentMode) { Show-InfoDialog $summary } else { Set-Status $summary }

    # Ask user if they want to open the log file
    if ($global:FolderNTFS_LogFile -and (Test-Path $global:FolderNTFS_LogFile)) {
        $answer = [System.Windows.MessageBox]::Show(
            ("Open detailed log file now?`r`n`r`n{0}" -f $global:FolderNTFS_LogFile),
            "Folder-NTFS Tool - Log",
            'YesNo',
            'Question'
        )
        if ($answer -eq [System.Windows.MessageBoxResult]::Yes) {
            Start-Process "notepad.exe" $global:FolderNTFS_LogFile | Out-Null
        }
    }
}

# --- Event wiring ---

$MenuFileExit.Add_Click({ $window.Close() })

$BtnFS_BrowseScan.Add_Click({
    $folder = Show-FolderDialog $TxtFS_ScanFolder.Text
    if ($folder) {
        $TxtFS_ScanFolder.Text = $folder
        Set-Status ("Selected folder to scan (structure): {0}" -f $folder)
    }
})

$BtnFS_BrowseOutput.Add_Click({
    $folder = Show-FolderDialog $TxtFS_OutputFolder.Text
    if ($folder) {
        $folder = Ensure-Folder $folder
        $TxtFS_OutputFolder.Text = $folder
        Set-Status ("Selected output folder (structure): {0}" -f $folder)
    }
})

$BtnNTFS_BrowseScan.Add_Click({
    $folder = Show-FolderDialog $TxtNTFS_ScanFolder.Text
    if ($folder) {
        $TxtNTFS_ScanFolder.Text = $folder
        Set-Status ("Selected folder to scan (NTFS): {0}" -f $folder)
    }
})

$BtnNTFS_BrowseOutput.Add_Click({
    $folder = Show-FolderDialog $TxtNTFS_OutputFolder.Text
    if ($folder) {
        $folder = Ensure-Folder $folder
        $TxtNTFS_OutputFolder.Text = $folder
        Set-Status ("Selected output folder (NTFS CSV): {0}" -f $folder)
    }
})

$BtnNTFS_BrowseCsv.Add_Click({
    $file = Show-FileDialog $TxtNTFS_ImportCsv.Text
    if ($file) {
        $TxtNTFS_ImportCsv.Text = $file
        Set-Status ("Selected CSV for NTFS import: {0}" -f $file)
    }
})

$BtnNTFS_BrowseTargetRoot.Add_Click({
    $folder = Show-FolderDialog $TxtNTFS_TargetRoot.Text
    if ($folder) {
        $folder = Ensure-Folder $folder
        $TxtNTFS_TargetRoot.Text = $folder
        Set-Status ("Selected target root folder for NTFS import: {0}" -f $folder)
    }
})

$BtnFS_Run.Add_Click({
    if (-not $TxtFS_ScanFolder.Text)  { Show-ErrorDialog "You must select a folder to scan."; return }
    if (-not $TxtFS_OutputFolder.Text){ Show-ErrorDialog "You must select an output folder."; return }

    $depth = 0
    if (-not [int]::TryParse($TxtFS_Depth.Text, [ref]$depth) -or $depth -lt 0) {
        Show-ErrorDialog "Depth must be a non-negative integer (0,1,2,...)."
        return
    }

    $format = if ($RbFS_Txt.IsChecked) { "TXT" } else { "CSV" }

    $ignoreMissing = $ChkFS_IgnoreMissing.IsChecked -eq $true
    $silentMode    = $ChkFS_Silent.IsChecked        -eq $true
    $autoTruncate  = $ChkFS_Truncate.IsChecked      -eq $true
    $autoRename    = $ChkFS_Rename.IsChecked        -eq $true

    try {
        $outFolder = Ensure-Folder $TxtFS_OutputFolder.Text
        Export-FolderStructure -BasePath $TxtFS_ScanFolder.Text `
                               -MaxDepth $depth `
                               -OutputFolder $outFolder `
                               -Format $format `
                               -IgnoreMissing:$ignoreMissing `
                               -SilentMode:$silentMode `
                               -AutoTruncate:$autoTruncate `
                               -AutoRename:$autoRename
    } catch {
        Show-ErrorDialog ("Error during folder structure export.`r`n{0}" -f $_.Exception.Message)
    }
})

$BtnNTFS_Run.Add_Click({
    if (-not $TxtNTFS_ScanFolder.Text)   { Show-ErrorDialog "You must select a folder to scan for NTFS permissions."; return }
    if (-not $TxtNTFS_OutputFolder.Text) { Show-ErrorDialog "You must select an output folder for CSV."; return }

    $ignoreMissing = $ChkNTFS_Exp_IgnoreMissing.IsChecked   -eq $true
    $silentMode    = $ChkNTFS_Exp_Silent.IsChecked          -eq $true
    $autoTruncate  = $ChkNTFS_Exp_Truncate.IsChecked        -eq $true
    $skipInherited = $ChkNTFS_Exp_SkipInherited.IsChecked   -eq $true
    $skipSysAdmins = $ChkNTFS_Exp_SkipSystemAdmins.IsChecked-eq $true
    $alwaysCont    = $ChkNTFS_Exp_Continue.IsChecked        -eq $true

    try {
        $outFolder = Ensure-Folder $TxtNTFS_OutputFolder.Text
        $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
        $csvPath   = Join-Path $outFolder ("NTFS_Permissions_{0}.csv" -f $timestamp)
        Export-NtfsPermissions -BasePath $TxtNTFS_ScanFolder.Text `
                               -OutputCsv $csvPath `
                               -IgnoreMissing:$ignoreMissing `
                               -SilentMode:$silentMode `
                               -AutoTruncate:$autoTruncate `
                               -SkipInherited:$skipInherited `
                               -SkipSystemAdmins:$skipSysAdmins `
                               -AlwaysContinue:$alwaysCont
    } catch {
        Show-ErrorDialog ("Error during NTFS permissions export.`r`n{0}" -f $_.Exception.Message)
    }
})

$BtnNTFS_ImportRun.Add_Click({
    if (-not $TxtNTFS_ImportCsv.Text) {
        Show-ErrorDialog "You must select a CSV file to import."
        return
    }

    $csvPath    = $TxtNTFS_ImportCsv.Text
    $targetRoot = $TxtNTFS_TargetRoot.Text
    $apply      = $ChkNTFS_Apply.IsChecked -eq $true
    $reset      = $ChkNTFS_Reset.IsChecked -eq $true

    $ignoreMissing = $ChkNTFS_Imp_IgnoreMissing.IsChecked   -eq $true
    $silentMode    = $ChkNTFS_Imp_Silent.IsChecked          -eq $true
    $autoTruncate  = $ChkNTFS_Imp_Truncate.IsChecked        -eq $true
    $skipInherited = $ChkNTFS_Imp_SkipInherited.IsChecked   -eq $true
    $skipSysAdmins = $ChkNTFS_Imp_SkipSystemAdmins.IsChecked-eq $true
    $alwaysCont    = $ChkNTFS_Imp_Continue.IsChecked        -eq $true

    Import-NtfsPermissions -CsvPath $csvPath `
                           -TargetRoot $targetRoot `
                           -ApplyChanges:$apply `
                           -ResetExisting:$reset `
                           -IgnoreMissing:$ignoreMissing `
                           -SilentMode:$silentMode `
                           -AutoTruncate:$autoTruncate `
                           -SkipInheritedFromCsv:$skipInherited `
                           -SkipSystemAdmins:$skipSysAdmins `
                           -AlwaysContinue:$alwaysCont
})

$MenuInfoModules.Add_Click({
    try {
        $PowerShellEdition = $PSVersionTable.PSEdition
    } catch {
        $PowerShellEdition = "Unknown"
    }

    $psVersion  = $PSVersionTable.PSVersion.ToString()
    $execPolicy = (Get-ExecutionPolicy -Scope Process)
    $clrVersion = [System.Environment]::Version.ToString()
    $isAdmin    = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
                    [Security.Principal.WindowsBuiltInRole]::Administrator
                  )

    $status = @()
    $status += ("Tool version       : {0}" -f $script:AppVersion)
    $status += ("PowerShell Edition : {0}" -f $PowerShellEdition)
    $status += ("PowerShell version : {0}" -f $psVersion)
    $status += ("Execution policy   : {0}" -f $execPolicy)
    $status += (".NET CLR version   : {0}" -f $clrVersion)
    $status += ("Running as admin  : {0}" -f $(if ($isAdmin) { "Yes" } else { "No" }))

    $wpfOk = $false
    try {
        [void][System.Windows.MessageBox]::Show
        $wpfOk = $true
    } catch { }

    $status += ("WPF available     : {0}" -f $(if ($wpfOk) { "Yes" } else { "No" }))

    if ($PSCommandPath) {
        $status += ("Script path       : {0}" -f $PSCommandPath)
    }

    if ($global:FolderNTFS_LogDir) {
        $status += ("Log directory     : {0}" -f $global:FolderNTFS_LogDir)
    }

    $msg = $status -join "`r`n"
    [System.Windows.MessageBox]::Show($msg, 'Folder-NTFS Tool - Modules status', 'OK', 'Information') | Out-Null
})

$MenuInfoAbout.Add_Click({
    $aboutXaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="About" Height="260" Width="420"
        WindowStartupLocation="CenterOwner"
        ResizeMode="NoResize"
        WindowStyle="SingleBorderWindow"
        ShowInTaskbar="False">
    <Border Background="#FFFFFFFF" Padding="16">
        <StackPanel>
            <TextBlock Text="Folder-NTFS Tool" FontSize="20" FontWeight="Bold" Margin="0,0,0,2"/>
            <TextBlock x:Name="TxtAboutVersion" FontSize="11" Foreground="#FF888888" Margin="0,0,0,8"/>
            <TextBlock Text="Tool created by " FontSize="13" TextWrapping="Wrap" Margin="0,0,0,2">
                <Run/>
                <Run Text="karanik" Foreground="#FF0078D4" TextDecorations="Underline" Cursor="Hand" x:Name="LinkAuthor"/>
            </TextBlock>
            <TextBlock Margin="0,8,0,0" TextWrapping="Wrap">
                <Run Text="Exports folder structure and NTFS permissions."/>
                <LineBreak/>
                <Run Text="Supports TXT/CSV, reset &amp; restore ACLs, advanced filters and detailed logging."/>
            </TextBlock>
            <TextBlock Margin="0,16,0,0" FontSize="11" Foreground="#FF777777">
                <Run Text="© 2025-2026 Nikolaos Karanikolas"/>
            </TextBlock>
        </StackPanel>
    </Border>
</Window>
"@

    [xml]$aboutXml = $aboutXaml
    $readerAbout = New-Object System.Xml.XmlNodeReader $aboutXml
    $aboutWindow = [Windows.Markup.XamlReader]::Load($readerAbout)

    # Set version text
    $aboutWindow.Title = "About - v{0}" -f $script:AppVersion
    $txtVer = $aboutWindow.FindName("TxtAboutVersion")
    if ($txtVer) { $txtVer.Text = "Version {0}" -f $script:AppVersion }

    $linkAuthor = $aboutWindow.FindName("LinkAuthor")
    if ($linkAuthor) {
        $linkAuthor.AddHandler([System.Windows.Controls.TextBlock]::MouseLeftButtonUpEvent,
            [System.Windows.Input.MouseButtonEventHandler]{ Start-Process "https://karanik.gr" })
    }

    $aboutWindow.Owner = $window
    $null = $aboutWindow.ShowDialog()
})

$window.Topmost = $false
$null = $window.ShowDialog()
