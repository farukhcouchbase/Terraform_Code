output "service_task_role_arn" {
  value = aws_iam_role.service_task_role.*.arn
}