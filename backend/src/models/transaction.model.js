// src/models/transaction.model.js
import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import Token from "./token.model.js";
import User from "./user.model.js";

const Transaction = sequelize.define("Transaction", {
  id: { type: DataTypes.INTEGER.UNSIGNED, autoIncrement: true, primaryKey: true },
  tokenId: {
    type: DataTypes.INTEGER.UNSIGNED,
    allowNull: false,
    references: { model: Token, key: "id" },
    onDelete: "CASCADE",
  },
  fromUserId: {
    type: DataTypes.INTEGER.UNSIGNED,
    allowNull: true,
    references: { model: User, key: "id" },
    onDelete: "SET NULL",
  },
  toUserId: {
    type: DataTypes.INTEGER.UNSIGNED,
    allowNull: false,
    references: { model: User, key: "id" },
    onDelete: "CASCADE",
  },
  amount: { type: DataTypes.INTEGER.UNSIGNED, allowNull: false },
  txHash: { type: DataTypes.CHAR(64), allowNull: false },
}, {
  tableName: "transactions",
  timestamps: true,
});

Transaction.belongsTo(Token, { foreignKey: "tokenId" });
Transaction.belongsTo(User, { as: "fromUser", foreignKey: "fromUserId" });
Transaction.belongsTo(User, { as: "toUser", foreignKey: "toUserId" });

export default Transaction;
