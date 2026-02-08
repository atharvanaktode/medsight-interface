# MedSight Deployment Guide

## Running Locally

### Quick Start
```bash
cd /home/ec2-user/medsight-interface
./start-local.sh
```

This will start:
- Backend on port 3001
- Frontend on port 8080 (accessible from any IP via 0.0.0.0)

### Manual Start

**Backend:**
```bash
cd /home/ec2-user/medsight-interface/backend
npm run dev
```

**Frontend:**
```bash
cd /home/ec2-user/medsight-interface
npm run dev
```

### Access the Application
- If running on EC2: `http://<your-ec2-public-ip>:8080`
- If running locally: `http://localhost:8080`

**Important:** Make sure port 8080 is open in your security group if running on EC2.

---

## Deploying to S3

### Prerequisites
- AWS CLI configured with appropriate credentials
- Frontend built (automatically done by deploy script)

### Deploy
```bash
cd /home/ec2-user/medsight-interface
./deploy-s3.sh
```

This script will:
1. Create a new S3 bucket with a unique name
2. Configure it for static website hosting
3. Set public read permissions
4. Upload all built files from the `dist` folder
5. Display the website URL

### Manual Deployment Steps

1. **Build the frontend:**
```bash
npm run build
```

2. **Create S3 bucket:**
```bash
aws s3 mb s3://your-bucket-name --region us-east-1
```

3. **Configure for static hosting:**
```bash
aws s3 website s3://your-bucket-name \
  --index-document index.html \
  --error-document index.html
```

4. **Set bucket policy for public access:**
```bash
cat > bucket-policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "PublicReadGetObject",
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::your-bucket-name/*"
    }
  ]
}
EOF

aws s3api put-bucket-policy --bucket your-bucket-name --policy file://bucket-policy.json
```

5. **Disable block public access:**
```bash
aws s3api put-public-access-block \
    --bucket your-bucket-name \
    --public-access-block-configuration \
    "BlockPublicAcls=false,IgnorePublicAcls=false,BlockPublicPolicy=false,RestrictPublicBuckets=false"
```

6. **Upload files:**
```bash
aws s3 sync dist s3://your-bucket-name --delete
```

7. **Access your site:**
```
http://your-bucket-name.s3-website-us-east-1.amazonaws.com
```

---

## Backend Deployment Options

The S3 deployment only hosts the frontend. You'll need to deploy the backend separately:

### Option 1: Keep Backend on EC2
- Run backend on EC2 instance
- Update frontend API endpoint to point to EC2 public IP
- Ensure security group allows traffic on port 3001

### Option 2: AWS Lambda + API Gateway
- Package backend as Lambda function
- Create API Gateway endpoint
- Update frontend to use API Gateway URL

### Option 3: AWS ECS/Fargate
- Containerize backend
- Deploy to ECS
- Use Application Load Balancer

### Option 4: AWS Elastic Beanstalk
- Simple deployment for Node.js apps
- Handles scaling automatically

---

## Security Considerations

### For Local Development:
- ✅ Changed host from `localhost` to `0.0.0.0` to accept external connections
- ⚠️ Ensure firewall/security groups only allow trusted IPs

### For S3 Deployment:
- ✅ Public read access enabled for static files
- ⚠️ API keys are in environment variables (not exposed in frontend)
- ⚠️ Backend needs CORS configuration to allow S3 origin
- ⚠️ Consider using CloudFront for HTTPS and better performance

### Backend Security:
- 🔒 Never commit `.env` files with real API keys
- 🔒 Use AWS Secrets Manager or Parameter Store for production
- 🔒 Implement rate limiting
- 🔒 Add authentication if needed

---

## Troubleshooting

### Can't access frontend from browser
- Check EC2 security group allows inbound traffic on port 8080
- Verify the server is listening on 0.0.0.0 (not localhost)
- Check if firewall is blocking the port

### Backend connection errors
- Ensure backend is running on port 3001
- Check CORS configuration in backend
- Verify API keys are set in backend/.env

### S3 deployment issues
- Verify AWS CLI is configured: `aws sts get-caller-identity`
- Check IAM permissions for S3 operations
- Ensure bucket name is globally unique

### Build errors
- Run `npm install` to ensure all dependencies are installed
- Clear cache: `rm -rf node_modules dist && npm install`
