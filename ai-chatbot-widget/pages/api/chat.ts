import { NextApiRequest, NextApiResponse } from 'next';
import OpenAI from 'openai';

const openai = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY,
});

export default async function handler(req: NextApiRequest, res: NextApiResponse) {
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  try {
    const { message, conversationHistory = [] } = req.body;

    if (!message) {
      return res.status(400).json({ error: 'Message is required' });
    }

    // System prompt for customer support chatbot
    const systemPrompt = `You are a helpful customer support assistant for an AI chatbot widget service. 
    Your role is to:
    1. Help customers with questions about the AI chatbot widget
    2. Explain pricing plans and features
    3. Provide technical support for widget integration
    4. Handle billing and account questions
    5. Be friendly, professional, and concise
    
    Key information about our service:
    - We offer AI-powered customer support chatbots for websites
    - Pricing: Basic ($29/month), Pro ($49/month), Enterprise ($99/month)
    - Setup takes 5 minutes with just a few lines of code
    - Features include AI responses, customization, analytics, multi-language support
    - We offer email, priority, and 24/7 phone support depending on the plan
    
    Always be helpful and guide users toward the right solution for their needs.`;

    // Format conversation history for OpenAI
    const messages = [
      { role: 'system', content: systemPrompt },
      ...conversationHistory.slice(-6), // Keep last 6 messages for context
      { role: 'user', content: message },
    ];

    const completion = await openai.chat.completions.create({
      model: 'gpt-3.5-turbo',
      messages,
      max_tokens: 300,
      temperature: 0.7,
    });

    const response = completion.choices[0]?.message?.content || 'I apologize, but I\'m having trouble responding right now. Please try again.';

    res.status(200).json({ 
      response: response.trim(),
      usage: completion.usage,
    });
  } catch (error) {
    console.error('Chat API error:', error);
    res.status(500).json({ 
      error: 'Internal server error',
      response: 'I apologize, but I\'m experiencing technical difficulties. Please try again later.',
    });
  }
}