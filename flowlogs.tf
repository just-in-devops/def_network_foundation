############################################################
# CloudWatch Log Group (Encrypted via Account Default KMS)
############################################################

resource "aws_cloudwatch_log_group" "flowlogs" {
  name              = "/aws/vpc/${local.name_prefix}"
  retention_in_days = var.log_retention_days
}

############################################################
# IAM Role for VPC Flow Logs
############################################################

data "aws_iam_policy_document" "flowlogs_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["vpc-flow-logs.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "flowlogs" {
  name               = "${local.name_prefix}-vpc-flowlogs-role"
  assume_role_policy = data.aws_iam_policy_document.flowlogs_assume_role.json
}

############################################################
# IAM Policy for Flow Logs to Write to CloudWatch
############################################################

data "aws_iam_policy_document" "flowlogs_policy" {
  statement {
    effect = "Allow"

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:DescribeLogGroups",
      "logs:DescribeLogStreams"
    ]

    resources = [
      "${aws_cloudwatch_log_group.flowlogs.arn}:*"
    ]
  }
}

resource "aws_iam_role_policy" "flowlogs" {
  name   = "${local.name_prefix}-vpc-flowlogs-policy"
  role   = aws_iam_role.flowlogs.id
  policy = data.aws_iam_policy_document.flowlogs_policy.json
}

############################################################
# VPC Flow Log
############################################################

resource "aws_flow_log" "vpc" {
  vpc_id               = aws_vpc.main.id
  traffic_type         = "ALL"
  log_destination_type = "cloud-watch-logs"
  log_destination      = aws_cloudwatch_log_group.flowlogs.arn
  iam_role_arn         = aws_iam_role.flowlogs.arn
}
