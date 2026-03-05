import express from 'express';
import dotenv from 'dotenv';
import cors from 'cors';
import connectDB from './src/config/db.js';

dotenv.config();

connectDB();

const app = express();

app.use(cors());
app.use(express.json());

app.get('/', (req, res) => {
    res.send('API is running...');
});

import userRoutes from './src/routes/userRoutes.js';
import alertRoutes from './src/routes/alertRoutes.js';

const PORT = process.env.PORT || 5000;

app.use('/users', userRoutes);
app.use('/alerts', alertRoutes);

app.listen(PORT, console.log(`Server running on port ${PORT}`));
