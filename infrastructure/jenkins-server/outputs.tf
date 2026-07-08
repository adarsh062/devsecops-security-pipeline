# ============================================================
# Outputs — Jenkins & SonarQube Server
# These values are printed after `terraform apply` and can be
# used to configure Jenkins, SonarQube, and pipeline settings.
# ============================================================

output "jenkins_public_ip" {
  description = "Public IP of the Jenkins server. Access Jenkins at http://<IP>:8080"
  value       = aws_instance.jenkins_server.public_ip
}

output "sonarqube_url" {
  description = "SonarQube runs as a Docker container on the Jenkins server. Access at http://<IP>:9000"
  value       = "http://${aws_instance.jenkins_server.public_ip}:9000"
}

output "jenkins_url" {
  description = "Jenkins web interface URL"
  value       = "http://${aws_instance.jenkins_server.public_ip}:8080"
}

output "instance_id" {
  description = "EC2 Instance ID of the Jenkins server"
  value       = aws_instance.jenkins_server.id
}

output "ssh_command" {
  description = "SSH command to connect to the Jenkins server"
  value       = "ssh -i ${var.key_name}.pem ubuntu@${aws_instance.jenkins_server.public_ip}"
}
