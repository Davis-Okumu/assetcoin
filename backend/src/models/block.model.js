// src/models/block.model.js
import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import Transaction from "./transaction.model.js";

const Block = sequelize.define("Block", {
  id: { type: DataTypes.INTEGER.UNSIGNED, autoIncrement: true, primaryKey: true },
  transactionId: {
    type: DataTypes.INTEGER.UNSIGNED,
    allowNull: false,
    references: { model: Transaction, key: "id" },
    onDelete: "CASCADE",
    onUpdate: "CASCADE",
    field: "transaction_id",
  },
  previousHash: { type: DataTypes.CHAR(64), allowNull: false, field: "previous_hash" },
  currentHash: { type: DataTypes.CHAR(64), allowNull: false, field: "current_hash" },
}, {
  tableName: "blocks",
  timestamps: true,
});

Block.belongsTo(Transaction, { foreignKey: "transactionId" });

export default Block;
