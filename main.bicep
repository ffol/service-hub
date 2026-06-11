targetScope = 'subscription'

@description('Name of the existing resource group where Service Bus and Private Endpoint are deployed.')
param resourceGroupName string

@description('Name of the Service Bus namespace.')
@minLength(6)
@maxLength(50)
param serviceBusNamespaceName string

@description('Messaging units for Premium SKU (allowed values: 1, 2, 4, 8, 16).')
@allowed([
  1
  2
  4
  8
  16
])
param messagingUnits int = 1

@description('Subnet resource ID where the Private Endpoint NIC is created (same workload resource group as PostgreSQL deployment).')
param privateEndpointSubnetResourceId string

@description('Resource ID of the existing private DNS zone used for Service Bus private endpoint resolution (hub subscription supported).')
param privateDnsZoneResourceId string

@description('Name of the private endpoint resource.')
param privateEndpointName string

@description('Name of the private DNS zone group attached to the private endpoint.')
param privateDnsZoneGroupName string = 'default'

@description('Name of the private DNS zone config item in the zone group.')
param privateDnsZoneConfigName string = 'servicebus-dns'

@description('Object ID for the Entra principal that should be granted Service Bus Data Owner on the namespace. Defaults to the current deployment identity.')
param entraAdminObjectId string = deployer().objectId

@description('Principal type for the Entra administrator assignment.')
@allowed([
  'User'
  'Group'
  'ServicePrincipal'
])
param entraAdminPrincipalType string = 'User'

@description('Role definition ID used for Service Bus namespace administration through Entra ID.')
param serviceBusDataOwnerRoleDefinitionId string = '090c5cfd-751d-490a-894a-3ce6f1109419'

@description('URI of the existing Key Vault (for example: https://kv-name.vault.azure.net).')
param cmkKeyVaultUri string

@description('Name of the existing Key Vault key used for CMK encryption.')
param cmkKeyName string

@description('Version of the existing Key Vault key used for CMK encryption.')
param cmkKeyVersion string

@description('Resource ID of an existing user-assigned managed identity that has access to the CMK in Key Vault.')
param cmkUserAssignedIdentityResourceId string

resource targetRg 'Microsoft.Resources/resourceGroups@2024-11-01' existing = {
  name: resourceGroupName
}

module serviceBusRgDeployment './servicebus.rg.bicep' = {
  scope: targetRg
  params: {
    serviceBusNamespaceName: serviceBusNamespaceName
    messagingUnits: messagingUnits
    privateEndpointSubnetResourceId: privateEndpointSubnetResourceId
    privateDnsZoneResourceId: privateDnsZoneResourceId
    privateEndpointName: privateEndpointName
    privateDnsZoneGroupName: privateDnsZoneGroupName
    privateDnsZoneConfigName: privateDnsZoneConfigName
    entraAdminObjectId: entraAdminObjectId
    entraAdminPrincipalType: entraAdminPrincipalType
    serviceBusDataOwnerRoleDefinitionId: serviceBusDataOwnerRoleDefinitionId
    cmkKeyVaultUri: cmkKeyVaultUri
    cmkKeyName: cmkKeyName
    cmkKeyVersion: cmkKeyVersion
    cmkUserAssignedIdentityResourceId: cmkUserAssignedIdentityResourceId
  }
}

output serviceBusNamespaceResourceId string = serviceBusRgDeployment.outputs.serviceBusNamespaceResourceId
output privateEndpointResourceId string = serviceBusRgDeployment.outputs.privateEndpointResourceId
output entraAdminRoleAssignmentResourceId string = serviceBusRgDeployment.outputs.entraAdminRoleAssignmentResourceId
