terraform {
  backend "s3" {
    bucket = "ocipoc-terraform-state"
    key    = "landing-zone/16-application-compartments/REQUEST_ID/terraform.tfstate"
    region = "ap-mumbai-1"

    endpoints = {
      s3 = "https://bmhssuiw7ifh.compat.objectstorage.ap-mumbai-1.oraclecloud.com"
    }

    use_path_style = true

    skip_credentials_validation = true
    skip_region_validation      = true
    skip_metadata_api_check     = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
  }
}