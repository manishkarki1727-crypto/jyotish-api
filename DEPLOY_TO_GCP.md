# Deploy Jyotish API to Google Cloud Run

## Prerequisites

1. **Google Cloud SDK** installed: https://cloud.google.com/sdk/docs/install
2. **Docker Desktop** installed: https://www.docker.com/products/docker-desktop
3. **GCP Project** created and billing enabled
4. **Cloud Run API** enabled

## Step 1: Authenticate

Open PowerShell and run:

```powershell
# Login to GCP
gcloud auth login

# Set your project (replace with your project ID)
gcloud config set project YOUR_PROJECT_ID

# Enable required APIs
gcloud services enable cloudbuild.googleapis.com
 gcloud services enable run.googleapis.com
 gcloud services enable containerregistry.googleapis.com
```

## Step 2: Deploy (Choose One Method)

### Method A: Using Cloud Build (Recommended - Fully Automated)

```powershell
cd $env:USERPROFILE\jyotish-api

# Submit build and deploy
gcloud builds submit --config cloudbuild.yaml .
```

This will:
1. Build the Docker image
2. Push to Container Registry
3. Deploy to Cloud Run
4. Give you a public URL

### Method B: Manual Step-by-Step

```powershell
cd $env:USERPROFILE\jyotish-api

# Build the Docker image
docker build -t gcr.io/YOUR_PROJECT_ID/jyotish-api:latest .

# Configure Docker to use gcloud credentials
gcloud auth configure-docker

# Push to Container Registry
docker push gcr.io/YOUR_PROJECT_ID/jyotish-api:latest

# Deploy to Cloud Run
gcloud run deploy jyotish-api `
  --image gcr.io/YOUR_PROJECT_ID/jyotish-api:latest `
  --platform managed `
  --region us-central1 `
  --allow-unauthenticated `
  --port 8080 `
  --memory 512Mi `
  --cpu 1
```

## Step 3: Get Your URL

After deployment, you'll see:
```
Service [jyotish-api] revision [jyotish-api-00001] has been deployed
Service URL: https://jyotish-api-xxx-uc.a.run.app
```

**Copy this URL!** This is your API endpoint.

## Step 4: Update Your Web App

Edit `web_app/src/lib/jyotish-service.ts`:

```typescript
const JYOTISH_API_CONFIG = {
  baseURL: 'https://jyotish-api-xxx-uc.a.run.app',  // Your Cloud Run URL
  timeout: 10000,
  retries: 2,
};
```

## Step 5: Test

Test your deployed API:

```bash
curl https://jyotish-api-xxx-uc.a.run.app/api/ping

# Should return: {"pong":"success"}
```

## Troubleshooting

### Build fails?
```powershell
# Check Docker is running
docker ps

# Try building locally first
docker build -t jyotish-api:test .
```

### Permission denied?
```powershell
# Make sure you have Cloud Build permissions
gcloud projects add-iam-policy-binding YOUR_PROJECT_ID `
  --member="user:YOUR_EMAIL@gmail.com" `
  --role="roles/cloudbuild.builds.editor"
```

### API returns 500?
```powershell
# Check logs
gcloud logging read "resource.type=cloud_run_revision AND resource.labels.service_name=jyotish-api" --limit=50
```

## Costs

- **Cloud Run**: Free tier includes 2 million requests/month
- **Cloud Build**: Free tier includes 120 build-minutes/day
- **Container Registry**: Small storage fees (~$0.026/GB/month)

**Estimated cost for testing**: $0 (within free tier)

## Next Steps After Deployment

1. ✅ Update web app with new API URL
2. ✅ Test chart calculation
3. ✅ Compare results with vedicmarga.com
4. 🎉 Enjoy accurate Vedic calculations!

## Cleanup (if needed)

To delete and stop charges:
```powershell
# Delete Cloud Run service
gcloud run services delete jyotish-api --region us-central1

# Delete container images
gcloud container images delete gcr.io/YOUR_PROJECT_ID/jyotish-api:latest --force-delete-tags
```
