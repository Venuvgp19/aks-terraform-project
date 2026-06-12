# Azure Billing Commands Cheat Sheet

## Quick Reference

### View Current Month Usage
```bash
# List all usage for current billing period
az consumption usage list --output table

# Show only costs (no zero-usage items)
az consumption usage list --query "[?pretaxCost!='0']" --output table

# Show top 10 most expensive resources
az consumption usage list --query "sort_by(@, &pretaxCost)[-10:]" --output table
```

### View Specific Time Range
```bash
# Last 7 days
az consumption usage list \
  --start-date $(date -d "7 days ago" +%Y-%m-%d) \
  --end-date $(date +%Y-%m-%d) \
  --output table

# Specific month (June 2026)
az consumption usage list \
  --start-date 2026-06-01 \
  --end-date 2026-06-30 \
  --output table

# Current billing period
az consumption usage list \
  --billing-period-name 202606 \
  --output table
```

### Cost by Resource Group
```bash
# Total cost by resource group
az consumption usage list \
  --query "[?resourceGroup!=null].{RG:resourceGroup, Cost:pretaxCost, Name:instanceName}" \
  --output table

# Sum costs per resource group
az consumption usage list \
  --query "group_by(@, &resourceGroup).{RG:@[0].resourceGroup, Total:sum(@[].pretaxCost)}" \
  --output table
```

### Cost by Resource Type
```bash
# Costs by meter category (VM, Storage, etc.)
az consumption usage list \
  --query "group_by(@, &meterDetails.meterCategory).{Type:@[0].meterDetails.meterCategory, Cost:sum(@[].pretaxCost)}" \
  --output table

# Detailed breakdown by meter
az consumption usage list \
  --query "[].{Date:usageStart, Resource:instanceName, Meter:meterDetails.meterName, Quantity:usageQuantity, Cost:pretaxCost, Currency:pretaxCostCurrency}" \
  --output table
```

### AKS-Specific Costs
```bash
# Filter for AKS-related costs
az consumption usage list \
  --query "[?contains(instanceName, 'aks') || contains(instanceName, 'kubernetes')]" \
  --output table

# VM costs (node pool VMs)
az consumption usage list \
  --query "[?contains(meterDetails.meterCategory, 'Virtual Machines')]" \
  --output table

# Disk costs
az consumption usage list \
  --query "[?contains(meterDetails.meterCategory, 'Storage')]" \
  --output table

# Network costs
az consumption usage list \
  --query "[?contains(meterDetails.meterCategory, 'Bandwidth') || contains(meterDetails.meterCategory, 'Load Balancer')]" \
  --output table
```

### Daily Cost Breakdown
```bash
# Costs per day
az consumption usage list \
  --query "group_by(@, &usageStart).{Date:@[0].usageStart, Cost:sum(@[].pretaxCost)}" \
  --output table

# Running total by day
az consumption usage list \
  --query "sort_by(@, &usageStart).{Date:usageStart, Cost:pretaxCost, Resource:instanceName}" \
  --output table
```

### Export to File
```bash
# Export to CSV (for Excel analysis)
az consumption usage list --output json > billing_data.json

# Pretty formatted JSON
az consumption usage list --output json | jq '.' > billing_pretty.json

# CSV format
az consumption usage list \
  --query "[].{Date:usageStart, Resource:instanceName, RG:resourceGroup, Meter:meterDetails.meterName, Quantity:usageQuantity, Cost:pretaxCost}" \
  --output tsv > billing.tsv
```

### Budget & Alerts
```bash
# List budgets
az consumption budget list --output table

# Show budget details
az consumption budget show --name "MyBudget"

# Create budget alert ($50/month)
az consumption budget create \
  --budget-name "AKS-Free-Tier-Budget" \
  --category cost \
  --amount 50 \
  --time-grain monthly \
  --start-date 2026-06-01 \
  --end-date 2027-06-01

# Check forecast
az consumption usage list \
  --query "sum(@[].pretaxCost)" \
  --output tsv
```

### Check Quotas & Limits
```bash
# VM core quota per region
az vm list-usage --location eastus --output table

# All quotas for subscription
az network list-usages --location eastus --output table

# Storage quota
az storage account show-usage --location eastus --output table
```

