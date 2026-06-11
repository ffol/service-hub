# Azure Service Bus Premium (Private Networking + CMK + Entra-Only Auth) - Bicep

This folder deploys Azure Service Bus Namespace with:
- Premium SKU
- Messaging units set by parameter (default 1)
- Existing target resource group (subscription-scope entrypoint)
- Private Endpoint in workload resource group
- Private DNS zone integration using an existing DNS zone resource ID (hub subscription supported)
- Customer-managed key (CMK) encryption via existing Key Vault key
- Zone redundancy enabled (HA)
- Microsoft Entra-only auth (`disableLocalAuth = true`)
- Entra admin access by assigning `Azure Service Bus Data Owner` to the deployment identity (or a provided principal)

## Files
- `main.bicep`: Subscription-scope entrypoint that targets an existing workload resource group.
- `servicebus.rg.bicep`: Resource-group-scope module with namespace, role assignment, private endpoint, and DNS zone group.
- `main.bicepparam`: Parameter values (anonymized placeholders for public sharing).

## Prerequisites
- Azure CLI installed and logged in.
- Access to deploy at subscription scope.
- Existing resources:
  - Workload resource group (same one used for PostgreSQL deployment)
  - Subnet for private endpoint placement
  - Centralized private DNS zone (`privatelink.servicebus.windows.net`)
  - Key Vault key for CMK
  - User-assigned managed identity with key access on the CMK

## Update Parameters Before Deployment
Edit `main.bicepparam` and replace placeholder values:
- `workloadSubscriptionId`
- `hubSubscriptionId`
- `vnetResourceGroupName`
- `workloadResourceGroupName`
- `hubResourceGroupName`
- `privateEndpointSubnetResourceId`
- `privateDnsZoneResourceId`
- `cmkKeyVaultUri`
- `cmkKeyName`
- `cmkKeyVersion`
- `cmkUserAssignedIdentityResourceId`
- `entraAdminObjectId` (optional override)

### How to get Entra Object ID
For a user principal:

```powershell
az ad user show --id <user-upn> --query id -o tsv
```

For a group:

```powershell
az ad group show --group <group-name-or-id> --query id -o tsv
```

For a service principal:

```powershell
az ad sp show --id <app-id-or-sp-id> --query id -o tsv
```

## Deploy
Set your preferred Azure region in `$location` (example: `swedencentral`):

```powershell
$name = "sb-prem-" + (Get-Date -Format "yyyyMMddHHmmss")
$location = "swedencentral"
az deployment sub create --name $name --location $location --template-file ./main.bicep --parameters ./main.bicepparam
```

## Monitor Deployment
Check overall state:

```powershell
az deployment sub show --name $name --query "properties.provisioningState" -o tsv
```

List operation details:

```powershell
az deployment operation sub list --name $name --query "[].{State:properties.provisioningState,Resource:properties.targetResource.resourceName,Type:properties.targetResource.resourceType}" -o table
```

## Optional: What-If
Preview changes before applying:

```powershell
az deployment sub what-if --name "$name-wi" --location $location --template-file ./main.bicep --parameters ./main.bicepparam
```

## Notes
- Private endpoint uses `groupIds: ['namespace']` for Service Bus.
- With `disableLocalAuth = true`, SAS and access keys are disabled; Entra auth is required.
- Zone redundancy requires Premium SKU.
