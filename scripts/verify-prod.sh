#!/bin/bash

echo "🔍 Verifying production configuration..."

# Check production environment variables
echo "📝 Checking .env.production..."
required_vars=(
    "MONGODB_URI"
    "NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY"
    "CLERK_SECRET_KEY"
    "NEXT_PUBLIC_CLOUDINARY_CLOUD_NAME"
    "CLOUDINARY_API_KEY"
    "CLOUDINARY_API_SECRET"
    "NEXT_PUBLIC_APP_URL"
    "NEXT_PUBLIC_API_URL"
)

missing_vars=0
for var in "${required_vars[@]}"; do
    if ! grep -q "^${var}=" .env.production; then
        echo "❌ Missing required environment variable: ${var}"
        missing_vars=1
    fi
done

# Check MongoDB connection string
if grep -q "your_password" .env.production; then
    echo "⚠️  Warning: MongoDB password placeholder detected. Update with actual password."
    missing_vars=1
fi

# Check build
echo "🏗️  Testing production build..."
pnpm build

if [ $? -eq 0 ]; then
    echo "✅ Build successful!"
else
    echo "❌ Build failed! Fix build errors before deploying."
    exit 1
fi

if [ $missing_vars -eq 1 ]; then
    echo "❌ Please fix the above issues before deploying."
    echo ""
    echo "Vercel Deployment Checklist:"
    echo "1. Set all environment variables in Vercel project settings"
    echo "2. Update MongoDB password in MONGODB_URI"
    echo "3. Configure Cloudinary credentials"
    echo "4. Verify Clerk authentication keys"
    echo "5. Set NEXT_PUBLIC_APP_URL to: https://edu-xchange-8le2-git-main-saikat-bera04s-projects.vercel.app"
    exit 1
else
    echo "✅ All checks passed! Your project is ready for Vercel deployment."
    echo ""
    echo "Next steps:"
    echo "1. Push your changes to GitHub"
    echo "2. Deploy to Vercel using the following settings:"
    echo "   - Framework Preset: Next.js"
    echo "   - Root Directory: ./"
    echo "   - Build Command: pnpm build"
    echo "   - Install Command: pnpm install"
    echo "   - Output Directory: .next"
    echo ""
    echo "Don't forget to add all environment variables in Vercel project settings!"
fi