### Account & Subscription Info
```bash
# Show subscription details
az account show --output table

# List all subscriptions
az account list --output table

# Show billing account
az billing account list --output table

# Show enrollment accounts (EA customers)
az billing enrollment-account list --output table
```

### PowerShell (Windows) Examples
```powershell
# Get current month usage
az consumption usage list --output table

# Get specific date range
$startDate = (Get-Date).AddDays(-7).ToString("yyyy-MM-dd")
$endDate = (Get-Date).ToString("yyyy-MM-dd")
az consumption usage list --start-date $startDate --end-date $endDate --output table

# Calculate total cost
$usage = az consumption usage list --output json | ConvertFrom-Json
$totalCost = ($usage | Measure-Object -Property pretaxCost -Sum).Sum
Write-Output "Total Cost: $`$$totalCost"

# Top 5 expensive resources
$usage | Sort-Object pretaxCost -Descending | Select-Object -First 5 | 
  Format-Table instanceName, resourceGroup, meterDetails, pretaxCost
```

## Common Filters

| Filter | Command |
|--------|---------|
| By date | `--start-date 2026-06-01 --end-date 2026-06-30` |
| By resource group | `--query "[?resourceGroup=='aks-free-tier']"` |
| By resource type | `--query "[?contains(instanceName, 'aks')]"` |
| Non-zero costs | `--query "[?pretaxCost!='0']"` |
| Sort by cost | `--query "sort_by(@, &pretaxCost)"` |
| Reverse sort | `--query "sort_by(@, &pretaxCost)[-5:]"` |

## Output Formats

| Format | Use Case |
|--------|----------|
| `table` | Human-readable console output |
| `json` | Scripting, jq processing |
| `tsv` | Excel import |
| `yaml` | Configuration files |

## Cost Analysis Script

```powershell
# Save as check_costs.ps1
$usage = az consumption usage list --output json | ConvertFrom-Json

Write-Output "=== AZURE COST SUMMARY ==="
Write-Output ""

# Total cost
$total = ($usage | Measure-Object -Property pretaxCost -Sum).Sum
Write-Output "Total Cost (Current Period): $`$$([math]::Round($total, 2))"

# By resource group
Write-Output "`nCost by Resource Group:"
$usage | Group-Object resourceGroup | ForEach-Object {
    $rgTotal = ($_.Group | Measure-Object pretaxCost -Sum).Sum
    Write-Output "  $($_.Name): $`$$([math]::Round($rgTotal, 2))"
}

# By meter category
Write-Output "`nCost by Meter Category:"
$usage | Group-Object { $_.meterDetails.meterCategory } | ForEach-Object {
    $catTotal = ($_.Group | Measure-Object pretaxCost -Sum).Sum
    Write-Output "  $($_.Name): $`$$([math]::Round($catTotal, 2))"
}

# Top 5 resources
Write-Output "`nTop 5 Most Expensive Resources:"
$usage | Sort-Object pretaxCost -Descending | Select-Object -First 5 | 
    ForEach-Object {
        Write-Output "  $($_.instanceName): $`$$($_.pretaxCost)"
    }

# Daily breakdown
Write-Output "`nDaily Costs:"
$usage | Group-Object usageStart | ForEach-Object {
    $dayTotal = ($_.Group | Measure-Object pretaxCost -Sum).Sum
    Write-Output "  $($_.Name): $`$$([math]::Round($dayTotal, 2))"
}
```

## Important Notes

1. **Permissions:** You need "Billing Reader" or "Contributor" role to see usage data
2. **Delay:** Usage data may have 24-hour delay
3. **Currency:** Costs shown in subscription currency (usually USD)
4. **Tax:** Pre-tax costs shown; actual bill includes tax
5. **Free Tier:** Free usage still appears in list with $0 cost

## Troubleshooting

```bash
# Permission denied?
# -> Ask admin to assign "Billing Reader" role

# No data returned?
# -> Wait 24 hours for first usage to appear
# -> Check if using correct subscription

# Command not found?
# -> Install azure-cli: winget install Microsoft.AzureCLI
```

---

**Quick Check Command:**
```bash
az consumption usage list --query "[].{Resource:instanceName, Cost:pretaxCost}" --output table
```