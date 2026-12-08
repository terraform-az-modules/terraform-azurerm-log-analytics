mock_provider "azurerm" {}

variables {
  name                = "core"
  environment         = "dev"
  location            = "centralus"
  resource_group_name = "rg-core-dev-centralus"
}

run "workspace_defaults" {
  command = plan

  assert {
    condition     = length(azurerm_log_analytics_workspace.main) == 1
    error_message = "One workspace is expected when enabled is true."
  }

  assert {
    condition     = azurerm_log_analytics_workspace.main[0].name == "law-core-dev-cus"
    error_message = "Workspace name does not follow the prefix naming convention."
  }

  assert {
    condition     = azurerm_log_analytics_workspace.main[0].sku == "PerGB2018"
    error_message = "Default SKU should be PerGB2018."
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.diagnostic) == 0
    error_message = "Diagnostic setting must be off by default."
  }
}

run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(azurerm_log_analytics_workspace.main) == 0
    error_message = "No workspace is expected when enabled is false."
  }
}

run "network_access_disabled" {
  command = plan

  variables {
    internet_ingestion_access_type = "Disabled"
    internet_query_access_type     = "Disabled"
  }

  assert {
    condition     = azurerm_log_analytics_workspace.main[0].internet_ingestion_access_type == "Disabled"
    error_message = "internet_ingestion_access_type is not passed through."
  }

  assert {
    condition     = azurerm_log_analytics_workspace.main[0].internet_query_access_type == "Disabled"
    error_message = "internet_query_access_type is not passed through."
  }
}

run "diagnostic_setting_enabled" {
  command = plan

  variables {
    diagnostic_setting_enable  = true
    log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-core-dev-centralus/providers/Microsoft.OperationalInsights/workspaces/law-central"
    logs = [
      { category_group = "allLogs" }
    ]
  }

  assert {
    condition     = length(azurerm_monitor_diagnostic_setting.diagnostic) == 1
    error_message = "Diagnostic setting is expected when diagnostic_setting_enable is true."
  }

  assert {
    condition     = azurerm_monitor_diagnostic_setting.diagnostic[0].name == "diag-law-core-dev-cus"
    error_message = "Diagnostic setting name does not follow the prefix naming convention."
  }
}
