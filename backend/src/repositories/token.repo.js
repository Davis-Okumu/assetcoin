// src/repositories/token.repo.js
import Token from "../models/token.model.js";

class TokenRepo {
  static async create(data) {
    return Token.create(data);
  }

  static async findById(id) {
    return Token.findByPk(id);
  }

  static async findByTokenId(tokenId) {
    return Token.findOne({ where: { tokenId } });
  }

  static async findAll(filter = {}) {
    return Token.findAll({ where: filter });
  }

  static async update(id, data) {
    return Token.update(data, { where: { id } });
  }

  static async delete(id) {
    return Token.destroy({ where: { id } });
  }
}

export default TokenRepo;
