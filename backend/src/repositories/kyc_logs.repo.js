// src/repositories/kyc_logs.repo.js
import KycLog from "../models/kyc_logs.model.js";

class KycLogRepo {
  static async create(data) {
    return KycLog.create(data);
  }

  static async findById(id) {
    return KycLog.findByPk(id);
  }

  static async findByUser(userId) {
    return KycLog.findAll({ where: { userId } });
  }

  static async update(id, data) {
    return KycLog.update(data, { where: { id } });
  }

  static async delete(id) {
    return KycLog.destroy({ where: { id } });
  }
}

export default KycLogRepo;
