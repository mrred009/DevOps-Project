resource "aws_route_table" "database" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name    = "devops-database-rt"
    Project = "DevOps-Project-1"
  }
}

resource "aws_route_table_association" "db_a" {
  subnet_id      = aws_subnet.db_a.id
  route_table_id = aws_route_table.database.id
}

resource "aws_route_table_association" "db_b" {
  subnet_id      = aws_subnet.db_b.id
  route_table_id = aws_route_table.database.id
}
