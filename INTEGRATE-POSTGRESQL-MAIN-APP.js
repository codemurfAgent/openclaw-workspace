// INTEGRATE POSTGRESQL INTO MAIN URL SHORTENER API
// Update main API endpoints to use PostgreSQL backend

const URLServicePostgres = require('../src/utils/URLServicePostgres.js');

// CREATE URL API with PostgreSQL
async function createShortUrl(req, res) {
  try {
    const { url, customCode } = req.body;
    
    if (!url) {
      return res.status(400).json({ 
        error: 'URL is required',
        postgresql: 'enabled'
      });
    }

    // Use PostgreSQL service
    const result = await URLServicePostgres.createShortUrl(url, customCode);
    
    res.status(201).json({
      ...result,
      shortUrl: `${process.env.NEXT_PUBLIC_APP_URL}/${result.shortCode}`,
      postgresql: true,
      analytics: `/api/analytics/${result.shortCode}`
    });
  } catch (error) {
    console.error('PostgreSQL create URL error:', error);
    res.status(500).json({ 
      error: 'Failed to create short URL',
      postgresql: 'enabled',
      details: error.message
    });
  }
}

// REDIRECT API with PostgreSQL analytics
async function redirectUrl(req, res) {
  try {
    const { code } = req.params;
    
    if (!code) {
      return res.status(400).json({ 
        error: 'Short code is required',
        postgresql: 'enabled'
      });
    }

    // Get URL from PostgreSQL
    const urlData = await URLServicePostgres.getUrlByCode(code);
    
    if (!urlData) {
      return res.status(404).json({ 
        error: 'Short URL not found',
        postgresql: 'enabled'
      });
    }

    // Record click analytics
    const metadata = {
      ip: req.ip || req.headers['x-forwarded-for'] || 'unknown',
      userAgent: req.headers['user-agent'] || 'unknown',
      referer: req.headers.referer || 'direct',
      country: req.headers['x-vercel-ip-country'] || 'unknown'
    };

    await URLServicePostgres.recordClick(code, metadata);

    // Redirect to original URL
    res.redirect(301, urlData.originalUrl);
  } catch (error) {
    console.error('PostgreSQL redirect error:', error);
    res.status(500).json({ 
      error: 'Failed to redirect',
      postgresql: 'enabled',
      details: error.message
    });
  }
}

// ANALYTICS API with PostgreSQL
async function getAnalytics(req, res) {
  try {
    const { code } = req.params;
    
    if (!code) {
      return res.status(400).json({ 
        error: 'Short code is required',
        postgresql: 'enabled'
      });
    }

    // Get analytics from PostgreSQL
    const analytics = await URLServicePostgres.getAnalytics(code);
    
    if (!analytics) {
      return res.status(404).json({ 
        error: 'Analytics not found',
        postgresql: 'enabled'
      });
    }

    res.json({
      ...analytics,
      postgresql: true,
      analyticsUrl: `/api/analytics/${code}`,
      shortUrl: `${process.env.NEXT_PUBLIC_APP_URL}/${code}`
    });
  } catch (error) {
    console.error('PostgreSQL analytics error:', error);
    res.status(500).json({ 
      error: 'Failed to get analytics',
      postgresql: 'enabled',
      details: error.message
    });
  }
}

// OVERVIEW ANALYTICS API with PostgreSQL
async function getOverviewAnalytics(req, res) {
  try {
    // Get overview analytics from PostgreSQL
    const analytics = await URLServicePostgres.getOverviewAnalytics();
    
    res.json({
      ...analytics,
      postgresql: true,
      timestamp: new Date().toISOString()
    });
  } catch (error) {
    console.error('PostgreSQL overview analytics error:', error);
    res.status(500).json({ 
      error: 'Failed to get overview analytics',
      postgresql: 'enabled',
      details: error.message
    });
  }
}

// HEALTH CHECK API with PostgreSQL
async function healthCheck(req, res) {
  try {
    // Check PostgreSQL health
    const dbHealth = await URLServicePostgres.healthCheck();
    
    res.json({
      status: 'healthy',
      postgresql: true,
      database: dbHealth,
      timestamp: new Date().toISOString(),
      uptime: process.uptime(),
      memory: process.memoryUsage(),
      version: '2.0.0-postgresql'
    });
  } catch (error) {
    console.error('PostgreSQL health check error:', error);
    res.status(500).json({ 
      status: 'unhealthy',
      postgresql: 'enabled',
      error: error.message,
      timestamp: new Date().toISOString()
    });
  }
}

// DELETE URL API with PostgreSQL
async function deleteUrl(req, res) {
  try {
    const { code } = req.params;
    
    if (!code) {
      return res.status(400).json({ 
        error: 'Short code is required',
        postgresql: 'enabled'
      });
    }

    // Delete URL from PostgreSQL
    const deleted = await URLServicePostgres.deleteUrl(code);
    
    if (!deleted) {
      return res.status(404).json({ 
        error: 'Short URL not found',
        postgresql: 'enabled'
      });
    }

    res.json({
      success: true,
      postgresql: true,
      message: 'Short URL deleted successfully'
    });
  } catch (error) {
    console.error('PostgreSQL delete URL error:', error);
    res.status(500).json({ 
      error: 'Failed to delete URL',
      postgresql: 'enabled',
      details: error.message
    });
  }
}

// EXPORT ALL FUNCTIONS FOR USE IN API ENDPOINTS
module.exports = {
  createShortUrl,
  redirectUrl,
  getAnalytics,
  getOverviewAnalytics,
  healthCheck,
  deleteUrl
};