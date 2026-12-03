terraform {
  backend "azurerm" {
    resource_group_name  = "rg-student-task-manager"
    storage_account_name = "sttasktf88468105"
    container_name       = "tfstate"
    key                  = "student-task-manager.tfstate"

    use_azuread_auth = true
    use_cli          = true
  }
}