metadata itemDisplayName = 'Test Template for Recovery Services Vault'
metadata description = 'This template deploys the testing resource for Recovery Services Vault.'
metadata summary = 'Deploys test Recovery Services Vault resources.'

// ============ //
// variables    //
// ============ //
// Load the configuration file
var globalConfig = loadJsonContent('../.shared/policy_integration_test_config.jsonc')
var localConfig = loadJsonContent('config.json')
//Define required variables from the configuration files - change these based on your requirements
var tags = globalConfig.tags
var location = localConfig.location
var namePrefix = globalConfig.namePrefix
var subName = localConfig.testSubscription
var vnetResourceGroup = globalConfig.subscriptions[subName].networkResourceGroup
var vnetName = globalConfig.subscriptions[subName].vNet
var peSubnetName = globalConfig.subscriptions[subName].peSubnet
var serviceShort = 'rsv1' //use this to form the name of the resources deployed by this template. This is helpful to identify the resource in the portal and also useful if you want to have a policy that targets specific resources by name. For example, if you have a policy that audits whether storage accounts have secure transfer enabled, you can set serviceShort to 'st' and then in the policy definition, you can target resources with name starting with 'st' to only audit the storage accounts deployed by this test template.

// ============ //
// resources    //
// ============ //
//Existing VNet
resource vnet 'Microsoft.Network/virtualNetworks@2026-03-01' existing = {
  name: vnetName
  scope: resourceGroup(vnetResourceGroup)
  resource peSubnet 'subnets' existing = {
    name: peSubnetName
  }
}

// RSV with Azure Backup PE
resource rsv 'Microsoft.RecoveryServices/vaults@2026-11-01' = {
  name: '${namePrefix}-${serviceShort}-rsv-1'
  location: location
  tags: tags
  sku: {
    name: 'RS0'
    tier: 'Standard'
  }
  properties: {
    publicNetworkAccess: 'Disabled'
  }
}

resource pe 'Microsoft.Network/privateEndpoints@2026-03-01' = {
  name: '${namePrefix}-${serviceShort}-pe-1'
  location: location
  tags: tags
  properties: {
    subnet: {
      id: vnet::peSubnet.id
    }
    privateLinkServiceConnections: [
      {
        name: '${namePrefix}-${serviceShort}-pe-1-connection'
        properties: {
          privateLinkServiceId: rsv.id
          groupIds: [
            'AzureBackup'
          ]
        }
      }
    ]
  }
}

//RSV without any PEs
resource rsvNoPe 'Microsoft.RecoveryServices/vaults@2026-11-01' = {
  name: '${namePrefix}-${serviceShort}-rsv-2'
  location: location
  tags: tags
  sku: {
    name: 'RS0'
    tier: 'Standard'
  }
  properties: {
    publicNetworkAccess: 'Disabled'
  }
}
// ============ //
// outputs      //
// ============ //
//Specify the outputs that are required for the test
output name string = rsv.name
output resourceId string = rsv.id
output privateEndpointResourceId string = pe.id
output rsvNoPEName string = rsvNoPe.name
output rsvNoPEResourceId string = rsvNoPe.id
output location string = location
