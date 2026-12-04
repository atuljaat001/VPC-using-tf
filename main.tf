data "aws_availability_zones" "available" {
  state = "available"


}
locals {
  azs = data.aws_availability_zones.available.names
}

resource "aws_vpc" "main" {
  cidr_block           = var.cidr-range
  enable_dns_support   = true #this attribute is used to enable DNS support in the VPC. If this attribute is set to true, instances launched in the VPC will be able to resolve public DNS hostnames to their corresponding IP addresses. If false, instances will not be able to resolve public DNS hostnames.
  enable_dns_hostnames = true # this attribute is used to enable DNS hostnames for instances launched in the VPC. If this attribute is set to true, instances with public IP addresses will receive corresponding public DNS hostnames. If false, instances will not receive public DNS hostnames.
  tags = {
    Name = "${var.name}-main-vpc"

  }

}

resource "aws_internet_gateway" "igw-vpc" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${var.name}-main-igw"
  }
}

resource "aws_subnet" "public" {
  for_each                = { for i, cidr in var.public-subnet-cidrs : tostring(i) => cidr }
  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  availability_zone       = local.azs[tonumber(each.key)] # FIX: local values use the singular local namespace.
  map_public_ip_on_launch = true                          #this attribute is used to automatically assign public IP addresses to instances launched in the subnet. If this attribute is set to true, instances launched in the subnet will receive a public IP address from the subnet's public IP address pool. If false, instances will not receive a public IP address.

  tags = {
    Name = "${var.name}-public-subnet-${tonumber(each.key)}"
  }
}


resource "aws_subnet" "private" {
  for_each          = { for i, cidr in var.private-subnet-cidrs : tostring(i) => cidr }
  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value
  availability_zone = local.azs[tonumber(each.key)] # FIX: local values use the singular local namespace.
  tags = {
    Name = "${var.name}-private-subnet-${tonumber(each.key)}"
  }
}




resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${var.name}-public-route-table"
  }

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw-vpc.id
  }
}

resource "aws_route_table_association" "public" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

resource "aws_eip" "nat" {
  domain = "vpc" # FIX: use domain instead of the deprecated vpc argument.
  tags = {
    Name = "${var.name}-nat-eip"
  }
}

resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public["0"].id
  depends_on    = [aws_internet_gateway.igw-vpc, aws_route_table_association.public] # FIX: these are the declared resource names.
  tags = {
    Name = "${var.name}-nat-gateway"
  }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${var.name}-private-route-table"
  }

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main.id
  }

}

resource "aws_route_table_association" "private" {
  for_each       = aws_subnet.private
  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}

resource "aws_security_group" "main-sg" {
  name        = "${var.name}-main-security-group"
  description = "Security group for the VPC"
  vpc_id      = aws_vpc.main.id
  dynamic "ingress" {
    for_each = var.ports
    content {
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]

  }
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

resource "aws_instance" "public-instance" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t2.micro"
  subnet_id                   = aws_subnet.public["0"].id # FIX: for_each subnets must be addressed by their map key.
  associate_public_ip_address = true                      #this attribute is used to associate a public IP address with the instance. If this attribute is set to true, the instance will receive a public IP address from the subnet's public IP address pool. If false, the instance will not receive a public IP address.
  vpc_security_group_ids      = [aws_security_group.main-sg.id]
  tags = {
    Name = "${var.name}-public-instance"
  }
}
        