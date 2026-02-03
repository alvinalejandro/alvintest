variable "vpc_id" {}
variable "subnet_id" {}
variable "ami_id" {}
variable "sentinel_token" {
  sensitive = true
}
variable "public_ip" {}
variable "iam_instance_profile" {}
variable "instance_type" {
  default = "t2.micro"
}
variable "key_name" {
  default = "darkey"
}
variable "project_name" {}
variable "environment" {}
variable "default_tags" {
  type = map(string)
}
