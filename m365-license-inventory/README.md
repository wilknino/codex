# Microsoft 365 License Inventory Demo

An offline PowerShell demo that turns a **synthetic** user export into two reviewable CSV reports: license assignments by SKU and individual user-license assignments. It does not connect to Microsoft 365, request credentials, change a tenant, or estimate savings.

## Files

- `Get-M365LicenseInventory.ps1` — imports the sample CSV and writes summary and detail reports.
- `sample-users.csv` — fictional records using the reserved `example.invalid` domain.

## Run

From PowerShell 7 or Windows PowerShell 5.1, in this directory:

```powershell
./Get-M365LicenseInventory.ps1
```

To use another CSV and output directory:

```powershell
./Get-M365LicenseInventory.ps1 -InputPath ./sample-users.csv -OutputDirectory ./output
```

The source CSV columns are `UserPrincipalName`, `DisplayName`, `AccountEnabled`, and `Licenses`. Put multiple license SKU names in `Licenses` separated by semicolons. The script writes `license-summary.csv` and `user-license-detail.csv` under the output directory.

## Interpretation and limitations

- Disabled accounts with assigned licenses are flagged for an authorized administrator to review; the script does not recommend or perform license removal.
- Assignment counts are not the same as product usage, billing, reclaimable seats, or savings.
- For real customer work, agree scope, access, privacy, retention, and approval in advance; use customer-authorized exports and validate the output with the tenant owner.
- All included records are synthetic. Replace none of them with employer or customer data in a public portfolio.

