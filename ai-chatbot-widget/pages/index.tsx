import React, { useState } from 'react';
import Head from 'next/head';
import { MessageCircle, Zap, Shield, DollarSign, ArrowRight, Check, Star } from 'lucide-react';

export default function Home() {
  const [isMenuOpen, setIsMenuOpen] = useState(false);
  const [email, setEmail] = useState('');
  const [selectedPlan, setSelectedPlan] = useState('pro');

  const plans = [
    {
      id: 'basic',
      name: 'Basic',
      price: 29,
      monthly: true,
      features: [
        '1,000 chat messages per month',
        'AI-powered responses',
        'Basic customization',
        'Email support',
        'Widget analytics',
      ],
      color: 'border-gray-300',
      buttonColor: 'bg-gray-600 hover:bg-gray-700',
    },
    {
      id: 'pro',
      name: 'Pro',
      price: 49,
      monthly: true,
      popular: true,
      features: [
        '5,000 chat messages per month',
        'Advanced AI responses',
        'Full customization',
        'Priority support',
        'Advanced analytics',
        'Chat history',
        'Multi-language support',
      ],
      color: 'border-primary-500',
      buttonColor: 'bg-primary-600 hover:bg-primary-700',
    },
    {
      id: 'enterprise',
      name: 'Enterprise',
      price: 99,
      monthly: true,
      features: [
        'Unlimited chat messages',
        'Custom AI training',
        'White-label solution',
        '24/7 phone support',
        'Custom integrations',
        'Dedicated account manager',
        'API access',
        'SLA guarantee',
      ],
      color: 'border-gray-700',
      buttonColor: 'bg-gray-800 hover:bg-gray-900',
    },
  ];

  const features = [
    {
      icon: MessageCircle,
      title: 'AI-Powered Chat',
      description: 'Intelligent responses powered by advanced AI models trained on customer support best practices.',
    },
    {
      icon: Zap,
      title: '5-Minute Setup',
      description: 'Add our widget to any website with just a few lines of code. No developer required.',
    },
    {
      icon: Shield,
      title: '99.9% Uptime',
      description: 'Reliable service with guaranteed uptime and enterprise-grade security.',
    },
    {
      icon: DollarSign,
      title: 'Affordable Pricing',
      description: 'Transparent pricing with no hidden fees. Start generating revenue immediately.',
    },
  ];

  const handleSubscribe = async (planId: string) => {
    try {
      const response = await fetch('/api/checkout', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ planId }),
      });

      const data = await response.json();
      
      if (data.url) {
        window.location.href = data.url;
      }
    } catch (error) {
      console.error('Checkout error:', error);
    }
  };

  const handleEarlyAccess = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      const response = await fetch('/api/early-access', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ email }),
      });

      if (response.ok) {
        setEmail('');
        alert('You\'ll be notified when we launch!');
      }
    } catch (error) {
      console.error('Early access error:', error);
    }
  };

  return (
    <>
      <Head>
        <title>AI Chatbot Widget - Customer Support Automation</title>
        <meta name="description" content="Add AI-powered customer support to any website in 5 minutes. Start at $29/month." />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
      </Head>

      <div className="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100">
        {/* Navigation */}
        <nav className="bg-white shadow-sm">
          <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div className="flex justify-between items-center h-16">
              <div className="flex items-center">
                <MessageCircle className="w-8 h-8 text-primary-600 mr-2" />
                <span className="font-bold text-xl text-gray-900">AI Chatbot</span>
              </div>
              <div className="hidden md:flex items-center space-x-8">
                <a href="#features" className="text-gray-600 hover:text-gray-900">Features</a>
                <a href="#pricing" className="text-gray-600 hover:text-gray-900">Pricing</a>
                <a href="#demo" className="text-gray-600 hover:text-gray-900">Demo</a>
                <button
                  onClick={() => handleSubscribe('pro')}
                  className="bg-primary-600 text-white px-4 py-2 rounded-lg hover:bg-primary-700 transition-colors"
                >
                  Get Started
                </button>
              </div>
              <button
                onClick={() => setIsMenuOpen(!isMenuOpen)}
                className="md:hidden p-2"
              >
                <div className="space-y-1">
                  <div className="w-6 h-0.5 bg-gray-600"></div>
                  <div className="w-6 h-0.5 bg-gray-600"></div>
                  <div className="w-6 h-0.5 bg-gray-600"></div>
                </div>
              </button>
            </div>
          </div>
        </nav>

        {/* Hero Section */}
        <section className="pt-20 pb-16 px-4 sm:px-6 lg:px-8">
          <div className="max-w-7xl mx-auto">
            <div className="text-center">
              <h1 className="text-4xl sm:text-5xl lg:text-6xl font-bold text-gray-900 mb-6">
                AI Customer Support
                <span className="text-primary-600"> Made Simple</span>
              </h1>
              <p className="text-xl text-gray-600 mb-8 max-w-3xl mx-auto">
                Add intelligent customer support to any website in 5 minutes. 
                Powered by advanced AI, built for revenue.
              </p>
              <div className="flex flex-col sm:flex-row gap-4 justify-center">
                <button
                  onClick={() => handleSubscribe('pro')}
                  className="bg-primary-600 text-white px-8 py-3 rounded-lg text-lg font-semibold hover:bg-primary-700 transition-colors flex items-center justify-center"
                >
                  Start Free Trial
                  <ArrowRight className="w-5 h-5 ml-2" />
                </button>
                <a
                  href="#demo"
                  className="bg-white text-primary-600 px-8 py-3 rounded-lg text-lg font-semibold border-2 border-primary-600 hover:bg-primary-50 transition-colors"
                >
                  Try Demo
                </a>
              </div>
            </div>
          </div>
        </section>

        {/* Features Section */}
        <section id="features" className="py-16 px-4 sm:px-6 lg:px-8">
          <div className="max-w-7xl mx-auto">
            <div className="text-center mb-12">
              <h2 className="text-3xl font-bold text-gray-900 mb-4">Why Choose AI Chatbot?</h2>
              <p className="text-xl text-gray-600">Everything you need to automate customer support</p>
            </div>
            <div className="grid md:grid-cols-2 lg:grid-cols-4 gap-8">
              {features.map((feature, index) => (
                <div key={index} className="bg-white p-6 rounded-xl shadow-md hover:shadow-lg transition-shadow">
                  <feature.icon className="w-12 h-12 text-primary-600 mb-4" />
                  <h3 className="text-xl font-semibold text-gray-900 mb-2">{feature.title}</h3>
                  <p className="text-gray-600">{feature.description}</p>
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* Pricing Section */}
        <section id="pricing" className="py-16 px-4 sm:px-6 lg:px-8 bg-white">
          <div className="max-w-7xl mx-auto">
            <div className="text-center mb-12">
              <h2 className="text-3xl font-bold text-gray-900 mb-4">Simple, Transparent Pricing</h2>
              <p className="text-xl text-gray-600">Choose the perfect plan for your business</p>
            </div>
            <div className="grid md:grid-cols-3 gap-8">
              {plans.map((plan) => (
                <div
                  key={plan.id}
                  className={`relative bg-white rounded-2xl shadow-lg p-8 border-2 ${plan.color} ${
                    plan.popular ? 'transform scale-105' : ''
                  }`}
                >
                  {plan.popular && (
                    <div className="absolute -top-4 left-1/2 transform -translate-x-1/2">
                      <span className="bg-primary-600 text-white px-4 py-1 rounded-full text-sm font-semibold">
                        Most Popular
                      </span>
                    </div>
                  )}
                  <div className="text-center mb-6">
                    <h3 className="text-2xl font-bold text-gray-900 mb-2">{plan.name}</h3>
                    <div className="text-4xl font-bold text-gray-900">
                      ${plan.price}
                      <span className="text-lg text-gray-600">/month</span>
                    </div>
                  </div>
                  <ul className="space-y-3 mb-8">
                    {plan.features.map((feature, index) => (
                      <li key={index} className="flex items-start">
                        <Check className="w-5 h-5 text-green-500 mr-2 mt-0.5 flex-shrink-0" />
                        <span className="text-gray-600">{feature}</span>
                      </li>
                    ))}
                  </ul>
                  <button
                    onClick={() => handleSubscribe(plan.id)}
                    className={`w-full py-3 px-6 rounded-lg text-white font-semibold transition-colors ${plan.buttonColor}`}
                  >
                    {plan.id === 'enterprise' ? 'Contact Sales' : 'Get Started'}
                  </button>
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* Demo Section */}
        <section id="demo" className="py-16 px-4 sm:px-6 lg:px-8">
          <div className="max-w-4xl mx-auto">
            <div className="text-center mb-12">
              <h2 className="text-3xl font-bold text-gray-900 mb-4">See It in Action</h2>
              <p className="text-xl text-gray-600">Try our AI chatbot right now</p>
            </div>
            <div className="bg-white rounded-2xl shadow-xl p-8">
              <div className="bg-gray-100 rounded-lg p-6 h-96 flex items-center justify-center">
                <p className="text-gray-600">Interactive demo widget would be displayed here</p>
              </div>
            </div>
          </div>
        </section>

        {/* Early Access Section */}
        <section className="py-16 px-4 sm:px-6 lg:px-8 bg-gray-900 text-white">
          <div className="max-w-4xl mx-auto text-center">
            <h2 className="text-3xl font-bold mb-4">Get Early Access</h2>
            <p className="text-xl mb-8">Be the first to know when we launch</p>
            <form onSubmit={handleEarlyAccess} className="flex flex-col sm:flex-row gap-4 max-w-md mx-auto">
              <input
                type="email"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="Enter your email"
                className="flex-1 px-4 py-3 rounded-lg text-gray-900 focus:outline-none focus:ring-2 focus:ring-primary-500"
                required
              />
              <button
                type="submit"
                className="bg-primary-600 text-white px-6 py-3 rounded-lg font-semibold hover:bg-primary-700 transition-colors"
              >
                Notify Me
              </button>
            </form>
          </div>
        </section>

        {/* Footer */}
        <footer className="bg-gray-100 py-8 px-4 sm:px-6 lg:px-8">
          <div className="max-w-7xl mx-auto text-center">
            <p className="text-gray-600">© 2026 AI Chatbot Widget. All rights reserved.</p>
          </div>
        </footer>
      </div>
    </>
  );
}