resource "aws_iam_role" "service_task_role" {
  count = var.service_policy_document != "NA" ? 1 : 0
  name  = join("-", ["Harness", var.application_ci, substr(var.appname, 0, 20), var.environment, data.aws_region.current.name, "service-task-role"])
  permissions_boundary = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:policy/AppPolicy_Harness"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      merge(
        {
          Effect = "Allow"
          Principal = { Service = "ecs-tasks.amazonaws.com" }
          Action = "sts:AssumeRole"
        },
        var.environment != "prd" ? {
          Condition = { StringEquals = { "aws:SourceOrgID" = var.org_id } }
        } : {}
      ),
      merge(
        {
          Effect = "Allow"
          Principal = { AWS = var.node_instance_role }
          Action = "sts:AssumeRole"
        },
        var.environment != "prd" ? {
          Condition = { StringEquals = { "aws:SourceAccount" = var.source_account_id } }
        } : {}
      )
    ]
  })
}

resource "aws_iam_policy" "service_task_policy" {
  count       = var.service_policy_document != "NA" ? 1 : 0
  name        = join("-", ["Harness", var.application_ci, var.appname, var.environment, data.aws_region.current.name, "service-task-policy"])
  description = "policy attached to service"
  path        = "/"
  policy      = jsonencode(var.service_policy_document)
}

resource "aws_iam_role_policy_attachment" "service_task_role_policy_attachment" {
  count      = var.service_policy_document != "NA" ? 1 : 0
  role       = aws_iam_role.service_task_role[0].name
  policy_arn = aws_iam_policy.service_task_policy[0].arn
}