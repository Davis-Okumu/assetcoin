// src/repositories/wallet.repo.js
import Wallet from "../models/wallet.model.js";

class WalletRepo {
  static async create(data) {
    return Wallet.create(data);
  }

  static async findById(id) {
    return Wallet.findByPk(id);
  }

  static async findByUser(userId) {
    return Wallet.findOne({ where: { userId } });
  }

  static async update(id, data) {
    return Wallet.update(data, { where: { id } });
  }

  static async delete(id) {
    return Wallet.destroy({ where: { id } });
  }
}

export default WalletRepo;
