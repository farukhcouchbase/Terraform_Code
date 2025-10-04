resource "aws_cloudwatch_log_group" "log_group" {
  name              = "/ecs/${var.application_ci}-${var.appname}-${var.environment}-taskDef"
  retention_in_days = 30
}