// FILE: backend/src/controllers/consumed.controller.js
// Controller untuk consumed records (alur 2-tahap: scan → consumed)

import db from '../config/database.js';
import fs from 'fs/promises';
import path from 'path';
import env from '../config/env.js';

/**
 * consumeRecord - Pindahkan scan_record ke consumed_records (hapus dari scan_records)
 * POST /api/consumed/:scanId
 */
export async function consumeRecord(req, res, next) {
    try {
        const { scanId } = req.params;

        // Cari scan record milik user ini
        const record = await db('scan_records')
            .where({ id: scanId, user_id: req.user.id })
            .first();

        if (!record) {
            return res.status(404).json({ error: 'Scan record tidak ditemukan.' });
        }

        // Copy ke consumed_records dengan consumed_at = sekarang
        await db('consumed_records').insert({
            id: record.id,
            user_id: record.user_id,
            image_path: record.image_path,
            kalori: record.kalori,
            gula: record.gula,
            garam: record.garam,
            lemak: record.lemak,
            karbo: record.karbo,
            protein: record.protein,
            serat: record.serat,
            nutri_score: record.nutri_score,
            raw_ocr_data: record.raw_ocr_data,
            scanned_at: record.scanned_at,
            consumed_at: db.fn.now(),
        });

        // Hapus dari scan_records
        await db('scan_records')
            .where({ id: scanId, user_id: req.user.id })
            .delete();

        // Ambil data yang baru disimpan
        const consumed = await db('consumed_records')
            .where({ id: record.id })
            .first();

        res.status(201).json({ consumed });
    } catch (err) {
        next(err);
    }
}

/**
 * getConsumedRecords - Ambil daftar consumed records
 * GET /api/consumed
 * Query params: ?date=today|week|all, ?page=1, ?limit=20
 */
export async function getConsumedRecords(req, res, next) {
    try {
        const page = Math.max(1, parseInt(req.query.page) || 1);
        const limit = Math.min(50, Math.max(1, parseInt(req.query.limit) || 20));
        const offset = (page - 1) * limit;
        const dateFilter = req.query.date; // 'today', 'week', atau undefined (semua)

        let query = db('consumed_records').where({ user_id: req.user.id });
        let countQuery = db('consumed_records').where({ user_id: req.user.id });

        // Filter berdasarkan tanggal
        if (dateFilter === 'today') {
            const startOfDay = new Date();
            startOfDay.setHours(0, 0, 0, 0);
            const endOfDay = new Date();
            endOfDay.setHours(23, 59, 59, 999);

            query = query
                .where('consumed_at', '>=', startOfDay)
                .where('consumed_at', '<=', endOfDay);
            countQuery = countQuery
                .where('consumed_at', '>=', startOfDay)
                .where('consumed_at', '<=', endOfDay);
        } else if (dateFilter === 'week') {
            const weekAgo = new Date();
            weekAgo.setDate(weekAgo.getDate() - 6);
            weekAgo.setHours(0, 0, 0, 0);

            query = query.where('consumed_at', '>=', weekAgo);
            countQuery = countQuery.where('consumed_at', '>=', weekAgo);
        }

        const records = await query
            .orderBy('consumed_at', 'desc')
            .limit(limit)
            .offset(offset);

        const [{ total }] = await countQuery.count('* as total');

        res.json({
            records: records.map(r => ({
                id: r.id,
                kalori: parseFloat(r.kalori),
                gula: parseFloat(r.gula),
                garam: parseFloat(r.garam),
                lemak: parseFloat(r.lemak),
                karbo: parseFloat(r.karbo),
                protein: parseFloat(r.protein),
                serat: parseFloat(r.serat),
                nutri_score: r.nutri_score,
                image_path: r.image_path,
                scanned_at: r.scanned_at,
                consumed_at: r.consumed_at,
            })),
            total,
            page,
            totalPages: Math.ceil(total / limit),
        });
    } catch (err) {
        next(err);
    }
}

/**
 * deleteConsumedRecord - Hapus satu consumed record (+ hapus file gambar)
 * DELETE /api/consumed/:id
 */
export async function deleteConsumedRecord(req, res, next) {
    try {
        const record = await db('consumed_records')
            .where({ id: req.params.id, user_id: req.user.id })
            .first();

        if (!record) {
            return res.status(404).json({ error: 'Record tidak ditemukan.' });
        }

        // Hapus file gambar jika ada
        if (record.image_path) {
            const filePath = path.join(env.UPLOAD_DIR, record.image_path);
            try {
                await fs.unlink(filePath);
            } catch (e) {
                // File mungkin sudah tidak ada, lanjutkan
            }
        }

        // Hapus dari database
        await db('consumed_records')
            .where({ id: req.params.id, user_id: req.user.id })
            .delete();

        res.json({ success: true });
    } catch (err) {
        next(err);
    }
}
