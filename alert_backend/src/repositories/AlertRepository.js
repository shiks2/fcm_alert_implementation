import Alert from "../models/Alert.js";

class AlertRepository {
  async create(alertData) {
    const alert = new Alert(alertData);
    return await alert.save();
  }

  async findByUserId(userId) {
    return await Alert.find({ userId });
  }
}

export default new AlertRepository();
