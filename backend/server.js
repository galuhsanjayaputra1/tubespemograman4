const express = require('express');
const cors = require('cors');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors({
    origin: function (origin, callback) {
        // Allow requests with no origin (curl, mobile apps) or any origin during development
        callback(null, true);
    },
    methods: ['GET', 'HEAD', 'PUT', 'PATCH', 'POST', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization', 'X-Requested-With', 'Accept'],
    credentials: true,
}));
// Respond to preflight requests
app.options('*', cors());
// Ensure specific login preflight is handled
app.options('/api/auth/login', cors(), (req, res) => {
    console.log('Preflight for /api/auth/login', 'Origin:', req.headers.origin || 'no-origin');
    res.sendStatus(204);
});

// Lightweight request logger to help debug CORS/origin issues from browser
app.use((req, res, next) => {
    console.log('Incoming request:', req.method, req.path, 'Origin:', req.headers.origin || 'no-origin');
    next();
});
// Fallback: explicitly set CORS headers on all responses (helps when preflight fails)
app.use((req, res, next) => {
    const origin = req.headers.origin || '*';
    res.header('Access-Control-Allow-Origin', origin);
    res.header('Vary', 'Origin');
    res.header('Access-Control-Allow-Headers', 'Origin, X-Requested-With, Content-Type, Accept, Authorization');
    res.header('Access-Control-Allow-Methods', 'GET,HEAD,PUT,PATCH,POST,DELETE,OPTIONS');
    if (req.method === 'OPTIONS') {
        return res.sendStatus(204);
    }
    next();
});
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Static files for uploads
app.use('/uploads', express.static('uploads'));

// Routes
const authRoutes = require('./routes/auth.routes');
const votingRoutes = require('./routes/voting.routes');
const optionRoutes = require('./routes/option.routes');

app.use('/api/auth', authRoutes);
app.use('/api', votingRoutes);
app.use('/api', optionRoutes);

// Health endpoint for quick connectivity/CORS checks
app.get('/api/health', (req, res) => {
    res.json({ success: true, message: 'OK' });
});

// Root endpoint
app.get('/', (req, res) => {
    res.json({
        message: 'E-Voting API Server',
        version: '1.0.0',
        endpoints: {
            auth: '/api/auth',
            voting: '/api/voting',
            admin: '/api/admin'
        }
    });
});

// Error handling middleware
app.use((err, req, res, next) => {
    console.error('Error:', err);

    // Multer/file validation errors -> return 400 with clear message
    if (err && err.message && err.message.includes('Only image files')) {
        return res.status(400).json({ success: false, message: err.message });
    }

    if (err && err.code === 'LIMIT_FILE_SIZE') {
        return res.status(400).json({ success: false, message: 'File terlalu besar. Maksimum 5MB.' });
    }

    res.status(err.status || 500).json({
        success: false,
        message: err.message || 'Terjadi kesalahan pada server.'
    });
});

// 404 handler
app.use((req, res) => {
    res.status(404).json({
        success: false,
        message: 'Endpoint tidak ditemukan.'
    });
});

// Start server
app.listen(PORT, '0.0.0.0', () => {
    console.log(`
╔═══════════════════════════════════════╗
║   E-Voting Server Running             ║
║   Port: ${PORT}                        ║
║   Environment: ${process.env.NODE_ENV || 'development'}            ║
╚═══════════════════════════════════════╝
  `);
});

module.exports = app;
