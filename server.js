const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

// In-memory storage (in production, use a database)
const urlDatabase = {};
const counter = 0;

// Middleware
app.use(helmet());
app.use(cors());
app.use(express.json());

// Generate short ID
function generateShortId() {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
  let result = '';
  for (let i = 0; i < 6; i++) {
    result += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return result;
}

// Routes
// Home route
app.get('/', (req, res) => {
  res.json({
    message: 'URL Shortener API',
    endpoints: {
      'POST /shorten': 'Create short URL',
      'GET /:shortId': 'Redirect to original URL',
      'GET /stats/:shortId': 'Get URL statistics'
    }
  });
});

// Create short URL
app.post('/shorten', (req, res) => {
  const { url, customAlias } = req.body;
  
  if (!url) {
    return res.status(400).json({ error: 'URL is required' });
  }

  // Basic URL validation
  try {
    new URL(url);
  } catch {
    return res.status(400).json({ error: 'Invalid URL format' });
  }

  let shortId;
  
  if (customAlias) {
    // Check if custom alias is already taken
    if (urlDatabase[customAlias]) {
      return res.status(409).json({ error: 'Custom alias already exists' });
    }
    shortId = customAlias;
  } else {
    // Generate unique short ID
    do {
      shortId = generateShortId();
    } while (urlDatabase[shortId]);
  }

  // Store URL
  urlDatabase[shortId] = {
    originalUrl: url,
    createdAt: new Date().toISOString(),
    clicks: 0,
    lastAccessed: null
  };

  const shortUrl = `${req.protocol}://${req.get('host')}/${shortId}`;

  res.status(201).json({
    shortUrl,
    shortId,
    originalUrl: url,
    createdAt: urlDatabase[shortId].createdAt
  });
});

// Redirect to original URL
app.get('/:shortId', (req, res) => {
  const { shortId } = req.params;
  const urlData = urlDatabase[shortId];

  if (!urlData) {
    return res.status(404).json({ error: 'Short URL not found' });
  }

  // Update statistics
  urlData.clicks++;
  urlData.lastAccessed = new Date().toISOString();

  res.redirect(urlData.originalUrl);
});

// Get URL statistics
app.get('/stats/:shortId', (req, res) => {
  const { shortId } = req.params;
  const urlData = urlDatabase[shortId];

  if (!urlData) {
    return res.status(404).json({ error: 'Short URL not found' });
  }

  res.json({
    shortId,
    originalUrl: urlData.originalUrl,
    createdAt: urlData.createdAt,
    clicks: urlData.clicks,
    lastAccessed: urlData.lastAccessed
  });
});

// Get all URLs (for admin/debug purposes)
app.get('/api/urls', (req, res) => {
  const urls = Object.keys(urlDatabase).map(shortId => ({
    shortId,
    ...urlDatabase[shortId]
  }));
  
  res.json({
    totalUrls: urls.length,
    urls
  });
});

// Error handling middleware
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ error: 'Something went wrong!' });
});

// 404 handler
app.use('*', (req, res) => {
  res.status(404).json({ error: 'Route not found' });
});

app.listen(PORT, () => {
  console.log(`URL Shortener API running on port ${PORT}`);
});

module.exports = app;