output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_ids" {
  value = values(aws_subnet.public)[*].id # FIX: collect IDs from the for_each subnet instances.
}

output "private_subnet_ids" {
  value = values(aws_subnet.private)[*].id # FIX: collect IDs from the for_each subnet instances.
}

output "nat_gateway_public_ip" {
  value = aws_eip.nat.public_ip
}