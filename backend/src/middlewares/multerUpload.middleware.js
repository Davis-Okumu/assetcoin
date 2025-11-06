// src/middlewares/multerUpload.middleware.js

import multer from "multer";
import path from "path";
import { v4 as uuidv4 } from "uuid";

// Allowed file extensions
const allowedImageTypes = [".jpg", ".jpeg", ".png", ".webp"];
const allowedDocTypes = [".pdf", ".doc", ".docx", ".xls", ".xlsx"];

// Storage configuration
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    // Store uploaded files under /uploads/
    // Make sure folder exists in project root
    cb(null, "uploads/");
  },

  filename: function (req, file, cb) {
    const ext = path.extname(file.originalname).toLowerCase();
    const uniqueName = uuidv4() + ext;
    cb(null, uniqueName);
  },
});

// File type validation filter
function fileFilter(req, file, cb) {
  const ext = path.extname(file.originalname).toLowerCase();

  const isImage = allowedImageTypes.includes(ext);
  const isDoc = allowedDocTypes.includes(ext);

  if (!isImage && !isDoc) {
    return cb(
      new Error(
        "Invalid file type. Allowed: jpg, jpeg, png, webp, pdf, doc, docx, xls, xlsx"
      ),
      false
    );
  }

  cb(null, true);
}

// Limit file size to 10MB
const limits = {
  fileSize: 10 * 1024 * 1024,
};

// Base multer instance
const upload = multer({ storage, fileFilter, limits });

const MulterUploadMiddleware = {
  // Upload *one* profile picture
  uploadProfileImage: upload.single("profileImage"),

  // Upload *multiple* asset pictures (max 5)
  uploadAssetImages: upload.array("assetImages", 5),

  // Upload *one* valuation or asset document
  uploadAssetDocument: upload.single("assetDocument"),

  // Upload multiple fields (for asset upload with photos + documents)
  fields: (fieldsArray) => upload.fields(fieldsArray),
};

export default MulterUploadMiddleware;