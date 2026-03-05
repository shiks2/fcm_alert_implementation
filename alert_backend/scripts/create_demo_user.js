import mongoose from 'mongoose';
import connectDB from '../src/config/db.js';
import User from '../src/models/User.js';
import UserRepository from '../src/repositories/UserRepository.js';

const run = async () => {
    await connectDB();

    try {
        const email = 'demo@example.com';
        const password = '1234';
        const name = 'Demo User';

        let user = await UserRepository.findByEmail(email);

        if (user) {
            console.log(`User already exists: ${user._id}`);
        } else {
            user = await User.create({
                name,
                email,
                password,
            });
            console.log(`User created: ${user._id}`);
        }

        console.log('Use this ID for the alert generator script.');
        process.exit(0);

    } catch (error) {
        console.error('Error creating user:', error);
        process.exit(1);
    }
};

run();
