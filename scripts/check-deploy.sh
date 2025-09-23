#!/bin/bash

echo "🔍 Checking deployment readiness..."

# Check if required env variables exist in .env.local
echo "📝 Checking environment variables..."
required_vars=(
    "MONGODB_URI"
    "NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY"
    "CLERK_SECRET_KEY"
    "NEXT_PUBLIC_CLOUDINARY_CLOUD_NAME"
    "CLOUDINARY_API_KEY"
    "CLOUDINARY_API_SECRET"
)

missing_vars=0
for var in "${required_vars[@]}"; do
    if ! grep -q "^${var}=" .env.local; then
        echo "❌ Missing required environment variable: ${var}"
        missing_vars=1
    fi
done

# Check if MongoDB URI is not localhost
if grep -q "mongodb://localhost" .env.local; then
    echo "⚠️  Warning: MongoDB URI is set to localhost. Update to production URI before deploying."
    missing_vars=1
fi

# Check build
echo "🏗️  Testing build process..."
pnpm build

if [ $? -eq 0 ]; then
    echo "✅ Build successful!"
else
    echo "❌ Build failed! Fix build errors before deploying."
    exit 1
fi

if [ $missing_vars -eq 1 ]; then
    echo "❌ Please fix the above issues before deploying."
    exit 1
else
    echo "✅ All checks passed! Your project is ready for deployment."
    echo ""
    echo "Next steps:"
    echo "1. Create a new project on Vercel"
    echo "2. Connect your GitHub repository"
    echo "3. Add all environment variables from .env.local to Vercel"
    echo "4. Deploy!"
fi