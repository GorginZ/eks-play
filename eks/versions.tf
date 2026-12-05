terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.59.0, < 7.0.0"
    }
  }
  required_version = ">= 1.5.7"

}

provider "aws" {
  region = "ap-southeast-2"

}


