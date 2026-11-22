$users = import-Csv "C:\Users\student\Downloads\newemployees.csv"

#sets password
$defaultPassword = ConvertTo-SecureString "P@ssword" -AsPlainText -Force

#adds user/info
foreach ($user in $users) {
   $firstname = $user.firstname
   $lastname = $user.lastname
   $department = $user.department
   
   #sets organizational unit
   $ou = "OU=$department,OU=Departments,DC=nwtc,DC=local"


   #profile login name
   $samAccountName = $firstname.Substring(0,1) + $lastname + "1"
   
   
   

   
   
       
   $upn = "$samAccountName@nwtc.local"
   

   New-ADUser `
       -GivenName $FirstName `
       -Surname $LastName `
       -Name "$FirstName $LastName" `
       -DisplayName "$FirstName $LastName" `
       -SamAccountName $samAccountName `
       -userPrincipalName $upn `
       -Department $department `
       -Path $ou `
       -AccountPassword $defaultPassword `
       -Enable $true
 
       
  
    $GroupName = $department + "_users"  
    Add-ADGroupMember `
      -Identity $GroupName `
      -Members $samAccountName
}

 
 