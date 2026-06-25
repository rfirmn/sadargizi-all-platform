// FILE: backend/src/controllers/profile.controller.js
// Controller untuk user profile kesehatan (UPSERT di tabel user_profiles)

import db from '../config/database.js';
import { body, validationResult } from 'express-validator';

/**
 * Validation rules untuk update profile
 */
export const profileValidation = [
    body('gender')
        .optional()
        .isIn(['Laki-laki', 'Perempuan'])
        .withMessage('Gender harus "Laki-laki" atau "Perempuan"'),
    body('birth_date')
        .optional()
        .isISO8601()
        .toDate()
        .withMessage('Format tanggal lahir tidak valid (gunakan YYYY-MM-DD)'),
    body('height_cm')
        .optional()
        .isFloat({ min: 50, max: 300 })
        .withMessage('Tinggi badan harus antara 50–300 cm'),
    body('weight_kg')
        .optional()
        .isFloat({ min: 10, max: 500 })
        .withMessage('Berat badan harus antara 10–500 kg'),
    body('activity')
        .optional()
        .isIn(['Sedentari', 'Ringan', 'Sedang', 'Berat', 'Sangat Berat'])
        .withMessage('Aktivitas tidak valid'),
];

/**
 * updateProfile - Create/Update profil kesehatan user (UPSERT)
 * PUT /api/auth/profile
 */
export async function updateProfile(req, res, next) {
    try {
        const errors = validationResult(req);
        if (!errors.isEmpty()) {
            return res.status(400).json({ error: errors.array()[0].msg });
        }

        const { gender, birth_date, height_cm, weight_kg, activity } = req.body;

        // Cek apakah profil sudah ada
        const existing = await db('user_profiles')
            .where({ user_id: req.user.id })
            .first();

        // Tentukan apakah profil lengkap (semua field terisi)
        const updatedData = { gender, birth_date, height_cm, weight_kg, activity };
        const isComplete = Object.values(updatedData).every(v => v !== undefined && v !== null && v !== '');

        if (existing) {
            // Update existing profile
            await db('user_profiles')
                .where({ user_id: req.user.id })
                .update({
                    ...updatedData,
                    is_profile_complete: isComplete,
                    updated_at: db.fn.now(),
                });
        } else {
            // Insert new profile
            await db('user_profiles').insert({
                user_id: req.user.id,
                ...updatedData,
                is_profile_complete: isComplete,
            });
        }

        // Ambil data yang baru disimpan
        const profile = await db('user_profiles')
            .where({ user_id: req.user.id })
            .first();

        res.json({ profile });
    } catch (err) {
        next(err);
    }
}

/**
 * getProfile - Ambil profil kesehatan user
 * GET /api/auth/profile
 */
export async function getProfile(req, res, next) {
    try {
        const profile = await db('user_profiles')
            .where({ user_id: req.user.id })
            .first();

        if (!profile) {
            // Return empty profile jika belum diisi
            return res.json({
                profile: {
                    gender: null,
                    birth_date: null,
                    height_cm: null,
                    weight_kg: null,
                    activity: null,
                    is_profile_complete: false,
                },
            });
        }

        res.json({ profile });
    } catch (err) {
        next(err);
    }
}
