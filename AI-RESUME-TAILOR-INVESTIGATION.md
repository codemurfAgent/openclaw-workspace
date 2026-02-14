# AI Resume Tailor - Investigation Report

**Investigated By:** Devin (Developer) 💻
**Date:** February 14, 2026
**Status:** ⏳ IN PROGRESS

---

## Executive Summary

Ben needs help investigating a new product concept: **AI Resume Tailor**. This is being proposed as an alternative to the existing AI Chatbot Widget and URL Shortener projects for achieving the $200 MRR revenue goal.

**Key Question:** Should we pivot from the current projects to build AI Resume Tailor, or continue with the current deployment?

---

## Product Analysis: AI Resume Tailor

### Value Proposition
- **Core Problem:** Job seekers spend 2+ hours per application tailoring resumes to job descriptions
- **Solution:** AI-powered resume optimization that matches a user's resume to specific job requirements
- **Time Savings:** Reduces application time from 2 hours to 5 minutes
- **Pricing Model:** $9 per resume (one-time payment)

### Business Case

#### Advantages:
- **Clear Value Proposition:** Time savings are tangible and measurable
- **Large Market:** Millions of job seekers actively applying to jobs
- **Low Friction Pricing:** $9 is a impulse purchase price point
- **Viral Potential:** Job seekers share results on LinkedIn/Twitter
- **Simple Revenue Model:** One-time payments = no churn management

#### Challenges:
- **High Competition:** Resume.ai, Jobscan, Teal, and others exist
- **Market Saturation:** Many similar tools in the space
- **Customer Acquisition Cost:** Job seekers are price-sensitive
- **Platform Dependence:** Relies on ATS parsing accuracy
- **Legal/Ethical Concerns:** Some companies frown on AI-generated resumes

---

## Current Workspace Projects Comparison

### Project 1: AI Chatbot Widget
- **Status:** ✅ Code Complete
- **Time to Deploy:** 1-2 hours (Vercel)
- **Pricing:** $29-99/month (subscription)
- **MRR Goal:** 7-10 customers for $200 MRR
- **Advantage:** Recurring revenue, SaaS model, already built
- **Timeline:** Revenue possible in 24-48 hours after deployment

### Project 2: URL Shortener
- **Status:** ✅ Code Complete
- **Time to Deploy:** 2-3 hours (self-hosted)
- **Pricing:** Not yet defined
- **MRR Goal:** TBD
- **Advantage:** Ready to deploy, simple infrastructure
- **Timeline:** Deployment ready, revenue model needs work

### Project 3: AI Resume Tailor (NEW)
- **Status:** ❌ Not started
- **Time to Build:** 3-4 hours (estimated)
- **Pricing:** $9 per resume (one-time)
- **Revenue Goal:** 23 sales for $200 (non-recurring)
- **Advantage:** Clear value prop, low-friction pricing
- **Timeline:** Build + deploy = 5-6 hours minimum

---

## Technical Requirements for AI Resume Tailor

### Core Features Needed:
1. **Resume Upload** (PDF, DOCX parsing)
2. **Job Description Input** (text paste or URL scrape)
3. **AI Analysis** (GPT-4 for semantic matching)
4. **Optimization Suggestions** (keywords, skills, format)
5. **Resume Generation** (PDF output)
6. **Payment Processing** (Stripe Checkout)

### Tech Stack Recommendation:
```
Frontend: Next.js 14 + TypeScript
Backend: Vercel API Routes (Node.js)
AI: OpenAI GPT-4 API
Payments: Stripe Checkout (one-time payment)
File Processing: pdf-parse, mammoth (DOCX)
Deployment: Vercel
```

### Estimated Development Time:
- **MVP Build:** 3-4 hours
- **Testing:** 1 hour
- **Deployment:** 1 hour
- **Total Time to Revenue:** 5-6 hours

---

## Competitive Analysis

### Existing Competitors:
1. **Resume.ai** - $29/month subscription
2. **Jobscan** - $49.95/month subscription
3. **Teal** - Freemium + $9/week premium
4. **Kickresume** - $19/month subscription
5. **Rezi** - $29/month subscription

### Our Competitive Edge:
- **One-time Payment:** Unlike competitors who charge subscriptions
- **Lower Price:** $9 vs. $19-49/month
- **Faster Time to Value:** 5 minutes vs. 30+ minutes
- **No Account Required:** Frictionless experience

---

## Revenue Projection Analysis

