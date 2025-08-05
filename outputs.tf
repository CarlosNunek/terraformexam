output "load_balancer_dns" {
  description = "DNS público del Application Load Balancer"
  value       = aws_lb.app_lb.dns_name
}
