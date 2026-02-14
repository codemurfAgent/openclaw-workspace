// Simple API test script
const http = require('http');

const makeRequest = (options, data = null) => {
  return new Promise((resolve, reject) => {
    const req = http.request(options, (res) => {
      let body = '';
      res.on('data', (chunk) => {
        body += chunk;
      });
      res.on('end', () => {
        try {
          const response = JSON.parse(body);
          resolve({ status: res.statusCode, data: response });
        } catch (e) {
          resolve({ status: res.statusCode, data: body });
        }
      });
    });

    req.on('error', (err) => {
      reject(err);
    });

    if (data) {
      req.write(JSON.stringify(data));
    }
    req.end();
  });
};

const testAPI = async () => {
  const BASE_URL = 'http://localhost:3000';
  
  console.log('🧪 Testing URL Shortener API...\n');

  try {
    // Test 1: Create short URL
    console.log('1. Creating short URL...');
    const createResponse = await makeRequest({
      hostname: 'localhost',
      port: 3000,
      path: '/api/shorten',
      method: 'POST',
      headers: {
        'Content-Type': 'application/json'
      }
    }, {
      url: 'https://www.example.com/very-long-url-for-testing'
    });

    if (createResponse.status === 201) {
      console.log('✅ Short URL created successfully');
      console.log('   Short URL:', createResponse.data.data.shortUrl);
      console.log('   Short Code:', createResponse.data.data.shortCode);
      
      const shortCode = createResponse.data.data.shortCode;

      // Test 2: Get statistics
      console.log('\n2. Getting URL statistics...');
      const statsResponse = await makeRequest({
        hostname: 'localhost',
        port: 3000,
        path: `/api/stats/${shortCode}`,
        method: 'GET'
      });

      if (statsResponse.status === 200) {
        console.log('✅ Statistics retrieved');
        console.log('   Original URL:', statsResponse.data.data.originalUrl);
        console.log('   Click Count:', statsResponse.data.data.clickCount);
      } else {
        console.log('❌ Failed to get stats');
      }

      // Test 3: List all URLs
      console.log('\n3. Listing all URLs...');
      const listResponse = await makeRequest({
        hostname: 'localhost',
        port: 3000,
        path: '/api/list',
        method: 'GET'
      });

      if (listResponse.status === 200) {
        console.log('✅ URLs listed successfully');
        console.log('   Total URLs:', listResponse.data.data.totalUrls);
      } else {
        console.log('❌ Failed to list URLs');
      }

      // Test 4: Custom short code
      console.log('\n4. Creating short URL with custom code...');
      const customResponse = await makeRequest({
        hostname: 'localhost',
        port: 3000,
        path: '/api/shorten',
        method: 'POST',
        headers: {
          'Content-Type': 'application/json'
        }
      }, {
        url: 'https://www.google.com',
        customCode: 'test123'
      });

      if (customResponse.status === 201) {
        console.log('✅ Custom short URL created');
        console.log('   Short URL:', customResponse.data.data.shortUrl);
      } else {
        console.log('❌ Failed to create custom URL');
        console.log('   Error:', customResponse.data.error);
      }

    } else {
      console.log('❌ Failed to create short URL');
      console.log('   Response:', createResponse.data);
    }

    console.log('\n🎉 API testing completed!');

  } catch (error) {
    console.log('❌ Error during testing:', error.message);
    console.log('\n💡 Make sure the server is running on http://localhost:3000');
    console.log('   Run: npm start');
  }
};

// Run tests if this script is executed directly
if (require.main === module) {
  testAPI();
}

module.exports = { testAPI };