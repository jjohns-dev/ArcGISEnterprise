[System.Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseDeclaredVarsMoreThanAssignments', '', Justification = 'Variables set in Pester BeforeAll are used in It blocks.')]
param()

BeforeDiscovery {
    if (-not (Get-Module -Name $env:BHProjectName)) {
        Import-Module -Name $env:BHPSModuleManifest -ErrorAction Stop -Force
    }
}

Describe -Name 'Publish-PortalDataStoreLayer' -Fixture {
    BeforeAll {
        $syncParams = @{
            DataStoreId = '0123456789abcdef0123456789abcdef'
            Context     = [System.Uri]::new('https://portal.example.com/arcgis')
            Token       = 'testTokenValue123'
            Confirm     = $false
        }
        Mock -CommandName Invoke-RestMethod -MockWith { } -ModuleName $env:BHProjectName
    }
    It -Name 'sends syncItemInfo when -SyncItemInfo is set' -Test {
        Publish-PortalDataStoreLayer @syncParams -SyncItemInfo -ErrorAction Stop
        Should -Invoke -CommandName Invoke-RestMethod -Times 1 -Exactly -ModuleName $env:BHProjectName -ParameterFilter {
            $Body.syncItemInfo -ceq 'true' -and $Body.datastoreId -eq '0123456789abcdef0123456789abcdef'
        }
    }
    It -Name 'omits syncItemInfo when -SyncItemInfo is false' -Test {
        Publish-PortalDataStoreLayer @syncParams -SyncItemInfo:$false -ErrorAction Stop
        Should -Invoke -CommandName Invoke-RestMethod -Times 1 -Exactly -ModuleName $env:BHProjectName -ParameterFilter {
            -not $Body.ContainsKey('syncItemInfo')
        }
    }
}
