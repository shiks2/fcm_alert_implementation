import express from 'express';
import AlertController from '../controllers/AlertController.js';

const router = express.Router();

router.post('/', AlertController.createAlert);
router.get('/user/:userId', AlertController.getAlertsByUser);

export default router;