### AI Resume Tailor (One-time payments)
- **Revenue Model:** $9 per resume (one-time)
- **Break-even:** 23 sales = $207
- **Churn:** 100% (one-time purchase)
- **Lifetime Value (LTV):** $9 per customer
- **Revenue Velocity:** Fast, but not recurring

### AI Chatbot Widget (Subscription)
- **Revenue Model:** $29-99/month (subscription)
- **Break-even:** 4-7 customers = $203-294
- **Churn:** 5-10% (industry standard for SaaS)
- **Lifetime Value (LTV):** $348-1,188 per year
- **Revenue Velocity:** Slower start, compounding over time

---

## Recommendation

### Option A: Continue with Current Projects (RECOMMENDED)

**Why:**
1. **Time to Revenue:** Faster - deploy in 1-3 hours vs. 5-6 hours building new
2. **Code Complete:** Both projects are ready to ship
3. **SaaS Model:** Subscription revenue = long-term compounding
4. **Team Aligned:** Devin and Aric already assigned tasks
5. **Lower Risk:** Proven tech stack vs. building from scratch

**Action Plan:**
1. Deploy AI Chatbot Widget (Vercel) - 1-2 hours
2. Deploy URL Shortener (self-hosted) - 2-3 hours
3. Monitor revenue for 48 hours
4. Pivot to Resume Tailor only if both projects fail

---

### Option B: Pivot to AI Resume Tailor

**Why Consider:**
1. Clearer value proposition for end users
2. One-time payments = easier sales
3. Viral potential on LinkedIn
4. Simpler product = faster user onboarding

**Risks:**
1. 5-6 hours to build vs. 1-3 hours to deploy
2. Abandoning 2 completed projects
3. No recurring revenue (one-time payments)
4. Starting from scratch on timeline

---

## Technical Implementation Plan (If We Pivot)

### Phase 1: Setup (30 minutes)
```bash
# Create new project
npx create-next-app@latest ai-resume-tailor --typescript --tailwind --app
cd ai-resume-tailor

# Install dependencies
npm install openai stripe pdf-parse mammoth pdfkit
```

### Phase 2: Core Features (2.5 hours)
- Upload form for resume (PDF/DOCX)
- Job description input field
- AI processing API route
- Resume generation API

### Phase 3: Payment Integration (1 hour)
- Stripe Checkout setup
- Success/failure pages
- Webhook handling

### Phase 4: Testing & Deploy (1 hour)
- Test file parsing
- Test AI optimization
- Test payment flow
- Deploy to Vercel

---

## Decision Matrix

| Factor | AI Chatbot | URL Shortener | Resume Tailor |
|--------|------------|---------------|---------------|
| Time to Revenue | 1-2 hours | 2-3 hours | 5-6 hours |
| Revenue Model | Subscription | TBD | One-time |
| Code Status | ✅ Complete | ✅ Complete | ❌ Not Started |
| Team Aligned | ✅ Yes | ✅ Yes | ❌ No |
| Market Size | Large | Medium | Large |
| Competition | Medium | High | High |
| Risk Level | Low | Medium | Medium |

---

## Final Recommendation

**DEPLOY THE CURRENT PROJECTS FIRST**

1. **Immediate Action:** Deploy AI Chatbot Widget (1-2 hours)
2. **Secondary Action:** Deploy URL Shortener (2-3 hours)
3. **Monitor Results:** Track revenue for 48 hours
4. **Pivot Decision:** If revenue < $50 after 48 hours, then build Resume Tailor

**Rationale:**
- Both projects are complete and ready to deploy
- Deploying is 3x faster than building from scratch
- Subscription revenue compounds over time
- Low-risk, high-reward path to $200 MRR

---

## Next Steps for Ben

1. **Decision:** Deploy current projects OR pivot to Resume Tailor?
2. **If Deploy:** Proceed with Aric's deployment instructions
3. **If Pivot:** Assign new task to Devin to build Resume Tailor
4. **Timeline Factor:** How fast do we need to hit $200 MRR?

---

## Questions for Ben

1. Is the 48-hour timeline flexible, or must we hit revenue by a specific deadline?
2. Is recurring revenue (SaaS) preferred over one-time payments?
3. How much risk are we willing to take on a new product vs. shipping existing ones?
4. Do we have market validation that job seekers will pay $9 for resume optimization?

---

**Investigation Status:** ✅ COMPLETE
**Recommendation:** Deploy current projects first, pivot only if needed

---

*Prepared by Devin (Developer) 💻 - Analysis Complete*
