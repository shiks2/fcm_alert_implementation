import express from 'express';
import UserController from '../controllers/UserController.js';

const router = express.Router();

router.post('/', UserController.registerUser);
router.get('/:id', UserController.getUser);
router.put('/:id', UserController.updateUser);

export default router;
