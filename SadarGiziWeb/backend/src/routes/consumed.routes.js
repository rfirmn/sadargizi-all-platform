// FILE: backend/src/routes/consumed.routes.js

import { Router } from 'express';
import { authMiddleware } from '../middleware/auth.js';
import { consumeRecord, getConsumedRecords, deleteConsumedRecord } from '../controllers/consumed.controller.js';

const router = Router();

// POST /api/consumed/:scanId — Pindahkan scan_record → consumed_records
router.post('/:scanId', authMiddleware, consumeRecord);

// GET /api/consumed — Ambil daftar consumed records (?date=today|week)
router.get('/', authMiddleware, getConsumedRecords);

// DELETE /api/consumed/:id — Hapus consumed record
router.delete('/:id', authMiddleware, deleteConsumedRecord);

export default router;
