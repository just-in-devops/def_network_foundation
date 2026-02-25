data "aws_caller_identity" "current" {}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  account_id = data.aws_caller_identity.current.account_id

  name_prefix = "${var.org}-${var.mission}-${var.environment}"

  azs = slice(data.aws_availability_zones.available.names, 0, 3)

  common_tags = {
    Organization       = var.org
    Mission            = var.mission
    Environment        = var.environment
    ManagedBy          = "Terraform"
    ComplianceBoundary = "JSP604"
    DataClassification = "OFFICIAL-SENSITIVE"
  }
}
