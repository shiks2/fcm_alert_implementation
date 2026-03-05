import AlertRepository from "../repositories/AlertRepository.js";
import NotificationService from "../fcm/NotificationService.js";
import UserRepository from "../repositories/UserRepository.js";

class AlertService {
  async createAlert(alertData) {
    const alert = await AlertRepository.create(alertData);

    if (alertData.userId) {
      try {
        const user = await UserRepository.findById(alertData.userId);
        if (user && user.fcmToken) {
          const result = await NotificationService.sendNotification(
            user.fcmToken,
            "New Alert",
            alertData.message || "You have a new alert",
            {
              alertId: alert._id.toString(),
              alertType: alert.alertType,
              message: alert.message,
              createdAt: alert.createdAt.toISOString(),
            },
          );

          if (
            !result.success &&
            result.error?.code === "messaging/registration-token-not-registered"
          ) {
            console.warn(
              `Invalid FCM token for user ${user._id}. Removing token.`,
            );
            await UserRepository.update(user._id, { fcmToken: null });
          }
        }
      } catch (error) {
        console.error("Failed to process notification logic:", error);
      }
    }

    return alert;
  }

  async getAlertsByUserId(userId) {
    return await AlertRepository.findByUserId(userId);
  }
}

export default new AlertService();
