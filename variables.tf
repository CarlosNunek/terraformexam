variable "aws_access_key" {
  type      = string
  sensitive = true
}

variable "aws_secret_key" {
  type      = string
  sensitive = true
}

variable "aws_session_token" {
  type      = string
  sensitive = true
}

variable "region" {
  default = "us-east-1"
}

variable "ami" {
  default = "ami-051f7e7f6c2f40dc1" # Amazon Linux 2023 us-east-1
}

variable "instance_type" {
  default = "t3.micro"
}

variable "key_name" {
  type = string
}

variable "public_key_path" {
  type = string
}

variable "subnet_ids" {
  description = "Lista de subredes para balanceador y ASG"
  type        = list(string)
}

variable "user_data_file" {
  description = "Ruta al archivo user_data"
  type        = string
}

variable "instance_name" {
  description = "Nombre base para las instancias"
  type        = string
}
