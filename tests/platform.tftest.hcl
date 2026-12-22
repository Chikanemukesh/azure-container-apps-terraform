mock_provider "azurerm" {
  mock_resource "azurerm_log_analytics_workspace" {
    defaults = { id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/rg-test/providers/Microsoft.OperationalInsights/workspaces/log-test" }
  }
  mock_resource "azurerm_container_app_environment" {
    defaults = { id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/rg-test/providers/Microsoft.App/managedEnvironments/env-test" }
  }
}
run "scaling" {
  command = plan
  assert {
    condition     = length(output.replica_limits) == 2 && alltrue([for k, v in output.replica_limits : v.min == (var.environment == "prod" ? 2 : 0) && v.max == var.services[k].max_replicas])
    error_message = "Unexpected replica limits."
  }
}
run "reject_public_backend" {
  command = plan
  variables {
    services = {
      web      = { image = "nginx:1.28", port = 80, public = true, max_replicas = 3 }
      internal = { image = "httpd:2.4", port = 80, public = true, max_replicas = 3 }
    }
  }
  expect_failures = [var.services]
}
