variable "region" {
  default = "us-east-1"
}

variable "org" {
  default = "dl"
}

variable "mission" {
  default = "logistics"
}

variable "environment" {
  default = "dev"
}

variable "vpc_cidr" {
  default = "10.0.0.0/16"
}

variable "log_retention_days" {
  type    = number
  default = 365
}
