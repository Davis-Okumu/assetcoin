// src/models/user.model.js
import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";

const User = sequelize.define("User", {
  id: {
    type: DataTypes.INTEGER.UNSIGNED,
    autoIncrement: true,
    primaryKey: true,
  },
  firstName: {
    type: DataTypes.STRING(100),
    allowNull: false,
  },
  lastName: {
    type: DataTypes.STRING(100),
    allowNull: false,
  },
  phone: {
    type: DataTypes.STRING(20),
    allowNull: false,
    unique: true,
  },
  email: {
    type: DataTypes.STRING(150),
    allowNull: true,
    unique: true,
  },
  nationalId: {
    type: DataTypes.STRING(50),
    allowNull: false,
  },
  idDocumentUrl: {
    type: DataTypes.STRING(255),
    allowNull: true,
  },

  // ✅ Use passwordHash consistently with bcrypt
  passwordHash: {
    type: DataTypes.STRING(255),
    allowNull: false,
  },

  // ✅ OTP Fields Added
  otp: {
    type: DataTypes.STRING(10),
    allowNull: true,
  },
  otpExpiresAt: {
    type: DataTypes.DATE,
    allowNull: true,
  },

  kycStatus: {
    type: DataTypes.ENUM("pending", "verified", "rejected"),
    defaultValue: "pending",
  },
  role: {
    type: DataTypes.ENUM("user", "admin"),
    defaultValue: "user",
  },
}, {
  tableName: "users",
  timestamps: true,
});

export default User;
