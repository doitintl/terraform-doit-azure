mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id = "11111111-1111-4111-8111-111111111111"
    }
  }
}

mock_provider "azuread" {}

mock_provider "doit" {
  # Mock the data source so a configured date takes precedence over the API default.
  mock_data "doit_cloudconnect_v2_azure_requirements" {
    defaults = {
      policy_version = "2026-12-18"
      identity = {
        application_id   = "00000000-0000-4000-8000-000000000001"
        customer_binding = "doit-cloud-connect:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
      }
    }
  }
}

variables {
  management_group_id = "mg-finops"
}

run "rejects_core_feature_on_azure" {
  command = plan

  variables {
    features = ["core"]
  }

  expect_failures = [var.features]
}

run "rejects_empty_features" {
  command = plan

  variables {
    features = []
  }

  expect_failures = [var.features]
}

run "rejects_blank_feature_entry" {
  command = plan

  variables {
    features = ["   "]
  }

  expect_failures = [var.features]
}

run "rejects_invalid_tenant_id" {
  command = plan

  variables {
    tenant_id = "not-a-uuid"
  }

  expect_failures = [var.tenant_id]
}

run "null_policy_version_uses_latest" {
  command = plan

  variables {
    policy_version = null
  }

  assert {
    condition     = output.policy_version == "2026-12-18"
    error_message = "Expected the latest API snapshot for a null policy_version."
  }
}

run "explicit_policy_version_pins_snapshot" {
  command = plan

  variables {
    policy_version = "2026-12-01"
  }

  assert {
    condition     = output.policy_version == "2026-12-01"
    error_message = "Expected the configured snapshot even when the API has a newer one."
  }
}

run "rejects_invalid_policy_version" {
  command = plan

  variables {
    policy_version = "2026/12/01"
  }

  expect_failures = [var.policy_version]
}

run "rejects_invalid_customer_binding" {
  command = plan

  variables {
    customer_binding = "not-a-valid-binding"
  }

  expect_failures = [var.customer_binding]
}

run "rejects_invalid_application_id" {
  command = plan

  variables {
    doit_application_id = "not-a-uuid"
  }

  expect_failures = [var.doit_application_id]
}

run "rejects_create_sp_true_with_explicit_object_id" {
  command = plan

  variables {
    create_service_principal    = true
    service_principal_object_id = "66666666-6666-4666-8666-666666666666"
  }

  expect_failures = [azuread_service_principal.doit]
}
