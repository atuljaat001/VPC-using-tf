output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_ids" {
  value = [
    aws_subnet.public-a.id,
    aws_subnet.public-b.id
  ]
}

output "private_subnet_ids" {
  value = [
    aws_subnet.private-a.id,
    aws_subnet.private-b.id
  ]
}

output "nat_gateway_public_ip" {
  value = aws_eip.nat.public_ip
}