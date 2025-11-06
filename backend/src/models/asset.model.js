// src/models/asset.model.js
import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import User from "./user.model.js";

const Asset = sequelize.define("Asset", {
  id: {
    type: DataTypes.INTEGER.UNSIGNED,
    autoIncrement: true,
    primaryKey: true,
  },
  ownerId: {
    type: DataTypes.INTEGER.UNSIGNED,
    allowNull: false,
    references: { model: User, key: "id" },
    onDelete: "CASCADE",
  },
  title: { type: DataTypes.STRING(255), allowNull: false },
  description: { type: DataTypes.TEXT, allowNull: true },
  type: {
    type: DataTypes.ENUM("land", "livestock", "produce", "vehicle", "other"),
    allowNull: false,
  },
  valuation: { type: DataTypes.DECIMAL(20, 2), allowNull: true },
  status: {
    type: DataTypes.ENUM("pending", "approved", "tokenized", "rejected"),
    defaultValue: "pending",
  },
}, {
  tableName: "assets",
  timestamps: true,
});

Asset.belongsTo(User, { foreignKey: "ownerId" });

export default Asset;
