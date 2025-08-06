#FOR LINUX USE THIS AMI = "ami-0e0e417dfa2028266"
#FOR UBUNTU SERVER 22.04 USE THIS AMI = "ami-09b0a86a2c84101e1"
#FOR WINDOWS USE THIS AMI = "ami-0c0d49e8adba807ec"

aws_region = "ap-south-1"

# VPC configurations
vpcs = {
  "DEV" = {
    vpc_name           = "zarthi-dev-vpc"
    vpc_cidr_block     = "10.100.0.0/16"
    public_subnets     = ["10.100.0.0/20"]
    private_subnets    = ["10.100.32.0/20"]
    create_nat_gateway = true
    enable_flow_logs   = true
    flow_log_bucket    = "zarthi-dev-vpc-flow-logs"
  }
}

availability_zones = ["ap-south-1a", "ap-south-1b"]

# VPC Flow logs bucket
flow_log_bucket = [
  "zarthi-dev-vpc-flow-logs"
]

# keypair
#key_name = "rwin-prod"

# EC2 servers list
instances = [
  {
    vpc_key             = "DEV"
    ami_id              = "ami-09b0a86a2c84101e1"
    instance_type       = "t3.micro"
    subnet_index        = 0
    name                = "API-Gateway"
    subnet_type         = "public"
    ebs_volume_type     = "gp3"
    ebs_volume_size     = 250
    security_group_name = "zarthi-dev-apigw-sg"
    associate_eip       = true
    os_type             = "linux"
    key_name            = "API-Gateway-key"
    #secondary_ebs_volume_type  = "gp3"
    #secondary_ebs_volume_size  = "1"
  },
  {
    vpc_key             = "DEV"
    ami_id              = "ami-05b85154f69f6bcb3"
    instance_type       = "t3.micro"
    subnet_index        = 0
    name                = "windows-server"
    subnet_type         = "public"
    ebs_volume_type     = "gp3"
    ebs_volume_size     = 250
    security_group_name = "zarthi-dev-win-sg"
    associate_eip       = true
    os_type             = "windows"
    key_name            = "windows-server-key"
    #secondary_ebs_volume_type  = "gp3"
    #secondary_ebs_volume_size  = "1"
  }
]

# Security group configurations (combined)
# SG FOR API-Gateway server
security_groups_ids = [
  {
    name    = "zarthi-dev-apigw-sg"
    vpc_key = "DEV"
    ingress_rules = [
      {
        description = "Allow SSH Centilytics"
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
      },
      {
        description = "Allow HTTP"
        from_port   = 80
        to_port     = 80
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]
    egress_rules = [
      {
        description = "Allow all outbound traffic"
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]
  },
  # SG FOR windows server
  {
    name    = "zarthi-dev-win-sg"
    vpc_key = "DEV"
    ingress_rules = [
      {
        description = "Allow RDP access for centilytics IPs"
        from_port   = 3389
        to_port     = 3389
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
      },
      {
        description = "Allow RDP access for Dhanush IPs"
        from_port   = 8080
        to_port     = 8080
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]
    egress_rules = [
      {
        description = "Allow all outbound traffic"
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
      }
    ]
  }
]

# S3 bucket configs
s3_buckets = {
  "zarthi-dev-vpc-flow-logs" = {
    public_access_block = {
      block_public_acls       = true
      ignore_public_acls      = true
      block_public_policy     = true
      restrict_public_buckets = true
    }
    versioning     = true
    encryption     = true
    apply_policy   = false
    bucket_logging = false
  }
}

#ECR

ecr_repositories = [
  {
    name                 = "zarthi-dev-ecr"
    image_tag_mutability = "IMMUTABLE"
    scan_on_push         = true
    encryption_type      = "KMS"
    kms_key_arn          = ""

    lifecycle_policy = {
      rule_priority = 1
      description   = "Expire untagged images after 30 days"
      tag_status    = "untagged"
      count_type    = "sinceImagePushed"
      count_number  = 30
      count_unit    = "days"
    }
  }
]

common_tags = {
  Environment = "dev"
  Owner       = "DevOps"
  Terraform   = "true"
}


#Cloudfront

origins = [
  {
    domain_name = "zarthi-dev.s3.amazonaws.com"
    origin_id   = "s3-origin"
    origin_type = "s3"
  },
  {
    domain_name = "zarthi-dev-1449760593.ap-south-1.elb.amazonaws.com"
    origin_id   = "alb-origin"
    origin_type = "alb"
  }
]


#ALB

albs = {
  demo-alb = {
    alb_name              = "alb-1"
    alb_internal          = false
    listener_port         = 80
    listener_protocol     = "HTTP"
    target_group_port     = 80
    target_group_protocol = "HTTP"
    vpc_id                = "vpc-0ff7820c1c10415e2"
    subnet_ids            = ["subnet-0e2add28590b773a7", "subnet-039b835ce74975e31"]
    ingress_cidrs         = ["0.0.0.0/0"]
    tags = {
      Environment = "stage"
      Owner       = "stage-user"
    }
  }

  app-alb = {
    alb_name              = "alb-2"
    alb_internal          = true
    listener_port         = 443
    listener_protocol     = "HTTP"
    target_group_port     = 8080
    target_group_protocol = "HTTP"
    vpc_id                = "vpc-0ff7820c1c10415e2"
    subnet_ids            = ["subnet-0e2add28590b773a7", "subnet-039b835ce74975e31"]
    ingress_cidrs         = ["10.0.0.0/16"]
    tags = {
      Environment = "stage"
      Owner       = "stage-user"
    }
  }
}
