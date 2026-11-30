terraform {
  required_version = ">= 1.5.0"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.29"
    }
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.74"
    }
  }
}
