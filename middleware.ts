import { authMiddleware } from '@clerk/nextjs/server';

// List of public routes that don't require authentication
const publicRoutes = [
  '/',
  '/browse',
  '/api/listings(.*)',
  '/api/events(.*)',
  '/api/donated-items(.*)',
  '/_next/static/(.*)',
  '/favicon.ico',
];

// List of routes to ignore
const ignoredRoutes = [
  '/api/test-db(.*)',
  '/api/test-events(.*)',
];

export default authMiddleware({
  publicRoutes,
  ignoredRoutes,
  debug: process.env.NODE_ENV === 'development',
  // Add trusted domains for Vercel deployment
  apiRoutes: [
    '/api/(.*)',
  ],
  publishableKey: process.env.NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY,
  secretKey: process.env.CLERK_SECRET_KEY,
  domain: process.env.NEXT_PUBLIC_APP_URL,
  isSatellite: false,
});

export const config = {
  matcher: ["/((?!.+\\.[\\w]+$|_next).*)", "/", "/(api|trpc)(.*)"],
};