# Policy Integration Test - Sample Test Cases for Recovery Services Vault (RSV)

## Introduction

This folder contains a sample test case for Recovery Services Vault (RSV) related policies.

The test case is designed to test the following policy assignments:

| Policy Assignment Name | Policy Assignment Scope | Description |
| :--------------------- | :--------------------- | :---------- |
| `pa-d-rsv` | `/providers/Microsoft.Management/managementGroups/CONTOSO-DEV` | Policy Assignment for the Recovery Services Vault initiative |
| `pa-d-eh` | `/providers/Microsoft.Management/managementGroups/CONTOSO-DEV` | Policy Assignment for the Azure Event Hub initiative |
| `pa-d-pedns` | `/providers/Microsoft.Management/managementGroups/CONTOSO-DEV` | Policy Assignment for Azure Private Endpoint DNS Records Policy Initiative (deploy DNS records for Private Endpoints) |
| `pa-d-diag-settings` | `/providers/Microsoft.Management/managementGroups/CONTOSO-DEV` | Policy Assignment for Azure Diagnostic Settings Policy Initiative (deploy diagnostic settings for all applicable Azure resources) |


The following policies are in scope for testing:

| Policy Assignment | Policy Reference ID | Policy Name | Policy Effect |
| :---------------- | :---------------- | :------------ | :------------ |
| `pa-d-rsv` | `RSV-001` | Azure Recovery Services vaults should use private link for backup | `Audit` |
| `pa-d-pedns` | `PEDNS-007` | Private DNS Record for Event Hub PE must exist | `DeployIfNotExists` |
| `pa-d-diag-settings` | `DS-022` | Diagnostic Settings for Event Hub Must Be Configured | `DeployIfNotExists` |
