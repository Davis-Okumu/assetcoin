// src/models/notification.model.js
import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import User from "./user.model.js";

const Notification = sequelize.define("Notification", {
  id: { type: DataTypes.INTEGER.UNSIGNED, autoIncrement: true, primaryKey: true },
  userId: {
    type: DataTypes.INTEGER.UNSIGNED,
    allowNull: false,
    references: { model: User, key: "id" },
    onDelete: "CASCADE",
  },
  type: { type: DataTypes.ENUM("system","trading","wallet"), allowNull: false },
  message: { type: DataTypes.TEXT, allowNull: false },
  status: { type: DataTypes.ENUM("new","viewed"), defaultValue: "new" },
}, {
  tableName: "notifications",
  timestamps: true,
});

Notification.belongsTo(User, { foreignKey: "userId" });

export default Notification;
