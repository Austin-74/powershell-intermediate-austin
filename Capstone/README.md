• Windows Toolkit purpose
uses PowerShell to create, offboard, update, check disk space and create reports of results into csv file


• System requirements
   windows PC
     PowerShell
       access permissions
       ps1 file script

• Instructions for executing the toolkit
download file containing toolkit
Open PowerShell
in directory/ file location 
run script/ps1 file
enter in PowerShell cli ./toolkit-4.ps1


 
• Description of available functions

Menu option	                           Function Description

[1]Onboard New Employees               |imports/use csv file to create users/add to groups
[2]Update Existing Employees           |updates user info using the csv file 
[3]Offboard an Employee                |offboards/disables a user after you enter username 
[4]Generate Active Directory Audit     |creates a csv report for disabled,total,no group,total computers and JSON report summary 
[5]Generate-DiskUsageReport            |gets the disk space total/free and puts it in a csv report 
[6]WindowsHealth-Audit                 |checks/collects system info services/tasks/logs/processes and puts it in csv file report
[0]exit toolkit                        |stops/exits ps1 script




• Instructions for modifying the JSON configuration



• Description of input files and generated reports



• Known limitations
