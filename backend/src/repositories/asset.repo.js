// src/repositories/asset.repo.js
import Asset from "../models/asset.model.js";

class AssetRepo {
  static async create(data) {
    return Asset.create(data);
  }

  static async findById(id) {
    return Asset.findByPk(id);
  }

  static async findByOwner(ownerId) {
    return Asset.findAll({ where: { ownerId } });
  }

  static async findAll(filter = {}) {
    return Asset.findAll({ where: filter });
  }

  static async update(id, data) {
    return Asset.update(data, { where: { id } });
  }

  static async delete(id) {
    return Asset.destroy({ where: { id } });
  }
}

export default AssetRepo;
