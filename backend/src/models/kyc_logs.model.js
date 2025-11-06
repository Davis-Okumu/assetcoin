// src/models/kyc_logs.model.js
import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import User from "./user.model.js";

const KycLog = sequelize.define("KycLog", {
  id: { type: DataTypes.INTEGER.UNSIGNED, autoIncrement: true, primaryKey: true },
  userId: {
    type: DataTypes.INTEGER.UNSIGNED,
    allowNull: false,
    references: { model: User, key: "id" },
    onDelete: "CASCADE",
  },
  submittedAt: { type: DataTypes.DATE, allowNull: false, defaultValue: DataTypes.NOW },
  verifiedAt: { type: DataTypes.DATE, allowNull: true },
  status: { type: DataTypes.ENUM("pending","approved","rejected"), defaultValue: "pending" },
  remarks: { type: DataTypes.TEXT, allowNull: true },
  idDocumentUrl: { type: DataTypes.STRING(255), allowNull: true },
}, {
  tableName: "kyc_logs",
  timestamps: false,
});

KycLog.belongsTo(User, { foreignKey: "userId" });

export default KycLog;
