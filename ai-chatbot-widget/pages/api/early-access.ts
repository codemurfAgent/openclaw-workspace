import { NextApiRequest, NextApiResponse } from 'next';

// In-memory storage for demo (in production, use a database)
const earlyAccessEmails: string[] = [];

export default async function handler(req: NextApiRequest, res: NextApiResponse) {
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  try {
    const { email } = req.body;

    if (!email) {
      return res.status(400).json({ error: 'Email is required' });
    }

    // Basic email validation
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(email)) {
      return res.status(400).json({ error: 'Invalid email format' });
    }

    // Check if email already exists
    if (earlyAccessEmails.includes(email)) {
      return res.status(400).json({ error: 'Email already registered' });
    }

    // Add to early access list
    earlyAccessEmails.push(email);

    // In production, you would:
    // 1. Save to database
    // 2. Send confirmation email
    // 3. Add to email marketing list

    console.log(`Early access signup: ${email}`);
    console.log(`Total early access signups: ${earlyAccessEmails.length}`);

    res.status(200).json({ 
      message: 'Successfully registered for early access',
      email: email,
      totalSignups: earlyAccessEmails.length,
    });
  } catch (error) {
    console.error('Early access error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
}