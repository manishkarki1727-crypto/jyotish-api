# Deploy Jyotish API to GCP Project: bahunbaje
# Run this after authenticating with gcloud

$ProjectId = "bahunbaje"
$Region = "us-central1"
$ServiceName = "jyotish-api"

Write-Host "==============================================" -ForegroundColor Cyan
Write-Host "  Deploying Jyotish API to Google Cloud Run" -ForegroundColor Cyan
Write-Host "  Project: $ProjectId" -ForegroundColor Cyan
Write-Host "==============================================" -ForegroundColor Cyan
Write-Host ""

# Check prerequisites
Write-Host "Checking prerequisites..." -ForegroundColor Yellow

$gcloudCheck = Get-Command gcloud -ErrorAction SilentlyContinue
if (-not $gcloudCheck) {
    Write-Host "❌ gcloud not found! Install from: https://cloud.google.com/sdk/docs/install" -ForegroundColor Red
    exit 1
}

# Check Docker
try {
    $null = docker ps 2>$null
    if ($LASTEXITCODE -ne 0) { throw "Docker not running" }
} catch {
    Write-Host "❌ Docker is not running! Please start Docker Desktop." -ForegroundColor Red
    exit 1
}

Write-Host "✅ Prerequisites check passed" -ForegroundColor Green
Write-Host ""

# Set project
Write-Host "Setting GCP project to: $ProjectId" -ForegroundColor Yellow
gcloud config set project $ProjectId
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to set project. You may need to authenticate first:" -ForegroundColor Red
    Write-Host "   gcloud auth login" -ForegroundColor Yellow
    exit 1
}

# Enable required APIs
Write-Host ""
Write-Host "Enabling required APIs..." -ForegroundColor Yellow
gcloud services enable cloudbuild.googleapis.com --quiet
gcloud services enable run.googleapis.com --quiet
gcloud services enable containerregistry.googleapis.com --quiet
Write-Host "✅ APIs enabled" -ForegroundColor Green

# Change to project directory
$projectDir = "$env:USERPROFILE\jyotish-api"
if (-not (Test-Path $projectDir)) {
    Write-Host "❌ Project directory not found: $projectDir" -ForegroundColor Red
    exit 1
}
Set-Location $projectDir

# Deploy
Write-Host ""
Write-Host "🚀 Building and deploying..." -ForegroundColor Green
Write-Host "   This will take 3-5 minutes..." -ForegroundColor Gray
Write-Host ""

gcloud builds submit --config cloudbuild.yaml . --quiet

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "❌ Deployment failed!" -ForegroundColor Red
    Write-Host "   Check the error messages above." -ForegroundColor Red
    exit 1
}

# Get service URL
Write-Host ""
Write-Host "Getting service URL..." -ForegroundColor Yellow
$serviceUrl = gcloud run services describe $ServiceName --region $Region --format 'value(status.url)' --quiet 2>$null

if (-not $serviceUrl) {
    Write-Host "⚠️ Could not get service URL automatically." -ForegroundColor Yellow
    $serviceUrl = "https://$ServiceName-[random]-$Region.a.run.app"
}

Write-Host ""
Write-Host "==============================================" -ForegroundColor Green
Write-Host "  ✅ Deployment Successful!" -ForegroundColor Green
Write-Host "==============================================" -ForegroundColor Green
Write-Host ""
Write-Host "🌐 Your API URL: $serviceUrl" -ForegroundColor Cyan
Write-Host ""
Write-Host "Test your API:" -ForegroundColor Yellow
Write-Host "  curl $serviceUrl/api/ping"
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Yellow
Write-Host "  1. Update web_app/src/lib/jyotish-service.ts"
Write-Host "     baseURL: '$serviceUrl'"
Write-Host "  2. Restart your web app"
Write-Host "  3. Test chart calculations!"
Write-Host ""

# Save URL to file
$serviceUrl | Out-File -FilePath "$env:USERPROFILE\Desktop\Astrology\API_URL.txt" -Encoding UTF8
Write-Host "💾 API URL saved to: API_URL.txt" -ForegroundColor Gray
