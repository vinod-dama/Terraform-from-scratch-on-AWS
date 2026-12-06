terraform {
    required_version = "~3.1.x"

    required_providers {
      aws = {
        source = "hashicorp/aws"
        version = "~6.2"
      }

      null = {
        source = "hashicorp/null"
        version = "value"

      }

      random = {
        source = "value"
         version = "value"
      }


      
    }



}

provider "aws" {
    region = var.aws_region
    profile = default 
}



locals {
    org = "abcd"
    department1 = "AIOPS"
    department2 = "MLOPS"


    common_tags = {

        LOB = var.department
        Org = var.org

  } 
}


module "vpc" {

    source  = "terraform-aws-modules/vpc/aws"
    version = "6.7.3"

    name = "myvpc"
    cidr = "10.0.0.0/16"
    
    azs = ["us-east-1a", "us-east-1b"]
    private_subnets = 
    public_subnets =


  azs                 = local.azs
  private_subnets     = [for k, v in local.azs : cidrsubnet(local.vpc_cidr, 8, k)]
  public_subnets      = [for k, v in local.azs : cidrsubnet(local.vpc_cidr, 8, k + 4)]
  database_subnets    = [for k, v in local.azs : cidrsubnet(local.vpc_cidr, 8, k + 8)]


  create_database_subnet_group    = true
  database_subnet_group_name      = "${local.name}-db"
  database_subnet_group_tags      = { Tier = "database" }
 

  manage_default_route_table           = true
  default_route_table_name             = "${local.name}-default"
  default_route_table_tags             = { Name = "${local.name}-default" }
  default_route_table_routes           = []
  default_route_table_propagating_vgws = []

  # No rules at all: the default security group should deny everything
  manage_default_security_group  = true
  default_security_group_name    = "${local.name}-default"
  default_security_group_tags    = { Name = "${local.name}-default" }
  default_security_group_ingress = []
  default_security_group_egress  = []

  enable_dns_hostnames                 = true
  enable_dns_support                   = true
  enable_network_address_usage_metrics = true
  instance_tenancy                     = "default"
  map_public_ip_on_launch              = false

  create_igw                          = true
  create_multiple_public_route_tables = false
  create_multiple_intra_route_tables  = false
  create_private_nat_gateway_route    = true
  create_database_nat_gateway_route   = true
  nat_gateway_destination_cidr_block  = "0.0.0.0/0"

  propagate_public_route_tables_vgw  = false
  propagate_private_route_tables_vgw = false
  propagate_intra_route_tables_vgw   = false

  enable_nat_gateway     = true
  single_nat_gateway     = true
  one_nat_gateway_per_az = false


  enable_vpn_gateway = true
  vpn_gateway_az     = local.azs[0]
  # `vpn_gateway_id` attaches a gateway created elsewhere, and is mutually exclusive with
  # `enable_vpn_gateway` above
  vpn_gateway_id = ""

}
