# SWS-AI Mobile Document Management Application

A mobile-based document management system built using Flutter and Node.js that allows users to upload, organize, and manage PDF documents efficiently.

## Features

- User-friendly mobile interface
- Upload PDF documents
- Multiple file selection
- Document categorization
- View uploaded documents
- Download documents
- Delete documents
- Real-time upload progress
- Backend API integration

## Tech Stack

### Frontend
- Flutter
- Provider State Management
- File Picker
- HTTP Package

### Backend
- Node.js
- Express.js
- MongoDB
- Multer (File Upload)

## Project Structure

```
lib/
├── models/
├── providers/
├── screens/
├── theme/
└── main.dart

backend/
├── controllers/
├── routes/
├── models/
├── uploads/
└── server.js
```

## Installation

### Clone Repository

```bash
git clone https://github.com/your-username/SWS-AI-mobile-document-management-application.git
cd SWS-AI-mobile-document-management-application
```

### Flutter Setup

```bash
flutter pub get
flutter run
```

### Backend Setup

```bash
cd backend
npm install
npm start
```

## Environment Variables

Create a `.env` file in the backend directory:

```env
PORT=5000
MONGODB_URI=your_mongodb_connection_string
```

## API Endpoints

### Upload Document

```http
POST /api/upload
```

### Get Documents

```http
GET /api/documents
```

### Delete Document

```http
DELETE /api/documents/:id
```

## Dependencies

### Flutter

```yaml
provider:
file_picker:
http:
```

### Backend

```json
{
  "express": "^4.x",
  "mongoose": "^8.x",
  "multer": "^1.x",
  "cors": "^2.x"
}
```

## Future Enhancements

- User Authentication
- Cloud Storage Integration
- OCR Support
- AI-based Document Classification
- Search and Filter Documents
- Document Sharing

## Author

Darshan Prasath

## License

This project is developed for educational and academic purposes.
