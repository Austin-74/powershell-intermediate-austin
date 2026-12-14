

$configPath = "C:\Users\student\Downloads\toolkit-config (1).json"

$config = Get-Content -Path $configPath -Raw | ConvertFrom-Json

Write-Host "Config file: $configPath"
Write-Host "Organization from config: $($config.Organization)"
$config.Organization
$config.EmailDomain
$config.Departments | Select-Object -ExpandProperty Name
$config.Departments | Where-Object { $_.Name -eq "IT" } | Select-Object -ExpandProperty Group
$config.HealthCheck.ProcessCount
$config.HealthCheck.MinimumFreeDiskPercent

function Show-ToolkitMenu {
    Write-Host "System Admin Toolkit loaded" -ForegroundColor Blue
    Write-Host "Organization: $($config.Organization)" -ForegroundColor Green
    Write-Host "Administrator: $env:USERNAME" -ForegroundColor Green
    Write-Host "Date: $(Get-Date -Format 'MM/dd/yyyy')" -ForegroundColor Green

    Write-Host "ACTIVE DIRECTORY ADMINISTRATION" -ForegroundColor Blue
    Write-Host "[1]Onboard New Employees" -ForegroundColor Green
    Write-Host "[2]Update Existing Employees" -ForegroundColor Green
    Write-Host "[3]Offboard an Employee" -ForegroundColor Green
    Write-Host "[4]Generate Active Directory Audit" -ForegroundColor Green

    Write-Host "WINDOWS SYSTEM ADMINISTRATION" -ForegroundColor Blue
    Write-Host "[5]Generate-DiskUsageReport" -ForegroundColor Green
    Write-Host "[6]WindowsHealth-Audit" -ForegroundColor Green

    Write-Host "[0]Exit Toolkit" -ForegroundColor Red
}
 
