import AlertService from '../services/AlertService.js';

class AlertController {
    async createAlert(req, res) {
        try {
            const { alertType, message, userId } = req.body;
            if (!alertType || !message || !userId) {
                res.status(400);
                throw new Error('Please add all fields');
            }

            const alert = await AlertService.createAlert({ alertType, message, userId });
            res.status(201).json(alert);
        } catch (error) {
            res.status(400).json({ message: error.message });
        }
    }

    async getAlertsByUser(req, res) {
        try {
            const alerts = await AlertService.getAlertsByUserId(req.params.userId);
            res.status(200).json(alerts);
        } catch (error) {
            res.status(404).json({ message: error.message });
        }
    }
}

export default new AlertController();
