Option Explicit
Dim shell, files, root, powerShell, cmd, result
Set shell = CreateObject("WScript.Shell")
Set files = CreateObject("Scripting.FileSystemObject")
root = files.GetParentFolderName(WScript.ScriptFullName)
shell.CurrentDirectory = root
powerShell = shell.ExpandEnvironmentStrings("%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe")
cmd = shell.ExpandEnvironmentStrings("%SystemRoot%\System32\cmd.exe")

' Start PowerShell hidden from the first frame. Code 10 means a report is ready.
result = shell.Run(Quote(powerShell) & " -WindowStyle Hidden -NoProfile -NonInteractive -File " & _
    Quote(files.BuildPath(root, "Update-HalalFrFrSkills.ps1")), 0, True)
If result = 10 Then
    shell.Run Quote(cmd) & " /d /c Show-HalalFrFrUpdate.cmd", 1, False
    result = 0
End If
WScript.Quit result

Function Quote(value)
    Quote = Chr(34) & value & Chr(34)
End Function
