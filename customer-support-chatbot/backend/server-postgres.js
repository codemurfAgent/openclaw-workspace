const express = require('express');
const { Pool } = require('pg');
const http = require('http');
const socketIo = require('socket.io');
const jwt = require('jsonwebtoken');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const { OpenAI } = require('openai');
require('dotenv').config();

const app = express();
const server = http.createServer(app);
const io = socketIo(server, {
    cors: {
        origin: process.env.FRONTEND_URL || "http://localhost:3000",
        methods: ["GET", "POST"]
    }
});

// Middleware
app.use(helmet());
app.use(cors({
    origin: process.env.FRONTEND_URL || "http://localhost:3000",
    credentials: true
}));
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));

// Rate limiting
const limiter = rateLimit({
    windowMs: 15 * 60 * 1000, // 15 minutes
    max: 100, // limit each IP to 100 requests per windowMs
    message: 'Too many requests from this IP, please try again later.'
});
app.use('/api/', limiter);

// PostgreSQL connection
const pool = new Pool({
    connectionString: process.env.DATABASE_URL,
    ssl: process.env.NODE_ENV === 'production' ? { rejectUnauthorized: false } : false
});

// OpenAI configuration
const openai = new OpenAI({
    apiKey: process.env.OPENAI_API_KEY
});

// JWT Secret
const JWT_SECRET = process.env.JWT_SECRET || 'your-secret-key';

// Database initialization
async function initializeDatabase() {
    try {
        // Create tables if they don't exist
        await pool.query(`
            CREATE TABLE IF NOT EXISTS users (
                id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
                user_id VARCHAR(255) UNIQUE NOT NULL,
                email VARCHAR(255),
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                last_active TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            );
        `);

        await pool.query(`
            CREATE TABLE IF NOT EXISTS conversations (
                id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
                conversation_id VARCHAR(255) UNIQUE NOT NULL,
                user_id VARCHAR(255) REFERENCES users(user_id),
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            );
        `);

        await pool.query(`
            CREATE TABLE IF NOT EXISTS messages (
                id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
                conversation_id VARCHAR(255) REFERENCES conversations(conversation_id),
                sender VARCHAR(50) NOT NULL,
                message TEXT NOT NULL,
                response JSONB,
                timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            );
        `);

        await pool.query(`
            CREATE TABLE IF NOT EXISTS analytics (
                id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
                user_id VARCHAR(255),
                event_type VARCHAR(100) NOT NULL,
                event_data JSONB,
                ip_address INET,
                user_agent TEXT,
                timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            );
        `);

        // Create indexes for better performance
        await pool.query('CREATE INDEX IF NOT EXISTS idx_conversations_user_id ON conversations(user_id);');
        await pool.query('CREATE INDEX IF NOT EXISTS idx_messages_conversation_id ON messages(conversation_id);');
        await pool.query('CREATE INDEX IF NOT EXISTS idx_analytics_user_id ON analytics(user_id);');
        await pool.query('CREATE INDEX IF NOT EXISTS idx_analytics_timestamp ON analytics(timestamp);');

        console.log('Database initialized successfully');
    } catch (error) {
        console.error('Database initialization error:', error);
        throw error;
    }
}

// Middleware for authentication
function authenticateToken(req, res, next) {
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1];

    if (!token) {
        return res.status(401).json({ error: 'Access token required' });
    }

    jwt.verify(token, JWT_SECRET, (err, user) => {
        if (err) {
            return res.status(403).json({ error: 'Invalid token' });
        }
        req.user = user;
        next();
    });
}

// Analytics tracking middleware
async function trackAnalytics(req, eventType, data = {}) {
    try {
        await pool.query(
            'INSERT INTO analytics (user_id, event_type, event_data, ip_address, user_agent) VALUES ($1, $2, $3, $4, $5)',
            [
                req.user?.userId || 'anonymous',
                eventType,
                data,
                req.ip,
                req.get('User-Agent')
            ]
        );
    } catch (error) {
        console.error('Analytics tracking error:', error);
    }
}

