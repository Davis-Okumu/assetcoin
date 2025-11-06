// src/repositories/transaction.repo.js
import Transaction from "../models/transaction.model.js";

class TransactionRepo {
  static async create(data) {
    return Transaction.create(data);
  }

  static async findById(id) {
    return Transaction.findByPk(id);
  }

  static async findAll(filter = {}) {
    return Transaction.findAll({ where: filter });
  }

  static async update(id, data) {
    return Transaction.update(data, { where: { id } });
  }

  static async delete(id) {
    return Transaction.destroy({ where: { id } });
  }
}

export default TransactionRepo;
