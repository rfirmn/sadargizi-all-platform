// FILE: backend/migrations/20240101000004_create_consumed_records.js

export function up(knex) {
    return knex.schema.createTable('consumed_records', (table) => {
        table.string('id', 36).primary();
        table.integer('user_id').unsigned().notNullable();
        table.string('image_path', 500).nullable();
        table.decimal('kalori', 10, 2).defaultTo(0);
        table.decimal('gula', 10, 2).defaultTo(0);
        table.decimal('garam', 10, 2).defaultTo(0);
        table.decimal('lemak', 10, 2).defaultTo(0);
        table.decimal('karbo', 10, 2).defaultTo(0);
        table.decimal('protein', 10, 2).defaultTo(0);
        table.decimal('serat', 10, 2).defaultTo(0);
        table.string('nutri_score', 1).notNullable();
        table.json('raw_ocr_data').nullable();
        table.timestamp('scanned_at').defaultTo(knex.fn.now());
        table.timestamp('consumed_at').defaultTo(knex.fn.now());

        table.foreign('user_id').references('id').inTable('users').onDelete('CASCADE');
        table.index('user_id', 'idx_consumed_user_id');
        table.index('consumed_at', 'idx_consumed_at');
    });
}

export function down(knex) {
    return knex.schema.dropTableIfExists('consumed_records');
}
