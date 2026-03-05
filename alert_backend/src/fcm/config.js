import admin from 'firebase-admin';
import dotenv from 'dotenv';
import { createRequire } from 'module';

dotenv.config();

const require = createRequire(import.meta.url);
// You must ensure this file exists at this path
const serviceAccount = require('../../notify-demo-3be73-firebase-adminsdk-fbsvc-2138f520ea.json');

if (!admin.apps.length) {
    if (serviceAccount) {
        admin.initializeApp({
            credential: admin.credential.cert(serviceAccount),
        });
    } else {
        // Fallback to default application credentials (useful for GCP environments)
        // or if just testing without full credentials for now
        console.warn('Firebase Service Account Key not found. FCM notifications may not work.');
        admin.initializeApp();
    }
}

export default admin;
