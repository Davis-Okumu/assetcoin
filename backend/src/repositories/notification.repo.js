// src/repositories/notification.repo.js
import Notification from "../models/notification.model.js";

class NotificationRepo {
  static async create(data) {
    return Notification.create(data);
  }

  static async findById(id) {
    return Notification.findByPk(id);
  }

  static async findByUser(userId) {
    return Notification.findAll({ where: { userId } });
  }

  static async update(id, data) {
    return Notification.update(data, { where: { id } });
  }

  static async delete(id) {
    return Notification.destroy({ where: { id } });
  }
}

export default NotificationRepo;
