using './main.bicep'

var workloadSubscriptionId = '00000000-0000-0000-0000-000000000000'
var hubSubscriptionId = '00000000-0000-0000-0000-000000000000'

var workloadResourceGroupName = 'rg-workload-example'
var hubResourceGroupName = 'rg-hub-example'
var vnetResourceGroupName = 'rg-vnet-example'

var vnetName = 'vnet-example'
var privateEndpointSubnetName = 'snet-private-endpoints'

var sbnName = 'sbn-example'

var privateEndpointPrefix = 'pep'

var keyVaultName = 'kv-example'
var cmkKeyNameValue = 'key-servicebus-example'
var cmkKeyVersionValue = '00000000000000000000000000000000'
var cmkUMI = 'uai-servicebus-cmk-example'


param resourceGroupName = workloadResourceGroupName
param serviceBusNamespaceName = sbnName
param messagingUnits = 1
param privateEndpointName = '${privateEndpointPrefix}-${serviceBusNamespaceName}'

// Replace with a valid subnet resource ID for private endpoint placement.
param privateEndpointSubnetResourceId = '/subscriptions/${workloadSubscriptionId}/resourceGroups/${vnetResourceGroupName}/providers/Microsoft.Network/virtualNetworks/${vnetName}/subnets/${privateEndpointSubnetName}'

// Existing centralized private DNS zone resource ID (hub subscription supported).
param privateDnsZoneResourceId = '/subscriptions/${hubSubscriptionId}/resourceGroups/${hubResourceGroupName}/providers/Microsoft.Network/privateDnsZones/privatelink.servicebus.windows.net'

// By default this is the deployment identity. Override only if you need a different Entra admin principal.
param entraAdminObjectId = '11111111-1111-1111-1111-111111111111'
param entraAdminPrincipalType = 'User'

param cmkKeyVaultUri = 'https://${keyVaultName}.vault.azure.net'
param cmkKeyName = cmkKeyNameValue
param cmkKeyVersion = cmkKeyVersionValue

// Existing user-assigned managed identity with key permissions.
param cmkUserAssignedIdentityResourceId = '/subscriptions/${workloadSubscriptionId}/resourceGroups/${workloadResourceGroupName}/providers/Microsoft.ManagedIdentity/userAssignedIdentities/${cmkUMI}'
