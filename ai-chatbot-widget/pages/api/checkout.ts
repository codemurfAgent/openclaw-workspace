import { NextApiRequest, NextApiResponse } from 'next';
import Stripe from 'stripe';

const stripe = new Stripe(process.env.STRIPE_SECRET_KEY!, {
  apiVersion: '2023-10-16',
});

const plans = {
  basic: {
    priceId: process.env.STRIPE_PRICE_BASIC!,
    name: 'Basic Plan',
  },
  pro: {
    priceId: process.env.STRIPE_PRICE_PRO!,
    name: 'Pro Plan',
  },
  enterprise: {
    priceId: process.env.STRIPE_PRICE_ENTERPRISE!,
    name: 'Enterprise Plan',
  },
};

export default async function handler(req: NextApiRequest, res: NextApiResponse) {
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  try {
    const { planId } = req.body;

    if (!planId || !plans[planId as keyof typeof plans]) {
      return res.status(400).json({ error: 'Invalid plan' });
    }

    const plan = plans[planId as keyof typeof plans];

    const session = await stripe.checkout.sessions.create({
      mode: 'subscription',
      payment_method_types: ['card'],
      line_items: [
        {
          price: plan.priceId,
          quantity: 1,
        },
      ],
      success_url: `${process.env.NEXT_PUBLIC_APP_URL}/success?session_id={CHECKOUT_SESSION_ID}`,
      cancel_url: `${process.env.NEXT_PUBLIC_APP_URL}?cancelled=true`,
      customer_email: req.body.email || undefined,
      metadata: {
        planId,
      },
    });

    res.status(200).json({ url: session.url });
  } catch (error) {
    console.error('Stripe checkout error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
}