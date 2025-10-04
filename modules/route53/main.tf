resource "aws_route53_record" "service_dns" {
  zone_id = var.hosted_zone_id
  name    = var.record_name
  type    = "A"

  alias {
    name                   = var.new_cluster_alb == "False" ? var.alb_dns_name : var.shared_alb_dns
    zone_id                = var.new_cluster_alb == "False" ? var.alb_zone_id : null
    evaluate_target_health = var.new_cluster_alb == "False" ? true : false
  }
}