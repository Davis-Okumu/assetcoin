// src/models/wallet.model.js
import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import User from "./user.model.js";

const Wallet = sequelize.define("Wallet", {
  id: { type: DataTypes.INTEGER.UNSIGNED, autoIncrement: true, primaryKey: true },
  userId: {
    type: DataTypes.INTEGER.UNSIGNED,
    allowNull: false,
    references: { model: User, key: "id" },
    onDelete: "CASCADE",
  },
  fiatBalance: { type: DataTypes.DECIMAL(20,2), defaultValue: 0 },
}, {
  tableName: "wallets",
  timestamps: true,
});

Wallet.belongsTo(User, { foreignKey: "userId" });

export default Wallet;