// Routes
app.get('/health', async (req, res) => {
    try {
        // Test database connection
        const dbTest = await pool.query('SELECT NOW()');
        
        res.json({
            status: 'ok',
            timestamp: new Date().toISOString(),
            service: 'Chatbot API',
            database: 'connected',
            databaseTime: dbTest.rows[0].now,
            uptime: process.uptime(),
            memory: process.memoryUsage(),
            version: '2.0.0'
        });
    } catch (error) {
        res.status(500).json({
            status: 'error',
            timestamp: new Date().toISOString(),
            service: 'Chatbot API',
            database: 'disconnected',
            error: error.message
        });
    }
});

app.post('/api/chat', async (req, res) => {
    try {
        const { message, userId, conversationId } = req.body;

        if (!message || !userId) {
            return res.status(400).json({ error: 'Message and userId are required' });
        }

        // Track chat event
        await trackAnalytics(req, 'chat_message', { messageLength: message.length });

        // Create or get user
        await pool.query(
            'INSERT INTO users (user_id) VALUES ($1) ON CONFLICT (user_id) DO UPDATE SET last_active = CURRENT_TIMESTAMP',
            [userId]
        );

        // Create conversation if not exists
        let convId = conversationId;
        if (!convId) {
            const convResult = await pool.query(
                'INSERT INTO conversations (user_id) VALUES ($1) RETURNING conversation_id',
                [userId]
            );
            convId = convResult.rows[0].conversation_id;
        }

        // Store user message
        await pool.query(
            'INSERT INTO messages (conversation_id, sender, message) VALUES ($1, $2, $3)',
            [convId, 'user', message]
        );

        // Get chat history for context
        const historyResult = await pool.query(
            'SELECT sender, message FROM messages WHERE conversation_id = $1 ORDER BY timestamp DESC LIMIT 10',
            [convId]
        );

        // Build chat history for OpenAI
        const messages = [
            { role: 'system', content: 'You are a helpful customer support assistant. Be professional, concise, and helpful.' }
        ];

        // Add history (reverse to get correct order)
        historyResult.rows.reverse().forEach(msg => {
            if (msg.sender === 'user') {
                messages.push({ role: 'user', content: msg.message });
            } else {
                messages.push({ role: 'assistant', content: msg.message });
            }
        });

        // Get AI response
        const completion = await openai.chat.completions.create({
            model: 'gpt-3.5-turbo',
            messages: messages,
            max_tokens: 150,
            temperature: 0.7
        });

        const aiResponse = completion.choices[0].message.content;

        // Store AI response
        await pool.query(
            'INSERT INTO messages (conversation_id, sender, message, response) VALUES ($1, $2, $3, $4)',
            [convId, 'assistant', aiResponse, { model: 'gpt-3.5-turbo', tokens: completion.usage.total_tokens }]
        );

        // Update conversation timestamp
        await pool.query(
            'UPDATE conversations SET updated_at = CURRENT_TIMESTAMP WHERE conversation_id = $1',
            [convId]
        );

        // Track response event
        await trackAnalytics(req, 'chat_response', { 
            responseLength: aiResponse.length,
            conversationId: convId
        });

        res.json({
            response: aiResponse,
            conversationId: convId,
            timestamp: new Date().toISOString()
        });

    } catch (error) {
        console.error('Chat API error:', error);
        res.status(500).json({ error: 'Internal server error' });
    }
});

app.get('/api/conversations/:userId', async (req, res) => {
    try {
        const { userId } = req.params;

        const conversationsResult = await pool.query(
            'SELECT conversation_id, created_at, updated_at FROM conversations WHERE user_id = $1 ORDER BY updated_at DESC',
            [userId]
        );

        res.json({
            conversations: conversationsResult.rows
        });

    } catch (error) {
        console.error('Get conversations error:', error);
        res.status(500).json({ error: 'Internal server error' });
    }
});

app.get('/api/messages/:conversationId', async (req, res) => {
    try {
        const { conversationId } = req.params;

        const messagesResult = await pool.query(
            'SELECT sender, message, response, timestamp FROM messages WHERE conversation_id = $1 ORDER BY timestamp ASC',
            [conversationId]
        );

        res.json({
            messages: messagesResult.rows
        });

    } catch (error) {
        console.error('Get messages error:', error);
        res.status(500).json({ error: 'Internal server error' });
    }
});

