import fetch from 'node-fetch';

const USER_ID = process.argv[2] || '698d6ae8842af31b18162e27'; // Default to the demo user or pass as arg
const API_URL = 'http://localhost:5000/alerts';

const alertTypes = ['INFO', 'WARNING', 'CRITICAL'];

const generateAlert = async () => {
    const type = alertTypes[Math.floor(Math.random() * alertTypes.length)];
    const message = `Automated Alert: System status is ${type} at ${new Date().toLocaleTimeString()}`;

    try {
        const response = await fetch(API_URL, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                alertType: type,
                message,
                userId: USER_ID,
            }),
        });

        if (response.ok) {
            const data = await response.json();
            console.log(`[${new Date().toISOString()}] Alert Sent: ${type} - ID: ${data._id}`);
        } else {
            console.error(`Failed to send alert: ${response.statusText}`);
        }
    } catch (error) {
        console.error('Error sending alert:', error.message);
    }
};

console.log(`Starting Alert Generator for User ID: ${USER_ID}`);
console.log('Press Ctrl+C to stop.');

// Run immediately
generateAlert();

// Run every 1 minute
setInterval(generateAlert, 60000);