function import-OnboardNewEmployees {
    Write-Host "Onboarding employee" -ForegroundColor Cyan
    $csvPath = Read-Host "Enter the CSV path for new employee data"
    if (-not (Test-Path -Path $csvPath)) {
        Write-Host "CSV file path error: $csvPath" -ForegroundColor Red
        return
    }
    $newEmployee = @(Import-Csv -Path $csvPath)
    Write-Host "New employee data loaded" -ForegroundColor Green

    
    #create a list of valid departments from the config file

    $Departments = $config.Departments | Select-Object -ExpandProperty Name
    #report onboard
    $onboardreport = @()

    foreach ($employee in $newEmployee) {
        Write-Host "Onboarding employee: $($employee.FirstName) $($employee.LastName)" -ForegroundColor Cyan
        
       if(-not $employee.FirstName -or -not $employee.LastName -or -not $employee.Department -or -not $employee.Title) {
            Write-Host "Missing info: $($employee | Out-String)" -ForegroundColor Red

            $onboardreport += [PSCustomObject]@{
                Username = ""
                Department = $employee.Department
                Email = ""
                Result = "Missing info"
            }
            
            continue
       }
        
        $department = $employee.Department
        
        if (-not ($Departments -contains $department)) {
            Write-Host "Invalid department: $($employee.FirstName) $($employee.LastName)." -ForegroundColor Red
            $onboardreport += [PSCustomObject]@{
                Username = ""
                Department = $department
                Email = ""
                Result = "Invalid department"
            }
            continue
        }

    
        
        #make username and email
        $uname = ($employee.FirstName.Substring(0,1) + $employee.LastName).ToLower()
        #make email address
        $email = ($employee.FirstName + "." + $employee.LastName + "@" + $config.EmailDomain).ToLower()
          #check if user already exists
        $userexists = Get-ADUser -Filter "SamAccountName -eq '$uname'" -ErrorAction SilentlyContinue
        if ($userexists) {
            Write-Host "User already exists: $uname" -ForegroundColor Yellow
            $onboardreport += [PSCustomObject]@{
                Username = $uname
                Department = $employee.Department
                Email = $email
                Result = "User already exists"
            }
            continue
        }
        
        #prompt user for password at login
        $passwordprompt = Read-Host "Enter password to login for $uname" -AsSecureString 

        #check department group/info from file
        $setdepartment = $config.Departments | Where-Object { $_.Name -eq $department } 

        #ou and security group
        $ou = $setdepartment.OU
        $group = $setdepartment.Group

        #user email address
        $emailaddress = $email

        #create the new user
        New-ADUser -Name "$($employee.FirstName) $($employee.LastName)" -GivenName $employee.FirstName -Surname $employee.LastName -SamAccountName $uname -UserPrincipalName $emailaddress -EmailAddress $emailaddress -AccountPassword $passwordprompt -Enabled $true -Path $ou -Title $employee.Title -Department $employee.Department -ChangePasswordAtLogon $true -ErrorAction SilentlyContinue

           #verify user creation
           $checkuser = Get-ADUser -Identity $uname -ErrorAction SilentlyContinue
           if ($checkuser) {
               Write-Host "User created: $uname" -ForegroundColor darkgreen
               #add user to group
               Add-ADGroupMember -Identity $group -Members $uname -ErrorAction SilentlyContinue
               #verify group membership
                $checkgroup = Get-ADPrincipalGroupMembership -Identity $uname | Where-Object { $_.Name -eq $group }
           
            
                 if ($checkgroup) {
                     Write-Host "User $uname added to group $group" -ForegroundColor darkgreen
                     $onboardreport += [PSCustomObject]@{
                        Username = $uname
                        Department = $employee.Department
                        Email = $email
                        Result = "User created"
                     }
                 }
                 else {
                     Write-Host "User $uname not added to group $group" -ForegroundColor Red
                        $onboardreport += [PSCustomObject]@{
                            Username = $uname
                            Department = $employee.Department
                            Email = $email
                            Result = "User not added to group"
                                                     }
                                               }
                                            } 
                                               else {
                   Write-Host "User creation failed for $uname" -ForegroundColor Red
                     $onboardreport += [PSCustomObject]@{
                            Username = $uname
                            Department = $employee.Department
                            Email = $email
                            Result = "User creation failed"
                      }
                  }



    }
     $exportreport = Join-Path $PSScriptRoot $config.ReportDirectory
     $onboardreport | Export-Csv  "$exportreport\Onboarding-Report.csv" -NoTypeInformation


    
}

function Update-ExistingEmployee {
    Write-Host "Update employee" -ForegroundColor Cyan
    #new info for update
    $csvPath = Read-Host "Enter the CSV path for update"
    if (-not (Test-Path -Path $csvPath)) {
        Write-Host "Input correct path: $csvPath" -ForegroundColor Red
        return
    }
    $updatedusers = @(Import-Csv -Path $csvPath)
    $updateduserreport = @()
    foreach ($user in $updatedusers) {
        $updateduser = Get-ADUser -Identity $user.Username -Properties Title, OfficePhone -ErrorAction SilentlyContinue
        if ($updateduser) { Set-ADUser $user.Username -Title $user.Title -OfficePhone $user.OfficePhone -ErrorAction SilentlyContinue
            Write-Host "updated: $($user.Username)"
            #update
            $updateduser = Get-ADUser -Identity $user.Username -Properties Title, OfficePhone -ErrorAction SilentlyContinue
            if ($updateduser.Title -eq $user.Title -and $updateduser.OfficePhone -eq $user.OfficePhone) {
                Write-Host "Updated $($user.Username)" -ForegroundColor Green
                $updateduserreport += [PSCustomObject]@{
                    Username = $user.Username
                    Title = $user.Title
                    OfficePhone = $user.OfficePhone
                    Result = "Update successful"
                }
            }
            else {
                Write-Host "Update failed for $($user.Username)" -ForegroundColor Red
                $updateduserreport += [PSCustomObject]@{
                    Username = $user.Username
                    Title = $user.Title
                    OfficePhone = $user.OfficePhone
                    Result = "did not update"
                }
            }
        }    
            else {
                Write-Host "no user named: $($user.Username)" -ForegroundColor Red
                $updateduserreport += [PSCustomObject]@{
                    Username = $user.Username
                    Title = $user.Title
                    OfficePhone = $user.OfficePhone
                    Result = "User not found"
                  
                 }
             
            }
         }
      $exportreport = Join-Path $PSScriptRoot $config.ReportDirectory
        $updateduserreport | Export-Csv  "$exportreport\employee-updates-report.csv" -NoTypeInformation
}

