

Test                                                Expected result                    Actual result       pass/fail status,
Valid menu selection                                Correct function executes          functions           pass
Invalid menu selection                              Menu remains usable                asks again          pass
Valid onboarding CSV                                Employee accounts created          same                pass
Duplicate employee                                  Existing account skipped           yes                 pass
Invalid department                                  Employee record skipped            yes                 pass
Missing CSV file                                    Informative message displayed      yes                 pass
Valid employee update                               Account properties updated         yes                 pass
Nonexistent employee                                Informative message displayed      same                pass
Employee offboarding                                Account disabled                   same                pass
Active Directory audit                              CSV and JSON reports generated     yes                 pass
Disk usage report                                   Disk information and threshold status reported         pass
Windows health audit                                Readable report generated          yes                 pass
Modified JSON configuration                         Toolkit behavior changes           yes                 pass

