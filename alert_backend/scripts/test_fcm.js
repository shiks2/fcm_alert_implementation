import mongoose from 'mongoose';
import connectDB from '../src/config/db.js';
import User from '../src/models/User.js';
import AlertService from '../src/services/AlertService.js';
import NotificationService from '../src/fcm/NotificationService.js';

const run = async () => {
    await connectDB();

    // Mock NotificationService.sendNotification to verify it's called
    const originalSendNotification = NotificationService.sendNotification;
    let notificationSent = false;
    NotificationService.sendNotification = async (token, title, body, data) => {
        console.log(`[MOCK] Sending notification to ${token}: ${title} - ${body}`, data);
        notificationSent = true;
        return { success: true };
    };

    try {
        // Create a test user
        const user = await User.create({
            name: 'Test User',
            email: `testuser_${Date.now()}@example.com`,
            password: 'password123',
            fcmToken: 'test_fcm_token_12345',
        });

        console.log('Test user created:', user._id);

        // Create an alert for the user
        const alert = await AlertService.createAlert({
            alertType: 'INFO',
            message: 'This is a test alert',
            userId: user._id,
        });

        console.log('Alert created:', alert);

        if (notificationSent) {
            console.log('SUCCESS: Notification was triggered.');
        } else {
            console.error('FAILURE: Notification was NOT triggered.');
        }

        // Cleanup
        await User.findByIdAndDelete(user._id);
        // We might want to keep the alert or delete it too, but let's delete it to be clean
        // assuming we can import Alert model or just leave it
        console.log('Cleanup complete.');

    } catch (error) {
        console.error('Error running test:', error);
    } finally {
        await mongoose.disconnect();
    }
};

run();