function GenerateADAudit {
    Write-Host "ADAudit" -ForegroundColor Green
    #directory
    $reportDirectory = Join-Path $PSScriptRoot $config.ReportDirectory
     if (-not(Test-Path $reportDirectory)){ New-Item -ItemType Directory -Path $reportDirectory -Force | Out-Null}

    #disabled accounts
    $disuser = Get-ADUser -Filter 'Enabled -eq $false' -Properties Department
    #report
    $disuser | Select-Object SamAccountName, Name, Department | Export-Csv "$reportDirectory\disabled-users.csv" -NoTypeInformation
    Write-Host "user report made"
    #incomplete user
    $inuser = Get-ADUser -Filter * -Properties Department, EmailAddress, OfficePhone
    $inusers = @()
    foreach ($user in $inuser) {
         $missinfo = ""
         if (-not $user.Department) { $missinfo += "Department "}
          if (-not $user.EmailAddress) {$missinfo += "EmailAddress "}
          if(-not $user.OfficePhone) {$missinfo += "OfficePhone "}
           if ($missinfo -ne "") {$inusers += [PSCustomObject]@{Username = $user.SamAccountName
            MissingProperties = $missinfo.Trim()}
        }
}

    #report
    $inusers | Export-Csv "$reportDirectory\incomplete-users.csv" -NoTypeInformation
    #check empty groups

    $gcheck = Get-ADGroup -Filter 'GroupCategory -eq "Security"'
    $nogroup = @()
    foreach ($group in $gcheck){
        $guser = Get-ADGroupMember -Identity $group
        if(-not $guser){
            $nogroup += [PSCustomObject]@{
                GroupName = $group.Name}
                
            
        }
    }#report group user status
    $nogroup | Export-Csv "$reportDirectory\empty-groups.csv" -NoTypeInformation

    $pc = Get-ADComputer -Filter * -Properties OperatingSystem
    $pc | Select-Object Name, OperatingSystem | Export-Csv "$reportDirectory\computer-inventory.csv" -NoTypeInformation
    #ad summary 
    $domain = Get-ADDomain
    $enabledusers = Get-ADUser -Filter 'Enabled -eq $true'
    $adsum = @{
        Date = Get-Date -Format "yyyy-MM-dd"
        Domain = $domain.DNSRoot
        Users = @($inuser).Count
        Enabledusers = @($enabledusers).Count
        Disabledusers = @($disuser).count
        IncompleteUsers = @($inusers).Count
        MissingSecurityGroup = @($nogroup).Count
        Computers = @($pc).Count
    }
    #JSON report
    $adsum | ConvertTo-Json | Set-Content "$reportDirectory\ad-audit-summary.json"

    
    
}

