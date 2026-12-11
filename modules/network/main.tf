resource "aws_internet_gateway" "this" {
  vpc_id = var.vpc_id

  tags = merge(var.common_tags, {
    Name = "${var.igw_name}-igw"
  })
}

resource "aws_eip" "this" {
  domain = "vpc"

  tags = merge(var.common_tags, {
    Name = "${var.nat_gateway_name}-nat-eip"
  })
}

resource "aws_nat_gateway" "this" {
  allocation_id = aws_eip.this.id
  subnet_id     = var.subnet_id

  depends_on = [
    aws_internet_gateway.this
  ]

  tags = merge(var.common_tags, {
    Name = "${var.nat_gateway_name}-nat"
  })
}