# Evidence folder

Put only your own screenshots and sanitized outputs here. Do not add private keys, passwords, AWS access keys, account secrets or unredacted personal data.

Recommended filenames:

1. `01-vpc-cidrs.png` — both VPCs and non-overlapping CIDRs.
2. `02-subnets-route-associations.png` — all three subnet associations.
3. `03-security-groups.png` — scoped SSH and ICMP inbound rules.
4. `04-ec2-inventory.png` — three instances; App-A/App-B public IPv4 fields empty.
5. `05-baseline-ping-failed.png` — App-A to App-B before peering.
6. `06-peering-active.png` — active peering ID and both VPC IDs.
7. `07-route-tables.png` — forward and return routes.
8. `08-forward-ping-success.png` — App-A to App-B.
9. `09-reverse-ping-success.png` — App-B to App-A.
10. `10-ssh-app-b-proxyjump.png` — SSH session through bastion.
11. `11-controlled-failure.png` — ping fails after temporarily removing only the App-B ICMP rule.
12. `12-recovery.png` — ping succeeds after restoring the rule.
13. `13-cleanup.png` — lab resources removed.

Create a final PDF report named `AnshulPandey_EWB_VPC_Peering.pdf` (or the exact filename requested by your instructor). Add actual resource IDs, Region, dates, explanation, screenshots and cleanup evidence. Do not represent expected results as completed results.
