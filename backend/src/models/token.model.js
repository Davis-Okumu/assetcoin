// src/models/token.model.js
import { DataTypes } from "sequelize";
import sequelize from "../config/db.js";
import Asset from "./asset.model.js";

const Token = sequelize.define("Token", {
  id: { type: DataTypes.INTEGER.UNSIGNED, autoIncrement: true, primaryKey: true },
  assetId: {
    type: DataTypes.INTEGER.UNSIGNED,
    allowNull: false,
    references: { model: Asset, key: "id" },
    onDelete: "CASCADE",
  },
  tokenId: { type: DataTypes.CHAR(36), allowNull: false, unique: true },
  totalSupply: { type: DataTypes.INTEGER.UNSIGNED, allowNull: false },
}, {
  tableName: "tokens",
  timestamps: true,
});

Token.belongsTo(Asset, { foreignKey: "assetId" });

export default Token;
