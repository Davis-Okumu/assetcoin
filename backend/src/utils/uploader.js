// src/utils/uploader.js
import fs from 'fs';
import path from 'path';
import multer from 'multer';
import { v4 as uuidv4 } from 'uuid';

// Base directories
const ASSET_UPLOAD_DIR = path.join(process.cwd(), 'uploads/assets');
const PROFILE_UPLOAD_DIR = path.join(process.cwd(), 'uploads/profiles');
const DOC_UPLOAD_DIR = path.join(process.cwd(), 'uploads/docs');

// Ensure directories exist
[ASSET_UPLOAD_DIR, PROFILE_UPLOAD_DIR, DOC_UPLOAD_DIR].forEach(dir => {
  if (!fs.existsSync(dir)) fs.mkdirSync(dir, { recursive: true });
});

/**
 * Generate unique filename with original extension
 * @param {string} originalName
 * @returns {string}
 */
const generateFileName = (originalName) => {
  const ext = path.extname(originalName);
  return `${uuidv4()}${ext}`;
};

/**
 * Multer storage configuration factory
 * @param {string} folder
 */
const storage = (folder) => multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, folder);
  },
  filename: (req, file, cb) => {
    cb(null, generateFileName(file.originalname));
  }
});

/**
 * File filter to allow only images or PDFs
 * @param {boolean} allowDocs
 */
const fileFilter = (allowDocs = false) => (req, file, cb) => {
  const allowedMimeTypes = [
    'image/jpeg',
    'image/jpg',
    'image/png',
    'image/gif'
  ];

  if (allowDocs) allowedMimeTypes.push('application/pdf');

  if (allowedMimeTypes.includes(file.mimetype)) {
    cb(null, true);
  } else {
    cb(new Error('Invalid file type. Only images and PDFs are allowed.'));
  }
};

// Exported uploaders
export const uploadAsset = multer({
  storage: storage(ASSET_UPLOAD_DIR),
  fileFilter: fileFilter(true), // images + PDFs
  limits: { fileSize: 10 * 1024 * 1024 } // 10MB max
});

export const uploadProfilePicture = multer({
  storage: storage(PROFILE_UPLOAD_DIR),
  fileFilter: fileFilter(false), // images only
  limits: { fileSize: 5 * 1024 * 1024 } // 5MB max
});

export const uploadDocuments = multer({
  storage: storage(DOC_UPLOAD_DIR),
  fileFilter: fileFilter(true), // images + PDFs
  limits: { fileSize: 15 * 1024 * 1024 } // 15MB max
});

/**
 * Delete a file safely
 * @param {string} filePath
 */
export const deleteFile = (filePath) => {
  if (fs.existsSync(filePath)) {
    fs.unlinkSync(filePath);
  }
};

/**
 * Utility to get full file path for serving or processing
 * @param {string} folder
 * @param {string} filename
 */
export const getFilePath = (folder, filename) => path.join(folder, filename);
