# Checks what the compiler cannot: a merge from upstream can undo the VR support, or the version, without a conflict or an error.
param([Parameter(Mandatory)][string]$Dll, [Parameter(Mandatory)][string]$Version)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$bad = @()

if ((Get-Content "$root/CMakeLists.txt" -Raw) -notmatch 'set\(ENABLE_SKYRIM_VR ON ') { $bad += 'CMakeLists.txt: ENABLE_SKYRIM_VR is not ON' }
if ((Get-Content "$root/src/Morph.cpp" -Raw) -notmatch 'write_vfunc\(REL::Module::IsVR\(\) \? 0x2D : 0x2C') { $bad += 'Morph.cpp: the face update hook does not use slot 0x2D on VR' }

$exports = & dumpbin /nologo /exports $Dll | Out-String
if ($LASTEXITCODE) { throw 'dumpbin failed' }
foreach ($name in 'SKSEPlugin_Load', 'SKSEPlugin_Query', 'SKSEPlugin_Version', 'FaceLab_GetInterfaceV1') {
	if ($exports -notmatch "\b$name\b") { $bad += "the DLL does not export $name" }
}
$got = (Get-Item $Dll).VersionInfo.FileVersion
if ($got -ne $Version) { $bad += "the DLL says version '$got', expected '$Version'" }

if ($bad) { throw ($bad -join "`n") }
"DLL checks passed: $Version"
