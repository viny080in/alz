# Introduction 
TODO: Give a short introduction of your project. Let this section explain the objectives or the motivation behind this project. 

# Getting Started
TODO: Guide users through getting your code up and running on their own system. In this section you can talk about:
1.	Installation process
2.	Software dependencies
3.	Latest releases
4.	API references

# Build and Test
TODO: Describe and show how to build your code and run the tests. 

## Azure DevOps service connection

This repository includes an interactive PowerShell script that creates an Azure service principal and an Azure Resource Manager service connection in Azure DevOps.

Prerequisites:

1. Install Azure CLI and the Azure DevOps extension:

   ```powershell
   az extension add --name azure-devops
   ```

2. Sign in to Azure:

   ```powershell
   az login
   ```

3. Create an Azure DevOps PAT with **Service Connections: Read, query and manage** permission.

Run the setup from this repository:

```powershell
.\scripts\setup-azure-devops-service-connection.ps1 `
  -OrganizationUrl "https://dev.azure.com/YOUR_ORGANIZATION" `
  -Project "YOUR_PROJECT"
```

The script uses the selected Azure subscription unless `-SubscriptionId` is supplied, creates or reuses the service principal, grants it the selected Azure role, and creates an Azure Resource Manager service connection.

For a narrower Azure scope:

```powershell
.\scripts\setup-azure-devops-service-connection.ps1 `
  -OrganizationUrl "https://dev.azure.com/YOUR_ORGANIZATION" `
  -Project "YOUR_PROJECT" `
  -Scope "/subscriptions/<subscription-id>/resourceGroups/<resource-group>"
```

The script keeps PAT and service principal secrets only in process environment variables and does not save them to the repository.

# Contribute
TODO: Explain how other users and developers can contribute to make your code better. 

If you want to learn more about creating good readme files then refer the following [guidelines](https://docs.microsoft.com/en-us/azure/devops/repos/git/create-a-readme?view=azure-devops). You can also seek inspiration from the below readme files:
- [ASP.NET Core](https://github.com/aspnet/Home)
- [Visual Studio Code](https://github.com/Microsoft/vscode)
- [Chakra Core](https://github.com/Microsoft/ChakraCore)