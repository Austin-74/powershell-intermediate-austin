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

create a copy of the original JSON file. open copied file by clicking it 
when adding or removing information first check the headings and number of collumns
be sure to add info in the correct column and row

• Description of input files and generated reports
 •input files
 toolkit-config.json
 employee-updates.csv - changes account information of users  
 new-employees.csv - has new users to add and contains all info 

generated reports 
o Reports
▪ onboarding-report.csv - imports csv/creates username,email adds user to group/department/OU      
▪ employee-updates-report.csv - updates user profile properties, verifies and reports changes made/not made 
▪ offboarding-report.csv  -   lists user, displays info name,group,status,date,before/after
▪ disabled-users.csv -     lists disables accounts
▪ incomplete-users.csv  -  lists users and shows what is missing from account info 
▪ empty-groups.csv -       lists accounts and displays the missing inf. department,emailaddress,officephone
▪ computer-inventory.csv   -   list of computers with Operating system 
▪ ad-audit-summary.Json    - amount total in Domain,MissingSecurityGroup,Users,Enabledusers,Disabledusers,Computers,Date,IncompleteUsers
▪ disk-report.csv          - shows available disk space free/total
▪ windows-health-check.txt - shows current system info,services,processes,logs

• Known limitations
use active directory ADUC
requires the correct files 
permissions to execute script
sometimes creates duplicate rows of report

