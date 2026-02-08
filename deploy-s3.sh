#!/bin/bash

# MedSight S3 Deployment Script
# This script creates an S3 bucket, configures it for static website hosting,
# and uploads the built frontend files

BUCKET_NAME="medsight-frontend-$(date +%s)"
REGION="us-east-1"

echo "=========================================="
echo "MedSight S3 Deployment"
echo "=========================================="
echo ""

# Check if AWS CLI is configured
if ! aws sts get-caller-identity &> /dev/null; then
    echo "Error: AWS CLI is not configured. Please run 'aws configure' first."
    exit 1
fi

echo "Creating S3 bucket: $BUCKET_NAME"
aws s3 mb s3://$BUCKET_NAME --region $REGION

echo ""
echo "Configuring bucket for static website hosting..."
aws s3 website s3://$BUCKET_NAME --index-document index.html --error-document index.html

echo ""
echo "Setting bucket policy for public read access..."
cat > /tmp/bucket-policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "PublicReadGetObject",
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::$BUCKET_NAME/*"
    }
  ]
}
EOF

aws s3api put-bucket-policy --bucket $BUCKET_NAME --policy file:///tmp/bucket-policy.json

echo ""
echo "Disabling block public access..."
aws s3api put-public-access-block \
    --bucket $BUCKET_NAME \
    --public-access-block-configuration \
    "BlockPublicAcls=false,IgnorePublicAcls=false,BlockPublicPolicy=false,RestrictPublicBuckets=false"

echo ""
echo "Uploading files to S3..."
aws s3 sync /home/ec2-user/medsight-interface/dist s3://$BUCKET_NAME --delete

echo ""
echo "=========================================="
echo "Deployment Complete!"
echo "=========================================="
echo ""
echo "Website URL: http://$BUCKET_NAME.s3-website-$REGION.amazonaws.com"
echo "Bucket Name: $BUCKET_NAME"
echo ""
echo "Note: The backend still needs to be deployed separately."
echo "Consider using AWS Lambda, EC2, or ECS for the backend."
echo "=========================================="
