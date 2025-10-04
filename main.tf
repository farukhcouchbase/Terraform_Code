provider "aws" {
  region = var.region
}

# Call ALB Module
module "alb" {
  source                  = "./modules/alb"
  application_ci          = var.application_ci
  appname                  = var.appname
  service_dd_appci         = var.service_dd_appci
  environment             = var.environment
  certificate_arn         = var.certificate_arn
  new_cluster_alb         = var.new_cluster_alb
  app_container_port      = var.app_container_port
  health_check_path       = var.health_check_path
  load_balancer_priority  = var.load_balancer_priority
  load_balancing_algorithm = var.load_balancing_algorithm
  path_pattern            = var.path_pattern
  hosted_zone_name        = var.hosted_zone_name
  gslburl                 = var.gslburl
  hosted_zone_id          = var.hosted_zone_id
  additional_sg           = var.additional_sg
}

# Call IAM Module
module "iam" {
  source                   = "./modules/iam"
  application_ci           = var.application_ci
  appname                  = var.appname
  environment              = var.environment
  node_instance_role       = var.node_instance_role
  service_policy_document  = var.service_policy_document
  org_id                   = var.org_id
}

# Call Route53 Module
module "route53" {
  source           = "./modules/route53"
  record_name      = var.record_name
  environment      = var.environment
  application_ci   = var.application_ci
  appname           = var.appname
  hosted_zone_id   = var.hosted_zone_id
  new_cluster_alb  = var.new_cluster_alb
  alb_dns_name     = module.alb.alb_dns_name
  alb_zone_id      = module.alb.alb_zone_id
  shared_alb_dns   = module.alb.shared_alb_dns
  shared_listener  = module.alb.shared_alb_listener_https
}

# Call CloudWatch Module
module "cloudwatch" {
  source           = "./modules/cloudwatch"
  application_ci   = var.application_ci
  appname           = var.appname
  environment      = var.environment
}