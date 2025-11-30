output "server_public_ip" {
  description = "Public IP of the WireGuard server"
  value       = aws_instance.wg_server.public_ip
}