function Offboard { 
    Write-Host "Offboard Employee" -ForegroundColor DarkBlue
    #username
    $removeuser = Read-Host "user offboarded"
    $offboardreport = @()
    #check
    $verify = Get-ADUser -Identity $removeuser -Properties Department, Enabled -ErrorAction SilentlyContinue
    if ($verify) {
        Write-Host "Name: $($verify.Name)"
        Write-Host "Department: $($verify.Department)"
        Write-Host "Enabled: $($verify.Enabled)"
        $groups = Get-ADPrincipalGroupMembership -Identity $removeuser
        Write-Host "Membership:"
        $groups | Select-Object -ExpandProperty Name
        $proceed = Read-Host "offboard employee (Y/N)"
        if ($proceed -eq "Y") {
         Disable-ADAccount -Identity $removeuser

            $userlookup = Get-ADUser -Identity $removeuser -Properties Enabled
            if (-not $userlookup.Enabled) {
                Write-Host "success" -ForegroundColor Green
                  $offboardreport += [PSCustomObject]@{
                  Username = $removeuser
                  Department = $verify.Department
                  Previous = $verify.Enabled
                  Current = $userlookup.Enabled
                   Group = $groups.Name -join "'"
                   Date = Get-Date
            }
        }
            else {
                Write-Host "unsuccessfull" -ForegroundColor DarkRed
            }
        }
        else { Write-Host "Cancelled" -ForegroundColor Red }

            
         
        
            


        

    }
    else {
        Write-Host "Unable to Find: $removeuser" -ForegroundColor Red
    }
    
    $offboardreport += [PSCustomObject]@{
        Username = $removeuser
        Department = $verify.Department
        Previous = $verify.Enabled
        Current = $userlookup.Enabled
        Group = $groups.Name -join "'"
        Date = Get-Date

    }
    $exportoffboardedreport = Join-Path $PSScriptRoot $config.ReportDirectory 
    $offboardreport | Export-Csv "$exportoffboardedreport\offboarding-report.csv" -NoTypeInformation


}

