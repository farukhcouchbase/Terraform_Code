output "alb_dns_name" {
  value = local.CreateNewAlb == "False" ? aws_lb.application_load_balancer[0].dns_name : null
}

output "alb_zone_id" {
  value = local.CreateNewAlb == "False" ? aws_lb.application_load_balancer[0].zone_id : null
}

output "shared_alb_dns" {
  value = local.CreateNewAlb == "True" ? data.aws_lb.shared_alb[0].dns_name : null
}

output "shared_alb_listener_https" {
  value = local.CreateNewAlb == "True" ? data.aws_lb_listener.shared_alb_listener_https[0].arn : null
}

output "target_group_arn" {
  value = aws_lb_target_group.target_group.id
}

output "target_group_arn_suffix" {
  value = aws_lb_target_group.target_group.arn_suffix
}

output "alb_security_group" {
  value = local.CreateNewAlb == "False" ? aws_security_group.alb_security_group[0].id : null
}