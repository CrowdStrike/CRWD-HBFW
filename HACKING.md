# Steps to Create, and Publish a PowerShell module to PSGallery

These steps will register your local folder as a PSRepository and Package your PowerShell module so that `Install-Module` will find the package and install it. Be sure to replace `<user>` with your actual username directory.

## Quick Start

(Administrative PowerShell Prompt)

Build Install:

```powershell
.\tests\build.ps1
```

Remove:

```powershell
.\tests\reset.ps1
```

See `tests\build.ps1` and `tests\reset.ps1` for the full documented scripts, including prerequisite setup for the `LocalModules` repository.


## Standard Start

> **Note:** The steps below are now automated by `tests\build.ps1`. Running the Quick Start above is sufficient — `build.ps1` will detect a missing `LocalModules` repository, offer to create it, and handle all registration steps. The manual steps are preserved here for reference only.

* At the PowerShell prompt enter get the first line returned from the following command:

```powershell
$env:PSModulePath
```

The `$env:PSModulePath` variable holds the locations where PowerShell looks for the installed modules.

```powershell
$env:PSModulePath.Split(";")
C:\Users\xxxxx\Documents\WindowsPowerShell\Modules
C:\Program Files\WindowsPowerShell\Modules
C:\Windows\system32\WindowsPowerShell\v1.0\Modules
```

* Examine your registered PowerShell Repositories

```powershell
Get-PSRepository                                                                               
Name                      InstallationPolicy   SourceLocation
----                      ------------------   --------------
PSGallery                 Untrusted            https://www.powershellgallery.com/api/v2
```

* Create a New Directory to make a Repo for Local Modules

```powershell
mkdir $HOME\Documents\WindowsPowerShell\Repo
```

* Add your local module folder as a PowerShell Gallery:

```powershell
Register-PSRepository -Name LocalModules -SourceLocation $HOME\Documents\WindowsPowerShell\Repo
Set-PSRepository -Name 'LocalModules' -InstallationPolicy Trusted
Get-PSRepository # see the result of what you registered
```

```powershell
Get-PSRepository

Name                      InstallationPolicy   SourceLocation
----                      ------------------   --------------
PSGallery                 Untrusted            https://www.powershellgallery.com/api/v2
LocalModules              Trusted              C:\Users\xxxxx\Documents\WindowsPowerShell\Repo
```

## These steps will create a module directory and manifest file:

> **Note:** These are one-time setup steps. The `crwd-hbfw` module directory and `crwd-hbfw.psd1` manifest already exist in this repository. These steps are preserved here for reference only — you do not need to run them.

### Option 1:

* Create the directory

```powershell
cd $HOME\Documents\WindowsPowerShell\Modules
mkdir <module name>
```

The directory name must match the module name (not including the extension “.psm1”).

* Copy the PSM1 file to the <module name> directory

* Create the manifest (.psd1) file, 
  
Example:

```powershell
New-ModuleManifest -Path .\crwd-hbfw.psd1
```

* Edit the manifest psd1 file, uncomment and provide values for the following required properties:

```powershell
RootModule = '<module name>.psm1' # This points to local PSM1 module
Description = 'Your module description should be succinct'
FunctionsToExport = '*' # This will export all functions as commandlets
```

If you create new releases you should come back to this file to update the version property.

### Option 2:

With a pre-created directory in your developmental sandbox, copy the module to a location that is in the search path

```powershell
Copy-Item -Force -Recurse "$HOME\sandbox\<module name>" "$HOME\Documents\WindowsPowerShell\Modules\."
```

## These steps will create the actual module (NuGet package)

> **Note:** The `build.ps1` script automates the steps below, including creating a local NuGet package and installing it. Running the Quick Start above is sufficient — `build.ps1` will handle all of these steps for you. The manual steps are preserved here for reference only.

Install `Nu-Get` and package the the Module Locally

```powershell
Publish-Module -Name <module name> -Repository LocalModules -Force -Verbose
```

