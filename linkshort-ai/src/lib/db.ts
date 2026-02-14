import { sql } from '@vercel/postgres';

// Database connection and utilities
export async function getConnection() {
  return sql;
}

// Types for our database
export interface Link {
  id: string;
  original_url: string;
  short_code: string;
  user_id: string;
  created_at: Date;
  clicks: number;
}

export interface User {
  id: string;
  email: string;
  stripe_customer_id?: string;
  created_at: Date;
}

export interface Analytics {
  id: string;
  link_id: string;
  ip: string;
  user_agent: string;
  referer: string;
  created_at: Date;
}

// Database helper functions
export async function createTables() {
  const db = await getConnection();
  
  try {
    // Create users table
    await db`
      CREATE TABLE IF NOT EXISTS users (
        id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
        email VARCHAR(255) UNIQUE NOT NULL,
        stripe_customer_id VARCHAR(255),
        created_at TIMESTAMP DEFAULT NOW()
      );
    `;

    // Create links table
    await db`
      CREATE TABLE IF NOT EXISTS links (
        id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
        original_url TEXT NOT NULL,
        short_code VARCHAR(10) UNIQUE NOT NULL,
        user_id UUID REFERENCES users(id) ON DELETE CASCADE,
        created_at TIMESTAMP DEFAULT NOW(),
        clicks INTEGER DEFAULT 0
      );
    `;

    // Create analytics table
    await db`
      CREATE TABLE IF NOT EXISTS analytics (
        id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
        link_id UUID REFERENCES links(id) ON DELETE CASCADE,
        ip VARCHAR(45),
        user_agent TEXT,
        referer TEXT,
        created_at TIMESTAMP DEFAULT NOW()
      );
    `;

    console.log('✅ Database tables created successfully');
  } catch (error) {
    console.error('❌ Error creating tables:', error);
    throw error;
  }
}

// Link operations
export async function createLink(originalUrl: string, shortCode: string, userId: string) {
  const db = await getConnection();
  
  const result = await db`
    INSERT INTO links (original_url, short_code, user_id)
    VALUES (${originalUrl}, ${shortCode}, ${userId})
    RETURNING id, original_url, short_code, user_id, created_at, clicks
  `;
  
  return result[0];
}

export async function getLinkByShortCode(shortCode: string) {
  const db = await getConnection();
  
  const result = await db`
    SELECT * FROM links WHERE short_code = ${shortCode}
  `;
  
  return result[0] || null;
}

export async function incrementLinkClicks(linkId: string) {
  const db = await getConnection();
  
  await db`
    UPDATE links SET clicks = clicks + 1 WHERE id = ${linkId}
  `;
}

export async function recordAnalytics(linkId: string, ip: string, userAgent: string, referer: string) {
  const db = await getConnection();
  
  await db`
    INSERT INTO analytics (link_id, ip, user_agent, referer)
    VALUES (${linkId}, ${ip}, ${userAgent}, ${referer})
  `;
}

export async function getUserLinks(userId: string) {
  const db = await getConnection();
  
  const result = await db`
    SELECT * FROM links WHERE user_id = ${userId} ORDER BY created_at DESC
  `;
  
  return result;
}

export async function getLinkAnalytics(linkId: string) {
  const db = await getConnection();
  
  const result = await db`
    SELECT * FROM analytics WHERE link_id = ${linkId} ORDER BY created_at DESC
  `;
  
  return result;
}