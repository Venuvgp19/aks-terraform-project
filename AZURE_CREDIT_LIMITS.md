# Azure Credit Limit Commands - Prevent Billing to Card

## 1. Check Current Subscription & Credit

```bash
# List subscriptions with credit info
az account list --output table

# Show detailed subscription info (includes spending limit)
az account show --output json | grep -E "id|name|state|user"

# Alternative: Get subscription ID
az account show --query "{Name:name, ID:id, State:state, Tenant:tenantId}" --output table
```

## 2. Check Credit Balance & Usage

```bash
# Check current credit balance (for free trial)
az billing balance show --output table 2>/dev/null || echo "No access or not applicable"

# List all enrollments (EA customers)
az billing enrollment-account list --output table 2>/dev/null || echo "Not an EA account"

# Check marketplace charges (sometimes hidden)
az consumption marketplace list --output table 2>/dev/null | head -20 || echo "No marketplace charges"
```

## 3. Check Spending Limit (CRITICAL!)

```bash
# Get subscription details including spending limit
az account show --output json | python3 -c "import sys,json; d=json.load(sys.stdin); print('Subscription:', d['name']); print('State:', d['state']); print('Type:', d.get('subscriptionPolicies', {}).get('spendingLimit', 'N/A'))" 2>/dev/null || echo "Run Python check below"

# Alternative without Python
az account show --query "{Name:name, ID:id, State:state}" --output table
```

**You need to verify in Portal that spending limit is ON:**
- Portal > Cost Management + Billing > Subscriptions > [Your Sub] > Spending limit
- Should say: **"$0"** or **"On"**

## 4. Set Up Budget Alerts (RECOMMENDED)

```bash
# Create budget at $50 (get alert when you spend $50 of $200)
az consumption budget create \
  --budget-name "FreeTierBudget" \
  --category cost \
  --amount 50 \
  --time-grain monthly \
  --start-date $(date +%Y-%m-01) \
  --end-date $(date -d "+12 months" +%Y-%m-01 2>/dev/null || date -v+12m +%Y-%m-01)

# Add email notification at 80%
az consumption budget create \
  --budget-name "FreeTierBudget" \
  --category cost \
  --amount 50 \
  --time-grain monthly \
  --start-date $(date +%Y-%m-01) \
  --end-date $(date -d "+12 months" +%Y-%m-01) \
  --notifications \
    "{\"notification1\":{\"enabled\":true,\"operator\":\"GreaterThan\",\"threshold\":80,\"contactEmails\":[\"YOUR-EMAIL@example.com\"]}}"
```

## 5. Check Current Usage

```bash
# Total cost this month
az consumption usage list --query "sum(@[].pretaxCost)" --output tsv

# Daily breakdown
START_DATE=$(date -d "30 days ago" +%Y-%m-%d 2>/dev/null || date -v-30d +%Y-%m-%d)
END_DATE=$(date +%Y-%m-%d)
az consumption usage list \
  --start-date "$START_DATE" \
  --end-date "$END_DATE" \
  --query "[].{Date:usageStart, Cost:pretaxCost, Resource:instanceName}" \
  --output table | head -20

# Cost by meter category
az consumption usage list \
  --start-date "$START_DATE" \
  --end-date "$END_DATE" \
  --query "[].{Category:meterDetails.meterCategory, Cost:pretaxCost}" \
  --output table | sort | uniq -c | sort -nr
```

## 6. Prevent Charges - Key Actions

### A. Verify Spending Limit is ON
```bash
# List all subscriptions with details
az account list --all --output json | python3 -c "
import sys, json
subs = json.load(sys.stdin)
for s in subs:
    print(f\"Name: {s['name']}\")
    print(f\"ID: {s['id']}\")
    print(f\"State: {s['state']}\")
    print(f\"Type: {s.get('user', {}).get('type', 'N/A')}\")
    print('---')
" 2>/dev/null
```

### B. Set Low Budget Alert
```bash
# Create $1 budget to get immediate alerts
az consumption budget create \
  --budget-name "SafetyBudget" \
  --category cost \
  --amount 1 \
  --time-grain monthly \
  --start-date $(date +%Y-%m-01)
```