Output
```powershell
VERBOSE: Installing NuGet.exe.
VERBOSE: GET https://go.microsoft.com/fwlink/?LinkID=690216&clcid=0x409 with 0-byte payload
VERBOSE: received 1686528-byte response of content type application/octet-stream
VERBOSE: Repository details, Name = 'LocalModules', Location = 'C:\Users\xxxx\Documents\WindowsPowerShell\Repo'; IsTrusted = 'True'; IsRegistered = 'True'.
VERBOSE: Repository details, Name = 'LocalModules', Location = 'C:\Users\xxxx\Documents\WindowsPowerShell\Repo'; IsTrusted = 'True'; IsRegistered = 'True'.
VERBOSE: Publish Location:'C:\Users\xxx\Documents\WindowsPowerShell\Repo'.
VERBOSE: Module 'crwd-hbfw' was found in 'C:\Users\xxxx\Documents\WindowsPowerShell\Modules\crwd-hbfw'.
VERBOSE: Loading module from path 'C:\Users\xxxx\AppData\Local\Temp\734021217\crwd-hbfw\crwd-hbfw.psm1'.
VERBOSE: Repository details, Name = 'LocalModules', Location = 'C:\Users\xxxx\Documents\WindowsPowerShell\Repo'; IsTrusted = 'True'; IsRegistered ='True'.
VERBOSE: Using the provider 'PowerShellGet' for searching packages.
VERBOSE: Using the specified source names : 'LocalModules'.
VERBOSE: Getting the provider object for the PackageManagement Provider 'NuGet'.
VERBOSE: The specified Location is 'C:\Users\xxxx\Documents\WindowsPowerShell\Repo' and PackageManagementProvider is 'NuGet'.
VERBOSE: Total package yield:'0' for the specified package 'crwd-hbfw'.
VERBOSE: Repository details, Name = 'LocalModules', Location = 'C:\Users\xxxx\Documents\WindowsPowerShell\Repo'; IsTrusted = 'True'; IsRegistered ='True'.
VERBOSE: Using the provider 'PowerShellGet' for searching packages.
VERBOSE: Using the specified source names : 'LocalModules'.
VERBOSE: Getting the provider object for the PackageManagement Provider 'NuGet'.
VERBOSE: The specified Location is 'C:\Users\xxxx\Documents\WindowsPowerShell\Repo' and PackageManagementProvider is 'NuGet'.
VERBOSE: Total package yield:'0' for the specified package 'crwd-hbfw'.
VERBOSE: Successfully published module 'crwd-hbfw' to the module publish location 'C:\Users\xxxx\Documents\WindowsPowerShell\Repo'. Please allow few minutes for 'crwd-hbfw' to show up in the search results.
 ```

This command creates a new file in your Repo directory using the format:

`$HOME\Documents\WindowsPowerShell\Repo\<module name>.<version>.nupkg`

When using `build.ps1`, the `.nupkg` is written to:

```
$HOME\Documents\WindowsPowerShell\Repo\crwd-hbfw.<version>.nupkg
```

Example: 

```powershell
crwd-hbfw.1.0.1.nupkg
```

You have created your first module and are ready to install it with the following commands.

```powershell
Install-Module -Name <module name> -Repository LocalModules -Verbose -Force -AllowClobber -Scope AllUsers

VERBOSE: Repository details, Name = 'LocalModules', Location = 'C:\Users\xxxx\Documents\WindowsPowerShell\Repo'; IsTrusted = 'True'; IsRegistered ='True'.
VERBOSE: Using the provider 'PowerShellGet' for searching packages.
VERBOSE: Using the specified source names : 'LocalModules'.
VERBOSE: Getting the provider object for the PackageManagement Provider 'NuGet'.
VERBOSE: The specified Location is 'C:\Users\xxxx\Documents\WindowsPowerShell\Repo' and PackageManagementProvider is 'NuGet'.
VERBOSE: Total package yield:'1' for the specified package 'crwd-hbfw'.
VERBOSE: Performing the operation "Install-Module" on target "Version '1.0.1' of module 'crwd-hbfw'".
VERBOSE: The installation scope is specified to be 'AllUsers'.
VERBOSE: The specified module will be installed in 'C:\Program Files\WindowsPowerShell\Modules'.
VERBOSE: The specified Location is 'NuGet' and PackageManagementProvider is 'NuGet'.
VERBOSE: Downloading module 'crwd-hbfw' with version '1.0.1' from the repository 'C:\Users\xxxx\Documents\WindowsPowerShell\Repo'.
VERBOSE: InstallPackageLocal - name='crwd-hbfw', version='1.0.1',destination='C:\Users\xxxx\AppData\Local\Temp\462359926'
VERBOSE: Catalog file 'crwd-hbfw.cat' is not found in the contents of the module 'crwd-hbfw' being installed.
VERBOSE: For publisher validation, current module 'crwd-hbfw' with version '1.0.1' with publisher name ''. Is this module signed by Microsoft: 'False'.
VERBOSE: For publisher validation, using the previously-installed module 'crwd-hbfw' with version '1.0.1' under 'C:\Users\xxxx\Documents\WindowsPowerShell\Modules\crwd-hbfw' with publisher name ''. Is this module signed by Microsoft: 'False'.
VERBOSE: Module 'crwd-hbfw' was installed successfully to path 'C:\Program Files\WindowsPowerShell\Modules\crwd-hbfw\1.0.1'.
```

