# Active Directory Group Review Demo

Offline PowerShell demonstration using a synthetic export. It creates a human-review CSV for group memberships, including a flag where a disabled account still appears in a group and where privileged groups need an owner review.

It does not connect to Active Directory and never changes users or group membership. The sample includes fictional names and `example.invalid` identities only.

## Run

```powershell
./Get-ADGroupReview.ps1
```

Input columns: `GroupName`, `MemberName`, `MemberType`, `AccountEnabled`, `IsPrivilegedGroup`. Output is `group-membership-review.csv` under `output` by default.

## Limitations

This demonstrates report shaping only. It is not an access certification, a complete nested-group analysis, or proof that a user has effective access to a resource. In real work, confirm the export source, nested group handling, owner, review period, and approved change process with the customer.

