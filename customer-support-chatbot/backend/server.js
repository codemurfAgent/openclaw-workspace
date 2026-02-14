const express = require('express');
const http = require('http');
const socketIo = require('socket.io');
const { Pool } = require('pg');
const cors = require('cors');
const helmet = require('helmet');
require('dotenv').config();

const app = express();
const server = http.createServer(app);
const io = socketIo(server, {
  cors: {
    origin: "*",
    methods: ["GET", "POST"]
  }
});

// PostgreSQL connection
const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  ssl: process.env.NODE_ENV === 'production' ? { rejectUnauthorized: false } : false
});

// Middleware
app.use(helmet());
app.use(cors());
app.use(express.json());

// Database initialization
async function initializeDatabase() {
  try {
    await pool.query(`
      CREATE TABLE IF NOT EXISTS users (
        id SERIAL PRIMARY KEY,
        user_id VARCHAR(255) UNIQUE,
        email VARCHAR(255),
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        last_active TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);
    
    await pool.query(`
      CREATE TABLE IF NOT EXISTS conversations (
        id SERIAL PRIMARY KEY,
        conversation_id VARCHAR(255) UNIQUE,
        user_id VARCHAR(255),
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);
    
    await pool.query(`
      CREATE TABLE IF NOT EXISTS messages (
        id SERIAL PRIMARY KEY,
        conversation_id VARCHAR(255),
        sender VARCHAR(50),
        message TEXT,
        response JSONB,
        timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);
    
    console.log('✅ Database tables initialized successfully');
  } catch (error) {
    console.error('❌ Database initialization error:', error);
  }
}

// Routes
app.get('/health', async (req, res) => {
  try {
    // Test database connection
    await pool.query('SELECT NOW()');
    
    res.json({ 
      status: 'healthy', 
      timestamp: new Date().toISOString(),
      database: 'connected',
      websocket: 'active',
      postgresql: 'operational'
    });
  } catch (error) {
    console.error('❌ Health check error:', error);
    res.status(500).json({ 
      status: 'error', 
      timestamp: new Date().toISOString(),
      error: 'Database connection failed',
      postgresql: 'connection_issue'
    });
  }
});

app.get('/api/analytics', async (req, res) => {
  try {
    const [usersResult, conversationsResult, messagesResult] = await Promise.all([
      pool.query('SELECT COUNT(*) as total_users FROM users'),
      pool.query('SELECT COUNT(*) as total_conversations FROM conversations'),
      pool.query('SELECT COUNT(*) as total_messages FROM messages')
    ]);

    res.json({
      users: parseInt(usersResult.rows[0].total_users),
      conversations: parseInt(conversationsResult.rows[0].total_conversations),
      messages: parseInt(messagesResult.rows[0].total_messages),
      timestamp: new Date().toISOString()
    });
  } catch (error) {
    console.error('❌ Analytics error:', error);
    res.status(500).json({ error: 'Failed to fetch analytics' });
  }
});

// Socket.io connection handling
io.on('connection', (socket) => {
  console.log('🔌 Client connected:', socket.id);
  
  socket.on('join_room', (data) => {
    socket.join(data.conversationId);
    console.log('👥 Client joined room:', data.conversationId);
  });
  
  socket.on('send_message', async (data) => {
    try {
      // Save message to database
      await pool.query(
        'INSERT INTO messages (conversation_id, sender, message) VALUES ($1, $2, $3)',
        [data.conversationId, data.sender, data.message]
      );
      
      // Broadcast to room
      io.to(data.conversationId).emit('receive_message', {
        ...data,
        timestamp: new Date().toISOString()
      });
    } catch (error) {
      console.error('❌ Message save error:', error);
      socket.emit('error', { message: 'Failed to save message' });
    }
  });
  
  socket.on('disconnect', () => {
    console.log('🔌 Client disconnected:', socket.id);
  });
});

// Initialize database and start server
const PORT = process.env.PORT || 3001;

initializeDatabase().then(() => {
  server.listen(PORT, () => {
    console.log(`🚀 Customer Support Chatbot running on port ${PORT}`);
    console.log(`📊 Health check: http://localhost:${PORT}/health`);
    console.log(`📈 Analytics: http://localhost:${PORT}/api/analytics`);
    console.log(`🔌 WebSocket: Ready for real-time connections`);
  });
}).catch(error => {
  console.error('❌ Server startup failed:', error);
  process.exit(1);
});

// Graceful shutdown
process.on('SIGTERM', async () => {
  console.log('🛑 SIGTERM received, shutting down gracefully');
  server.close(async () => {
    await pool.end();
    console.log('🔌 Database connections closed');
    process.exit(0);
  });
});