// src/repositories/block.repo.js
import Block from "../models/block.model.js";

class BlockRepo {
  static async create(data) {
    return Block.create(data);
  }

  static async findById(id) {
    return Block.findByPk(id);
  }

  static async findAll(filter = {}) {
    return Block.findAll({ where: filter });
  }

  static async update(id, data) {
    return Block.update(data, { where: { id } });
  }

  static async delete(id) {
    return Block.destroy({ where: { id } });
  }
}

export default BlockRepo;