### C. Check for Resources That Cost Money
```bash
# List ALL resources (check what's running)
az resource list --query "[].{Name:name, Type:type, RG:resourceGroup, Location:location}" --output table | sort -k2,2

# Check VMs (biggest cost driver)
az vm list -d --query "[].{Name:name, RG:resourceGroup, State:powerState, Size:hardwareProfile.vmSize}" --output table

# Check disks (billable even if unattached)
az disk list --query "[].{Name:name, RG:resourceGroup, Size:diskSizeGb, State:diskState}" --output table

# Check load balancers
az network lb list --query "[].{Name:name, RG:resourceGroup, SKU:sku.name}" --output table

# Check public IPs (Standard SKU costs money)
az network public-ip list --query "[].{Name:name, RG:resourceGroup, SKU:sku.name, IP:ipAddress}" --output table
```

## 7. Emergency Stop Everything

If you want to be 100% sure nothing costs money:

```bash
# List all resource groups
az group list --query "[].{Name:name, Location:location}" --output table

# Delete EVERYTHING in a resource group (IRREVERSIBLE!)
az group delete --name RESOURCE-GROUP-NAME --yes --no-wait

# Or delete ALL resource groups (NUCLEAR OPTION - CAREFUL!)
for rg in $(az group list --query "[].name" -o tsv); do
    echo "Deleting: $rg"
    az group delete --name "$rg" --yes --no-wait
done
```

## 8. Monitor Daily

```bash
# Quick daily check command
alias azure-cost='az consumption usage list --query "sum(@[].pretaxCost)" --output tsv'

# Add to your shell profile (.bashrc or .zshrc)
echo "alias azure-cost='az consumption usage list --query \"sum(@[].pretaxCost)\" --output tsv'" >> ~/.bashrc
```

## 9. What Costs Money vs Free

| Service | Free Tier | Costs Money |
|---------|-----------|-------------|
| B1s VM (750 hrs) | ✅ Free | ❌ |
| Standard_B2s VM | ❌ | ✅ ~$30/month |
| 64 GB Disk | ✅ Free | ❌ |
| 128 GB Disk | ❌ | ✅ ~$5/month |
| AKS Control Plane | ✅ Always Free | ❌ |
| AKS Nodes (B1s) | ✅ Free | ❌ |
| AKS Nodes (D-series) | ❌ | ✅ ~$70/month |
| Load Balancer Basic | ✅ Free | ❌ |
| Load Balancer Standard | ❌ | ✅ ~$20/month |
| Public IP Basic | ✅ Free | ❌ |
| Public IP Standard | ❌ | ✅ ~$3/month |
| Bandwidth (5 GB) | ✅ Free | ❌ |
| Log Analytics | ❌ | ✅ ~$2/GB |

## 10. Quick Safety Checklist

Run this checklist before deploying anything:

```bash
# 1. Verify subscription type
az account show --query "{Name:name, Type:user.type, State:state}" --output table

# 2. Check for existing resources (should be empty)
echo "=== RESOURCES ==="
az resource list --output table | wc -l

# 3. Check current month cost (should be $0 or very low)
echo "=== CURRENT COST ==="
az consumption usage list --query "sum(@[].pretaxCost)" --output tsv

# 4. Check spending limit in portal
# MUST verify: Portal > Subscriptions > [Your Sub] > Spending limit = $0
```

## Important Notes

- **Spending limit is ON by default** for free accounts
- When $200 credit runs out, services **STOP** (not deleted)
- You get **email notification** at 50%, 75%, 90%, 100%
- **Never click "Upgrade"** unless you want to pay
- **Prepaid cards may not work** for signup
- Some banks block Azure - call your bank if card fails

## If You See Charges

1. Check what's running: `az resource list --output table`
2. Delete unnecessary resources
3. Create support ticket: Portal > Help + Support > New Ticket > Billing
4. Explain it was accidental - Microsoft often refunds first-time mistakes

## Need More Help?

- **Azure Billing:** [azure.microsoft.com/support/options](https://azure.microsoft.com/support/options)
- **Cost Management:** [docs.microsoft.com/azure/cost-management-billing](https://docs.microsoft.com/azure/cost-management-billing)
- **Free Tier FAQ:** [azure.microsoft.com/free/free-account-faq](https://azure.microsoft.com/free/free-account-faq)
