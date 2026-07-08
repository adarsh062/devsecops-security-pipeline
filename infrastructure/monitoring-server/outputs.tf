# ============================================================
# Outputs — Monitoring Server
# ============================================================

output "monitoring_server_ip" {
  description = "Public IP of the monitoring server"
  value       = aws_instance.monitoring_server.public_ip
}

output "prometheus_url" {
  description = "Prometheus web UI URL"
  value       = "http://${aws_instance.monitoring_server.public_ip}:9090"
}

output "grafana_url" {
  description = "Grafana dashboard URL. Default credentials: admin/admin"
  value       = "http://${aws_instance.monitoring_server.public_ip}:3000"
}

output "ssh_command" {
  description = "SSH command to connect to the monitoring server"
  value       = "ssh -i ${var.key_name}.pem ubuntu@${aws_instance.monitoring_server.public_ip}"
}
