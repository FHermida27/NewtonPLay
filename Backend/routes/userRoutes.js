import express from 'express';
import { registerUser, loginUser, getUsuarios } from '../controllers/userController.js';

const router = express.Router();

router.post('/register', registerUser);
router.post('/login', loginUser);
router.get('/', getUsuarios);

export default router;
