targetScope = 'resourceGroup'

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
param messagingUnits int

@description('Subnet resource ID where the Private Endpoint NIC is created (same workload resource group as PostgreSQL deployment).')
param privateEndpointSubnetResourceId string

@description('Resource ID of the existing private DNS zone used for Service Bus private endpoint resolution (hub subscription supported).')
param privateDnsZoneResourceId string

@description('Name of the private endpoint resource.')
param privateEndpointName string

@description('Name of the private DNS zone group attached to the private endpoint.')
param privateDnsZoneGroupName string

@description('Name of the private DNS zone config item in the zone group.')
param privateDnsZoneConfigName string

@description('Object ID for the Entra principal that should be granted Service Bus Data Owner on the namespace.')
param entraAdminObjectId string

@description('Principal type for the Entra administrator assignment.')
@allowed([
  'User'
  'Group'
  'ServicePrincipal'
])
param entraAdminPrincipalType string

@description('Role definition ID used for Service Bus namespace administration through Entra ID.')
param serviceBusDataOwnerRoleDefinitionId string

@description('URI of the existing Key Vault (for example: https://kv-name.vault.azure.net).')
param cmkKeyVaultUri string

@description('Name of the existing Key Vault key used for CMK encryption.')
param cmkKeyName string

@description('Version of the existing Key Vault key used for CMK encryption.')
param cmkKeyVersion string

@description('Resource ID of an existing user-assigned managed identity that has access to the CMK in Key Vault.')
param cmkUserAssignedIdentityResourceId string

resource serviceBusNamespace 'Microsoft.ServiceBus/namespaces@2024-01-01' = {
  name: serviceBusNamespaceName
  location: resourceGroup().location
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${cmkUserAssignedIdentityResourceId}': {}
    }
  }
  sku: {
    name: 'Premium'
    tier: 'Premium'
    capacity: messagingUnits
  }
  properties: {
    publicNetworkAccess: 'Disabled'
    disableLocalAuth: true
    zoneRedundant: true
    minimumTlsVersion: '1.2'
    encryption: {
      keySource: 'Microsoft.KeyVault'
      requireInfrastructureEncryption: true
      keyVaultProperties: [
        {
          keyName: cmkKeyName
          keyVaultUri: cmkKeyVaultUri
          keyVersion: cmkKeyVersion
          identity: {
            userAssignedIdentity: cmkUserAssignedIdentityResourceId
          }
        }
      ]
    }
  }
}

resource entraAdminRoleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(serviceBusNamespace.id, serviceBusDataOwnerRoleDefinitionId, entraAdminObjectId)
  scope: serviceBusNamespace
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', serviceBusDataOwnerRoleDefinitionId)
    principalId: entraAdminObjectId
    principalType: entraAdminPrincipalType
  }
}

resource privateEndpoint 'Microsoft.Network/privateEndpoints@2024-10-01' = {
  name: privateEndpointName
  location: resourceGroup().location
  properties: {
    subnet: {
      id: privateEndpointSubnetResourceId
    }
    privateLinkServiceConnections: [
      {
        name: '${privateEndpointName}-pls'
        properties: {
          privateLinkServiceId: serviceBusNamespace.id
          groupIds: [
            'namespace'
          ]
        }
      }
    ]
  }
}

resource privateDnsZoneGroup 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2024-10-01' = {
  name: privateDnsZoneGroupName
  parent: privateEndpoint
  properties: {
    privateDnsZoneConfigs: [
      {
        name: privateDnsZoneConfigName
        properties: {
          privateDnsZoneId: privateDnsZoneResourceId
        }
      }
    ]
  }
}

output serviceBusNamespaceResourceId string = serviceBusNamespace.id
output privateEndpointResourceId string = privateEndpoint.id
output entraAdminRoleAssignmentResourceId string = entraAdminRoleAssignment.id
