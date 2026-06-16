#!/bin/bash

# AWS Resource Check - Quick billing audit
# Usage: ./check-aws-resources.sh

#  [profile] [region]

PROFILE=${1:-dev}
REGION=${2:-ap-south-1}

print_header() {
  echo ""
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "$1"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
}

print_section() {
  echo ""
  echo "▶ $1"
  echo "────────────────────────────────────────"
}

count_resources() {
  local count=$1
  if [ "$count" -eq 0 ]; then
    echo "✓ None (clean)"
  else
    echo "⚠ Found: $count"
  fi
}

clear
print_header "AWS Resource Check"
echo "Profile: $PROFILE | Region: $REGION"

# EC2 Instances (only active)
print_section "EC2 Instances (Running/Stopped)"
INSTANCES=$(aws ec2 describe-instances \
  --profile $PROFILE \
  --region $REGION \
  --filters "Name=instance-state-name,Values=running,stopped,stopping,pending" \
  --query 'Reservations[*].Instances[*].[InstanceId,InstanceType,State.Name,Tags[?Key==`Name`].Value|[0]]' \
  --output text 2>/dev/null)

if [ -z "$INSTANCES" ]; then
  echo "✓ None (clean)"
else
  echo "$INSTANCES" | awk '{printf "%-20s %-12s %-12s %s\n", $1, $2, $3, $4}'
fi

# NAT Gateways (EXPENSIVE!)
print_section "NAT Gateways ($30-40/month each)"
NAT_COUNT=$(aws ec2 describe-nat-gateways \
  --profile $PROFILE \
  --region $REGION \
  --filter "Name=state,Values=available,pending" \
  --query 'length(NatGateways)' \
  --output text 2>/dev/null)
count_resources ${NAT_COUNT:-0}

if [ "${NAT_COUNT:-0}" -gt 0 ]; then
  aws ec2 describe-nat-gateways \
    --profile $PROFILE \
    --region $REGION \
    --filter "Name=state,Values=available,pending" \
    --query 'NatGateways[*].[NatGatewayId,State]' \
    --output text
fi

# Elastic IPs (cost if unattached)
print_section "Elastic IPs ($3-5/month if unattached)"
EIP_COUNT=$(aws ec2 describe-addresses \
  --profile $PROFILE \
  --region $REGION \
  --query 'length(Addresses)' \
  --output text 2>/dev/null)
count_resources ${EIP_COUNT:-0}

if [ "${EIP_COUNT:-0}" -gt 0 ]; then
  aws ec2 describe-addresses \
    --profile $PROFILE \
    --region $REGION \
    --query 'Addresses[*].[PublicIp,AllocationId,InstanceId]' \
    --output text | awk '{printf "%-16s %-25s %s\n", $1, $2, ($3 == "None" ? "⚠ UNATTACHED" : $3)}'
fi

# EBS Volumes
print_section "EBS Volumes (storage cost)"
VOL_COUNT=$(aws ec2 describe-volumes \
  --profile $PROFILE \
  --region $REGION \
  --query 'length(Volumes)' \
  --output text 2>/dev/null)
count_resources ${VOL_COUNT:-0}

if [ "${VOL_COUNT:-0}" -gt 0 ]; then
  aws ec2 describe-volumes \
    --profile $PROFILE \
    --region $REGION \
    --query 'Volumes[*].[VolumeId,Size,VolumeType,State]' \
    --output text | awk '{printf "%-20s %3dGB %-6s %s\n", $1, $2, $3, ($4 == "available" ? "⚠ UNATTACHED" : $4)}'
fi

# Load Balancers
print_section "Load Balancers ($15-20/month each)"
LB_COUNT=$(aws elbv2 describe-load-balancers \
  --profile $PROFILE \
  --region $REGION \
  --query 'length(LoadBalancers)' \
  --output text 2>/dev/null)
count_resources ${LB_COUNT:-0}

if [ "${LB_COUNT:-0}" -gt 0 ]; then
  aws elbv2 describe-load-balancers \
    --profile $PROFILE \
    --region $REGION \
    --query 'LoadBalancers[*].[LoadBalancerName,Type,State.Code]' \
    --output text
fi

# RDS
print_section "RDS Databases (varies by instance)"
RDS_COUNT=$(aws rds describe-db-instances \
  --profile $PROFILE \
  --region $REGION \
  --query 'length(DBInstances)' \
  --output text 2>/dev/null)
count_resources ${RDS_COUNT:-0}

if [ "${RDS_COUNT:-0}" -gt 0 ]; then
  aws rds describe-db-instances \
    --profile $PROFILE \
    --region $REGION \
    --query 'DBInstances[*].[DBInstanceIdentifier,DBInstanceClass,Engine,DBInstanceStatus]' \
    --output text
fi

# VPCs
print_section "VPCs (free)"
VPC_COUNT=$(aws ec2 describe-vpcs \
  --profile $PROFILE \
  --region $REGION \
  --query 'length(Vpcs)' \
  --output text 2>/dev/null)
echo "Total: ${VPC_COUNT:-0}"

# S3 Buckets
print_section "S3 Buckets"
S3_BUCKETS=$(aws s3 ls --profile $PROFILE 2>/dev/null | wc -l | xargs)
echo "Total: ${S3_BUCKETS:-0}"

# Lambda
print_section "Lambda Functions (usually free tier)"
LAMBDA_COUNT=$(aws lambda list-functions \
  --profile $PROFILE \
  --region $REGION \
  --query 'length(Functions)' \
  --output text 2>/dev/null)
echo "Total: ${LAMBDA_COUNT:-0}"

# Cost
print_header "Current Month Cost"
START_DATE=$(date -u -v1d +%Y-%m-%d)
END_DATE=$(date -u +%Y-%m-%d)
COST=$(aws ce get-cost-and-usage \
  --profile $PROFILE \
  --time-period Start=$START_DATE,End=$END_DATE \
  --granularity MONTHLY \
  --metrics BlendedCost \
  --query 'ResultsByTime[0].Total.BlendedCost.Amount' \
  --output text 2>/dev/null)

if [ ! -z "$COST" ]; then
  printf "💰 \$%.2f USD\n" $COST
else
  echo "Cost Explorer not available"
fi

print_header "✓ Check Complete"
echo ""
