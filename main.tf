data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true #this attribute is used to enable DNS support in the VPC. If this attribute is set to true, instances launched in the VPC will be able to resolve public DNS hostnames to their corresponding IP addresses. If false, instances will not be able to resolve public DNS hostnames.
  enable_dns_hostnames = true # this attribute is used to enable DNS hostnames for instances launched in the VPC. If this attribute is set to true, instances with public IP addresses will receive corresponding public DNS hostnames. If false, instances will not receive public DNS hostnames.
  tags = {
    Name = "main-vpc"

  }

}

resource "aws_internet_gateway" "igw-vpc" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "main-igw"
  }
}

resource "aws_subnet" "public-a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true #this attribute is used to automatically assign public IP addresses to instances launched in the subnet. If this attribute is set to true, instances launched in the subnet will receive a public IP address from the subnet's public IP address pool. If false, instances will not receive a public IP address.

  tags = {
    Name = "public-subnet-a"
  }
}

resource "aws_subnet" "public-b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = true #this attribute is used to automatically assign public IP addresses to instances launched in the subnet. If this attribute is set to true, instances launched in the subnet will receive a public IP address from the subnet's public IP address pool. If false, instances will not receive a public IP address.
  tags = {
    Name = "public-subnet-b"
  }
}

resource "aws_subnet" "private-a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.11.0/24"
  availability_zone = data.aws_availability_zones.available.names[0]
  tags = {
    Name = "private-subnet-a"
  }
}


resource "aws_subnet" "private-b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.12.0/24"
  availability_zone = data.aws_availability_zones.available.names[1]
  tags = {
    Name = "private-subnet-b"
  }
}


resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "public-route-table"
  }
}

resource "aws_route" "public-route" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0" #if the destination is outside of the VPC, then direct the traffic to the internet gateway.
  gateway_id             = aws_internet_gateway.igw-vpc.id
}

resource "aws_route_table_association" "public-a" {
  subnet_id      = aws_subnet.public-a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public-b" {
  subnet_id      = aws_subnet.public-b.id
  route_table_id = aws_route_table.public.id
}




resource "aws_eip" "nat" {
  domain = "vpc"
  tags = {
    Name = "nat-eip"
  }
}

resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public-a.id
  depends_on    = [aws_internet_gateway.igw-vpc, aws_route.public-route, aws_route_table_association.public-a]
  tags = {
    Name = "main-nat-gateway"
  }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "private-route-table"
  }
}


resource "aws_route" "private-route" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main.id
}

resource "aws_route_table_association" "private-a" {
  subnet_id      = aws_subnet.private-a.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "private-b" {
  subnet_id      = aws_subnet.private-b.id
  route_table_id = aws_route_table.private.id
}

resource "aws_security_group" "main-sg" {
  name        = "main-security-group"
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
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }
}

resource "aws_instance" "public-instance" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t2.micro"
  subnet_id                   = aws_subnet.public-a.id
  associate_public_ip_address = true #this attribute is used to associate a public IP address with the instance. If this attribute is set to true, the instance will receive a public IP address from the subnet's public IP address pool. If false, the instance will not receive a public IP address.
  vpc_security_group_ids      = [aws_security_group.main-sg.id]
  tags = {
    Name = "public-instance"
  }
}
        