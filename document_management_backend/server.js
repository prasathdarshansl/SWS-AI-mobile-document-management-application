const express = require('express');
const http = require('http');
const socketIo = require('socket.io');
const multer = require('multer');
const cors = require('cors');
const { v4: uuidv4 } = require('uuid');
const path = require('path');
const fs = require('fs');

const app = express();
const server = http.createServer(app);
const io = socketIo(server, {
    cors: { origin: "*" }
});

app.use(cors());
app.use(express.json());
app.use('/uploads', express.static('uploads'));

const uploadsDir = path.join(__dirname, 'uploads');
if (!fs.existsSync(uploadsDir)) {
    fs.mkdirSync(uploadsDir);
}

const storage = multer.diskStorage({
    destination: (req, file, cb) => {
        cb(null, 'uploads/');
    },
    filename: (req, file, cb) => {
        const uniqueName = `${Date.now()}-${file.originalname}`;
        cb(null, uniqueName);
    }
});

const upload = multer({ storage });

// In-memory "database"
let documents = [];
let notifications = [];
let uploadStatuses = {}; // id -> status

// Helper to add notification
const addNotification = (message, type = 'info') => {
    const notification = {
        id: uuidv4(),
        message,
        type,
        timestamp: new Date().toISOString(),
        read: false
    };
    notifications.unshift(notification);
    io.emit('notification', notification);
    return notification;
};

// Endpoints

// POST /api/upload
app.post('/api/upload', upload.array('files'), (req, res) => {
    const files = req.files;
    const uploadBatchId = uuidv4();
    const results = files.map(file => {
        const id = uuidv4();
        uploadStatuses[id] = 'processing';

        // Simulate processing delay
        setTimeout(() => {
            const doc = {
                id,
                name: file.originalname,
                size: file.size,
                date: new Date().toISOString(),
                url: `http://10.39.14.177:3000/uploads/${file.filename}`
            };
            documents.push(doc);
            uploadStatuses[id] = 'complete';

            // If it's a batch, we'll check later if all are done
        }, 2000 + Math.random() * 3000);

        return { id, filename: file.originalname, status: 'queued' };
    });

    if (files.length > 3) {
        // Bulk upload logic
        setTimeout(() => {
            addNotification(`${files.length} files uploaded successfully`, 'success');
        }, 6000);
    }

    res.json(results);
});

// GET /api/upload/:id/status
app.get('/api/upload/:id/status', (req, res) => {
    const status = uploadStatuses[req.params.id] || 'not_found';
    res.json({ id: req.params.id, status });
});

// GET /api/documents
app.get('/api/documents', (req, res) => {
    res.json(documents);
});

// DELETE /api/documents/:id
app.delete('/api/documents/:id', (req, res) => {
    const index = documents.findIndex(d => d.id === req.params.id);
    if (index !== -1) {
        const doc = documents.splice(index, 1)[0];
        // Optional: delete actual file
        res.json({ success: true });
    } else {
        res.status(404).json({ error: 'Document not found' });
    }
});

// GET /api/notifications
app.get('/api/notifications', (req, res) => {
    res.json(notifications);
});

// PATCH /api/notifications/:id/read
app.patch('/api/notifications/:id/read', (req, res) => {
    const notification = notifications.find(n => n.id === req.params.id);
    if (notification) {
        notification.read = true;
        res.json(notification);
    } else {
        res.status(404).json({ error: 'Notification not found' });
    }
});

// PATCH /api/notifications/read-all
app.patch('/api/notifications/read-all', (req, res) => {
    notifications.forEach(n => n.read = true);
    res.json({ success: true });
});

// GET /api/notifications/unread-count
app.get('/api/notifications/unread-count', (req, res) => {
    const count = notifications.filter(n => !n.read).length;
    res.json({ count });
});

const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
});