app.get('/api/analytics/:userId', async (req, res) => {
    try {
        const { userId } = req.params;

        const analyticsResult = await pool.query(
            'SELECT event_type, event_data, timestamp FROM analytics WHERE user_id = $1 ORDER BY timestamp DESC LIMIT 100',
            [userId]
        );

        res.json({
            analytics: analyticsResult.rows
        });

    } catch (error) {
        console.error('Get analytics error:', error);
        res.status(500).json({ error: 'Internal server error' });
    }
});

// WebSocket connection handling
io.on('connection', (socket) => {
    console.log('Client connected:', socket.id);

    socket.on('join', async (userId) => {
        socket.join(userId);
        console.log(`User ${userId} joined room`);
        
        // Track socket connection
        await pool.query(
            'INSERT INTO analytics (user_id, event_type, event_data) VALUES ($1, $2, $3)',
            [userId, 'socket_connection', { socketId: socket.id }]
        );
    });

    socket.on('chat', async (data) => {
        const { message, userId, conversationId } = data;
        
        try {
            // Similar chat logic as REST API
            await pool.query(
                'INSERT INTO users (user_id) VALUES ($1) ON CONFLICT (user_id) DO UPDATE SET last_active = CURRENT_TIMESTAMP',
                [userId]
            );

            let convId = conversationId;
            if (!convId) {
                const convResult = await pool.query(
                    'INSERT INTO conversations (user_id) VALUES ($1) RETURNING conversation_id',
                    [userId]
                );
                convId = convResult.rows[0].conversation_id;
            }

            await pool.query(
                'INSERT INTO messages (conversation_id, sender, message) VALUES ($1, $2, $3)',
                [convId, 'user', message]
            );

            const historyResult = await pool.query(
                'SELECT sender, message FROM messages WHERE conversation_id = $1 ORDER BY timestamp DESC LIMIT 10',
                [convId]
            );

            const messages = [
                { role: 'system', content: 'You are a helpful customer support assistant. Be professional, concise, and helpful.' }
            ];

            historyResult.rows.reverse().forEach(msg => {
                if (msg.sender === 'user') {
                    messages.push({ role: 'user', content: msg.message });
                } else {
                    messages.push({ role: 'assistant', content: msg.message });
                }
            });

            const completion = await openai.chat.completions.create({
                model: 'gpt-3.5-turbo',
                messages: messages,
                max_tokens: 150,
                temperature: 0.7
            });

            const aiResponse = completion.choices[0].message.content;

            await pool.query(
                'INSERT INTO messages (conversation_id, sender, message, response) VALUES ($1, $2, $3, $4)',
                [convId, 'assistant', aiResponse, { model: 'gpt-3.5-turbo', tokens: completion.usage.total_tokens }]
            );

            await pool.query(
                'UPDATE conversations SET updated_at = CURRENT_TIMESTAMP WHERE conversation_id = $1',
                [convId]
            );

            // Send response back to client
            socket.emit('chat-response', {
                response: aiResponse,
                conversationId: convId,
                timestamp: new Date().toISOString()
            });

        } catch (error) {
            console.error('WebSocket chat error:', error);
            socket.emit('error', { message: 'Failed to process message' });
        }
    });

    socket.on('disconnect', () => {
        console.log('Client disconnected:', socket.id);
    });
});

// Error handling middleware
app.use((err, req, res, next) => {
    console.error(err.stack);
    res.status(500).json({ error: 'Something went wrong!' });
});

// 404 handler
app.use((req, res) => {
    res.status(404).json({ error: 'Route not found' });
});

// Start server
const PORT = process.env.PORT || 3000;

async function startServer() {
    try {
        await initializeDatabase();
        server.listen(PORT, () => {
            console.log(`Chatbot server running on port ${PORT}`);
            console.log(`Environment: ${process.env.NODE_ENV || 'development'}`);
            console.log(`Frontend URL: ${process.env.FRONTEND_URL || 'http://localhost:3000'}`);
            console.log('WebSocket enabled');
        });
    } catch (error) {
        console.error('Failed to start server:', error);
        process.exit(1);
    }
}

// Graceful shutdown
process.on('SIGTERM', async () => {
    console.log('SIGTERM received, shutting down gracefully');
    server.close(async () => {
        await pool.end();
        console.log('Server closed');
        process.exit(0);
    });
});

process.on('SIGINT', async () => {
    console.log('SIGINT received, shutting down gracefully');
    server.close(async () => {
        await pool.end();
        console.log('Server closed');
        process.exit(0);
    });
});

startServer();

module.exports = app;