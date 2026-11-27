(get-service | where-object { $_.Status -eq "Running" }).count

(get-service | where-object { $_.Status -eq "Stopped" }).count

get-process | Sort-Object CPU -Descending | select-object -First 5

get-process | sort-object WS -Descending | select-object -First 5

get-winevent -LogName "System" | where-object { $_.Level -eq 2 } | sort-object -Descending | select-object -First 5

get-winevent -LogName "System" | where-object { $_.Level -eq 3 } | sort-object -Descending | select-object -First 5

 

