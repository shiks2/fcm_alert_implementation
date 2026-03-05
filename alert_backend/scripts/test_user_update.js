import mongoose from 'mongoose';
import connectDB from '../src/config/db.js';
import User from '../src/models/User.js';
import UserService from '../src/services/UserService.js';

const run = async () => {
    await connectDB();

    try {
        // Create a test user
        const user = await User.create({
            name: 'Update Test User',
            email: `update_test_${Date.now()}@example.com`,
            password: 'password123',
        });

        console.log('Test user created:', user._id);
        console.log('Initial FCM Token:', user.fcmToken);

        // Update the user with an FCM token
        const updatedUser = await UserService.updateUser(user._id, {
            fcmToken: 'new_fcm_token_updated',
        });

        console.log('User updated.');
        console.log('New FCM Token:', updatedUser.fcmToken);

        if (updatedUser.fcmToken === 'new_fcm_token_updated') {
            console.log('SUCCESS: FCM Token updated successfully.');
        } else {
            console.error('FAILURE: FCM Token was NOT updated.');
        }

        // Cleanup
        await User.findByIdAndDelete(user._id);
        console.log('Cleanup complete.');

    } catch (error) {
        console.error('Error running test:', error);
    } finally {
        await mongoose.disconnect();
    }
};

run();
