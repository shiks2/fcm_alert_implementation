import admin from "./config.js";

class NotificationService {
  async sendNotification(token, title, body, data = {}) {
    if (!token) {
      console.warn("No FCM token provided for notification");
      return { success: false, error: "No token provided" };
    }

    const message = {
      notification: {
        title,
        body,
      },
      data,
      token,
      android: {
        priority: "high",
        ttl: 3600 * 24 * 1000,
      },
    };

    try {
      const response = await admin.messaging().send(message);
      console.log("Successfully sent message:", response);
      return { success: true, response };
    } catch (error) {
      console.error("Error sending message:", error);
      // Return error details so the caller can handle it
      return { success: false, error };
    }
  }
}

export default new NotificationService();
