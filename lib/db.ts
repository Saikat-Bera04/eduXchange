import mongoose from 'mongoose';

declare global {
  var mongoose: {
    conn: typeof mongoose | null;
    promise: Promise<typeof mongoose> | null;
  };
}

if (!process.env.MONGODB_URI) {
  throw new Error(
    'Please define the MONGODB_URI environment variable inside .env.local or .env.production'
  );
}

const MONGODB_URI = process.env.MONGODB_URI;

/**
 * Global is used here to maintain a cached connection across hot reloads
 * in development. This prevents connections growing exponentially
 * during API Route usage.
 */
let cached = global.mongoose;

if (!cached) {
  cached = global.mongoose = { conn: null, promise: null };
}

async function dbConnect() {
  try {
    if (cached.conn) {
      return cached.conn;
    }

    if (!cached.promise) {
      const opts = {
        bufferCommands: false,
        maxPoolSize: 10,
        serverSelectionTimeoutMS: 10000,
        socketTimeoutMS: 45000,
        family: 4, // Use IPv4, skip trying IPv6
        retryWrites: true,
        retryReads: true,
        connectTimeoutMS: 10000,
      };

      mongoose.set('strictQuery', true);

      cached.promise = mongoose.connect(MONGODB_URI, opts).then((mongoose) => {
        console.log('✅ Connected to MongoDB Atlas');
        return mongoose;
      });
    }

    try {
      cached.conn = await cached.promise;
    } catch (e) {
      cached.promise = null;
      console.error('❌ MongoDB connection error:', e);
      throw new Error('Failed to connect to MongoDB. Check your connection string and network.');
    }

    // Add connection error handler
    mongoose.connection.on('error', (error) => {
      console.error('❌ MongoDB connection error:', error);
      if (error.name === 'MongoNetworkError') {
        console.log('Attempting to reconnect to MongoDB...');
        mongoose.connect(MONGODB_URI).catch(console.error);
      }
    });

    // Add disconnection handler
    mongoose.connection.on('disconnected', () => {
      console.log('⚠️ MongoDB disconnected. Attempting to reconnect...');
      mongoose.connect(MONGODB_URI).catch(console.error);
    });

    return cached.conn;
  } catch (error) {
    console.error('❌ Database connection error:', error);
    throw new Error('Failed to initialize database connection');
  }
}

export default dbConnect;