function WindowsHealthAudit {

    param (
    [string]$ReportPath = "C:\WindowsHealthAuditReport.txt",
    [int]$ProcessCount = $config.HealthCheck.ProcessCount,
    [int]$EventCount = $config.HealthCheck.EventCount
)
    #report directory/create if not exist
       $reportDirectory = Join-Path $PSScriptRoot $config.ReportDirectory
    if (-not (Test-Path -Path $reportDirectory)) {
        New-Item -ItemType Directory -Path $reportDirectory -Force | Out-Null
    }
      #file path
    $reportFile = Join-Path $reportDirectory "Windows-health-check.txt"

       #report header
       "Windows report" | set-content -path $reportFile
       "Computer: $env:COMPUTERNAME" | add-content -path $reportFile
       "Date: $(Get-Date -Format 'MM/dd/yyyy')" | add-content -path $reportFile




    Write-Host "Running Windows Health Audit..." -ForegroundColor Magenta

    $os = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
    $uptime = (Get-Date) - $os.LastBootUpTime

    Write-Host "System" -ForegroundColor Cyan
    Write-Host "Computer: $env:COMPUTERNAME"
    Write-Host "Operating system: $($os.Caption)"
    Write-Host "Uptime: $($uptime.Days) days, $($uptime.Hours) hours"
    Write-Host "Memory: $([math]::Round($os.FreePhysicalMemory / 1MB, 2)) GB free of $([math]::Round($os.TotalVisibleMemorySize / 1MB, 2)) GB"

    $services = @(Get-CimInstance -ClassName Win32_Service -ErrorAction Stop)

    Write-Host "Services" -ForegroundColor Cyan

$services |
    Select-Object Name, State, StartMode |
    Format-Table -AutoSize

    "Services" | add-content -path $reportFile
  
    $services |
    Select-Object Name, State, StartMode | Format-Table -AutoSize | Out-String | add-content -path $reportFile
       

    $processes = @(Get-Process -ErrorAction Stop)

    Write-Host "Top 5 processes by CPU time (seconds)" -ForegroundColor Cyan

    $processes |
        Where-Object { $null -ne $_.CPU } |
        Sort-Object CPU -Descending |
        Select-Object -First $ProcessCount Name, Id, @{Name = "CPU Time (s)"; Expression = { [math]::Round($_.CPU, 1) } } |
        Format-Table -AutoSize
       
        "Processes by CPU time" | add-content -path $reportFile
          $processes |
        Where-Object { $null -ne $_.CPU } | sort-Object CPU -Descending |
        Select-Object -First $ProcessCount Name, Id, @{Name = "CPU Time (s)"; Expression = { [math]::Round($_.CPU, 1) } } |
        Format-Table -AutoSize | Out-String | add-content -path $reportFile

    Write-Host "Top 5 processes by memory (MB)" -ForegroundColor Cyan

    $processes |
        Sort-Object WorkingSet64 -Descending |
        Select-Object -First $ProcessCount Name, Id, @{Name = "Memory (MB)"; Expression = { [math]::Round($_.WorkingSet64 / 1MB, 1) } } |
        Format-Table -AutoSize
     
     Write-Host "Scheduled Tasks" -ForegroundColor Cyan

     "tasks ready" | add-content -path $reportFile

     $tasks = Get-ScheduledTask | Where-Object { $_.State -eq 'Ready' } 
     $tasks | Select-Object TaskName, State, LastRunTime, NextRunTime | Format-Table -AutoSize | Out-String | add-content -path $reportFile


    foreach ($level in @(2, 3)) {

        $label = if ($level -eq 2) { "Errors" } else { "Warnings" }

        Write-Host "Latest 5 System Log $label" -ForegroundColor Cyan

        "Newest Log $label" | Add-Content $reportFile

        $events = Get-WinEvent -FilterHashtable @{
            LogName = "System"
            Level = $level
        } -MaxEvents $EventCount -ErrorAction SilentlyContinue

        if ($events) {
            $events |
                Select-Object TimeCreated, Id, ProviderName, Message |
                Format-Table -Wrap -AutoSize | Out-String | add-content -path $reportFile
        }
        else {
            Write-Host "No $label events found." -ForegroundColor Yellow
        }
    } 
}
function Get-Generate-DiskUsageReport {
   param (
    [string]$ComputerName = $env:COMPUTERNAME
   )
    Write-Host "Generating Disk Usage Report..." -ForegroundColor Cyan

    $drives = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DriveType=3" -ComputerName $ComputerName

    $report = @()

    foreach ($drive in $drives) {

    $freePercent = ($drive.FreeSpace / $drive.Size) * 100

    $report += [PSCustomObject]@{
        Drive = $drive.DeviceID
        UsedSpaceGB = [math]::Round(($drive.Size - $drive.FreeSpace) / 1GB, 2)
        FreeSpaceGB = [math]::Round($drive.FreeSpace / 1GB, 2)
        TotalSpaceGB = [math]::Round($drive.Size / 1GB, 2)
        FreeSpacePercent = [math]::Round($freePercent, 2)
    }
}

     $FreeDiskPercent = $config.HealthCheck.MinimumFreeDiskPercent
    
     foreach ($drive in $report) {
        if ($drive.FreeSpacePercent -lt $FreeDiskPercent) {
            Write-Host "WARNING: Drive $($drive.Drive) has low free space: $($drive.FreeSpacePercent)% remaining." -ForegroundColor Red
        }
    }
    $report | Format-Table -AutoSize

    # Save the report to a file
    $reportDirectory = Join-Path $PSScriptRoot $config.ReportDirectory
    if (-not (Test-Path -Path $reportDirectory)) {
        New-Item -ItemType Directory -Path $reportDirectory -Force | Out-Null
    }

    $csvPath = Join-Path $reportDirectory "Disk-Report.csv"
    $report | Export-Csv -Path $csvPath -NoTypeInformation
    Write-Host "Disk Usage Report Generated" -ForegroundColor Green  
}

# MENU 

do {
    Show-ToolkitMenu
    $SELECT = Read-Host "CHOOSE AN OPTION"

    switch ($SELECT) {
        "1" { import-OnboardNewEmployees }
        "2" { Update-ExistingEmployee }
        "3" { Offboard Employee }
        "4" { GenerateADAudit }
        "5" { Get-Generate-DiskUsageReport }
        "6" {WindowsHealthAudit}
        "0" { Write-Host "CLOSING Toolkit..." -ForegroundColor Yellow }
        default { Write-Host "SELECT VALID OPTION." -ForegroundColor Red }
    }

} until ($SELECT -eq "0")
