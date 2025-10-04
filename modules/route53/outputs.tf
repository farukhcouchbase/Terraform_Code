output "r53_record_name" {
  value = aws_route53_record.service_dns.name
}