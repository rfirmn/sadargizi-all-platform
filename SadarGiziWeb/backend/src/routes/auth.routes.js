import { Router } from 'express';
import { register, login, me, registerValidation, loginValidation } from '../controllers/auth.controller.js';
import { updateProfile, getProfile, profileValidation } from '../controllers/profile.controller.js';
import { authMiddleware } from '../middleware/auth.js';

const router = Router();

router.post('/register', registerValidation, register);
router.post('/login', loginValidation, login);
router.get('/me', authMiddleware, me);
router.put('/profile', authMiddleware, profileValidation, updateProfile);
router.get('/profile', authMiddleware, getProfile);

export default router;
