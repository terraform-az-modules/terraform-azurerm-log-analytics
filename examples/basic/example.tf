provider "azurerm" {
  features {}
}

##-----------------------------------------------------------------------------
## Log Analytics
## Minimal call: an existing resource group name and its location.
##-----------------------------------------------------------------------------
module "log_analytics" {
  source              = "../../"
  name                = "core"
  environment         = "dev"
  location            = "centralus"
  resource_group_name = "rg-core-dev-centralus"
}
