data "oci_identity_availability_domains" "ads" {
  compartment_id = var.tenancy_ocid
}

data "oci_core_images" "ubuntu" {
  compartment_id           = var.tenancy_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "22.04"
  shape                    = var.shape
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

locals {
  cloud_init = <<-CLOUDINIT
    #!/bin/bash

    exec > >(tee -a /var/log/connectivity-test.log /dev/ttyS0) 2>&1

    echo "=========================================="
    echo "Application connectivity test"
    echo "Started: $(date -Is)"
    echo "=========================================="

    echo ""
    echo "1. Private interface and IP address"
    ip -brief address

    echo ""
    echo "2. Default route"
    ip route

    echo ""
    echo "3. DNS resolution test"

    if getent hosts example.com; then
      echo "DNS_TEST=PASS"
    else
      echo "DNS_TEST=FAIL"
    fi

    echo ""
    echo "4. HTTPS connectivity test"

    HTTPS_OK=0

    for attempt in $(seq 1 10); do
      if command -v curl >/dev/null 2>&1; then
        EXTERNAL_IP=$(curl -4 -fsS --connect-timeout 10 \
          https://checkip.amazonaws.com 2>/dev/null)

        if [ -n "$EXTERNAL_IP" ]; then
          echo "HTTPS_TEST=PASS"
          echo "OBSERVED_EXTERNAL_IP=$EXTERNAL_IP"
          HTTPS_OK=1
          break
        fi
      fi

      echo "HTTPS attempt $attempt failed; retrying..."
      sleep 10
    done

    if [ "$HTTPS_OK" -eq 0 ]; then
      echo "HTTPS_TEST=FAIL"
    fi

    echo ""
    echo "=========================================="
    echo "Connectivity test completed: $(date -Is)"
    echo "=========================================="
  CLOUDINIT
}

resource "oci_core_instance" "this" {
  compartment_id      = var.compartment_id
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name

  display_name = var.name
  shape        = var.shape

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.ubuntu.images[0].id
  }

  create_vnic_details {
    subnet_id        = var.subnet_id
    nsg_ids          = var.nsg_ids
    assign_public_ip = false
  }

  metadata = {
    user_data = base64encode(local.cloud_init)
  }

  freeform_tags = var.freeform_tags
}