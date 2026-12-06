variable "account_id" {
  type = string
}
variable "region" {
  default = "ap-southeast-2"
  type    = string
}

variable "vpc_id" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "instance_types" {
  type    = list(string)
  default = ["t3.micro"]
}

variable "security_group_ids" {
  type        = list(string)
  description = "Security group for the cluster control plane communication with worker nodes"
}
