# Deploy Jyotish API to Google Cloud Run
# Run this script in PowerShell

param(
    [Parameter(Mandatory=$true)]
    [string]$ProjectId,
    
    [string]$Region = "us-central1",
    [string]$ServiceName = "jyotish-api"
)

Write-Host "==============================================" -ForegroundColor Cyan
Write-Host "  Deploying Jyotish API to Google Cloud Run" -ForegroundColor Cyan
Write-Host "==============================================" -ForegroundColor Cyan
Write-Host ""

# Check if gcloud is installed
$gcloudCheck = Get-Command gcloud -ErrorAction SilentlyContinue
if (-not $gcloudCheck) {
    Write-Host "❌ Error: Google Cloud SDK (gcloud) not found!" -ForegroundColor Red
    Write-Host "   Install from: https://cloud.google.com/sdk/docs/install"
    exit 1
}

# Check if Docker is running
try {
    $dockerCheck = docker ps 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "Docker not running"
    }
} catch {
    Write-Host "❌ Error: Docker is not running!" -ForegroundColor Red
    Write-Host "   Please start Docker Desktop first."
    exit 1
}

Write-Host "✅ Prerequisites check passed" -ForegroundColor Green
Write-Host ""

# Set project
Write-Host "Setting GCP project: $ProjectId" -ForegroundColor Yellow
gcloud config set project $ProjectId
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to set project. Make sure you're authenticated." -ForegroundColor Red
    Write-Host "   Run: gcloud auth login"
    exit 1
}

# Enable APIs
Write-Host ""
Write-Host "Enabling required APIs..." -ForegroundColor Yellow
$apis = @(
    "cloudbuild.googleapis.com",
    "run.googleapis.com",
    "containerregistry.googleapis.com"
)

foreach ($api in $apis) {
    Write-Host "  - Enabling $api"
    gcloud services enable $api --quiet
}

# Build and deploy
Write-Host ""
Write-Host "🚀 Building and deploying..." -ForegroundColor Green
Write-Host "   This may take 3-5 minutes..." -ForegroundColor Gray
Write-Host ""

# Change to script directory
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $scriptDir

# Submit build
gcloud builds submit --config cloudbuild.yaml . --quiet

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "❌ Deployment failed!" -ForegroundColor Red
    Write-Host "   Check the logs above for errors."
    exit 1
}

# Get the service URL
Write-Host ""
Write-Host "Getting service URL..." -ForegroundColor Yellow
$serviceUrl = gcloud run services describe $ServiceName --region $Region --format 'value(status.url)' --quiet

Write-Host ""
Write-Host "==============================================" -ForegroundColor Green
Write-Host "  ✅ Deployment Successful!" -ForegroundColor Green
Write-Host "==============================================" -ForegroundColor Green
Write-Host ""
Write-Host "🌐 Your API URL: $serviceUrl" -ForegroundColor Cyan
Write-Host ""
Write-Host "Test endpoints:" -ForegroundColor Yellow
Write-Host "  Health: ${serviceUrl}/api/ping"
Write-Host "  Chart:  ${serviceUrl}/api/calculate?latitude=27.7172&longitude=85.3240&year=1995&month=8&day=15&hour=14&min=30&sec=0&time_zone=+05:45"
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "  1. Update web_app/src/lib/jyotish-service.ts"
Write-Host "     Change baseURL to: '$serviceUrl'"
Write-Host "  2. Test your web app"
Write-Host "  3. Compare with vedicmarga.com"
Write-Host ""
Write-Host "To view logs:"
Write-Host "  gcloud logging read 'resource.type=cloud_run_revision AND resource.labels.service_name=$ServiceName' --limit=20"
Write-Host ""
Write-Host "To delete service (stop billing):"
Write-Host "  gcloud run services delete $ServiceName --region $Region"
Write-Host ""
