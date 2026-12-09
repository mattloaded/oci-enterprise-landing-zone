# Centralized flow logging for custom Hub and Application Landing Zones.
# Reuses the existing Core LZ log group and Object Storage bucket.

locals {
  # Existing log group created by Core Landing Zone.
  flow_log_group_id = "ocid1.loggroup.oc1.ap-mumbai-1.amaaaaaaoyzitnqahszxlce7hdmu5vetgyedzcfo3imyba3it3ce3eo5oepq"

  # Existing Service Connector destination.
  flow_log_bucket_name      = "ocipoc-service-connector-bucket"
  flow_log_bucket_namespace = "bmhssuiw7ifh"

  # Seven custom subnets: Hub NVA and three subnets per application.
  custom_flow_log_subnets = merge(
    {
      "hub-nva" = module.hub_lz.nva_subnet_id
    },
    {
      for app_name, app in module.application_lz :
      "${lower(app_name)}-web" => app.subnets.web
    },
    {
      for app_name, app in module.application_lz :
      "${lower(app_name)}-app" => app.subnets.app
    },
    {
      for app_name, app in module.application_lz :
      "${lower(app_name)}-db" => app.subnets.db
    }
  )
}

# Create OCI service flow logs for all custom subnets.
resource "oci_logging_log" "custom_flow_logs" {
  for_each = local.custom_flow_log_subnets

  display_name       = "${each.key}-flow-log"
  log_group_id       = local.flow_log_group_id
  log_type           = "SERVICE"
  is_enabled         = true
  retention_duration = 90

  configuration {
    source {
      category    = "subnet"
      resource    = each.value
      service     = "flowlogs"
      source_type = "OCISERVICE"
    }
  }
}

# Separate connector for network flow logs.
# The existing Audit Service Connector remains untouched.
resource "oci_sch_service_connector" "network_flow_logs" {
  compartment_id = module.core_lz.compartments["SECURITY-CMP"].id
  display_name   = "ocipoc-network-flow-logs"
  description    = "Centralized Hub and Spoke subnet flow logs to Object Storage"
  state          = "ACTIVE"

  source {
    kind = "logging"

    dynamic "log_sources" {
      for_each = oci_logging_log.custom_flow_logs

      content {
        compartment_id = module.core_lz.compartments["SECURITY-CMP"].id
        log_group_id   = local.flow_log_group_id
        log_id         = log_sources.value.id
      }
    }
  }

  target {
    kind               = "objectstorage"
    compartment_id     = module.core_lz.compartments["SECURITY-CMP"].id
    bucket             = local.flow_log_bucket_name
    namespace          = local.flow_log_bucket_namespace
    object_name_prefix = "network-flow-logs/"

    batch_rollover_size_in_mbs = 100
    batch_rollover_time_in_ms  = 420000
  }
}