## List Loaded Modules or (Get-InstalledModule)

> **Note:** The `build.ps1` script includes a smoke test to verify that the module was installed and imported successfully. If you want to verify manually, you can use the following commands.

```powershell
PS > Get-Module

ModuleType Version    Name                                ExportedCommands
---------- -------    ----                                ----------------
Script     2.0.0      crwd-hbfw                           {Format-CrwdHbfw, Get-CrwdHbfw}
Script     1.0        GroupSet                            {BuildResourceCommonParameters, BuildResourceString, GroupSet}
Manifest   3.1.0.0    Microsoft.PowerShell.Management     {Add-Computer, Add-Content, Checkpoint-Computer, Clear-Content...}
Manifest   3.1.0.0    Microsoft.PowerShell.Utility        {Add-Member, Add-Type, Clear-Variable, Compare-Object...}
Binary     1.0.0.1    PackageManagement                   {Find-Package, Find-PackageProvider, Get-Package, Get-PackageProvider...}
Script     1.0.0.1    PowerShellGet                       {Find-Command, Find-DscResource, Find-Module, Find-RoleCapability...} 
...
```

```powershell
PS > Get-InstalledModule

Version    Name                                Repository           Description
-------    ----                                ----------           -----------
5.0.166    AWSPowerShell                       PSGallery            The AWS Tools for Windows PowerShell lets developers and administrators mana...
2.0.0      crwd-hbfw                           LocalModules         CrowdStrike Powershell module for parsing WFP for Falcon Host Based Firewall...
```

*Note: If your new module doesn't import automatically, your may need to run `Import-Module`*

```powershell
Import-Module -Name <module name>
```

```powershell
PS > Get-Module

ModuleType Version    Name                                ExportedCommands
---------- -------    ----                                ----------------
Script     1.0.1      crwd-hbfw                           {Format-CrwdHbfw, Get-CrwdHbfw}
(...)
```

## PowerShell Gallery (PSGallery)

Publishing to PSGallery is handled by `tests\publish.ps1`, which is intentionally separate from `build.ps1` (local-only). The script includes pre-flight checks and a confirmation prompt to prevent accidental releases.

**Do not publish until:**
1. The module has been installed locally via `build.ps1` and verified
2. Integration tests have passed on live Windows hosts with Falcon sensor
3. `ModuleVersion` in `crwd-hbfw.psd1` has been bumped to the intended release version
4. `CHANGELOG.md` has been updated for the release

**Get a NuGet API key:**

* Navigate to https://www.powershellgallery.com/ and sign in
* Click your username dropdown → **API Keys** → **Create**
* Save the key securely — do not commit it to source control

**Dry run (validate without publishing):**

```powershell
.\tests\publish.ps1 -NuGetApiKey 'your-key-here' -WhatIf
```

**Publish (requires typing the version number to confirm):**

```powershell
.\tests\publish.ps1 -NuGetApiKey 'your-key-here'
```

The script will:
1. Verify the manifest and read the version from `crwd-hbfw.psd1`
2. Confirm the version is installed locally
3. Check that the version does not already exist on PSGallery
4. Prompt you to type the version number before publishing

## Testing

Install Pester v5 and run the unit tests (cross-platform, no elevation required):

```powershell
Install-Module -Name Pester -MinimumVersion 5.0 -Force -SkipPublisherCheck
Invoke-Pester -Path .\tests\crwd-hbfw.Tests.ps1 -Output Detailed
```

See `TESTING.md` for integration test instructions (Windows + Administrator + Falcon sensor required).

## If Types and Formats Are not yet available

### Format & Type

```powershell
PS > Update-FormatData -PrependPath '.\crwd.format.ps1xml'
PS > Update-TypeData -PrependPath '.\crwd.types.ps1xml'
```
