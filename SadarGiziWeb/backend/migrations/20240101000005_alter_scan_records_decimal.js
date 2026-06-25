// FILE: backend/migrations/20240101000005_alter_scan_records_decimal.js
// Mengubah tipe data kolom nutrisi di scan_records dari INT ke DECIMAL(10,2)
// agar konsisten dengan nilai double dari mobile

export async function up(knex) {
    await knex.schema.alterTable('scan_records', (table) => {
        table.decimal('kalori', 10, 2).defaultTo(0).alter();
        table.decimal('gula', 10, 2).defaultTo(0).alter();
        table.decimal('garam', 10, 2).defaultTo(0).alter();
        table.decimal('lemak', 10, 2).defaultTo(0).alter();
        table.decimal('karbo', 10, 2).defaultTo(0).alter();
        table.decimal('protein', 10, 2).defaultTo(0).alter();
        table.decimal('serat', 10, 2).defaultTo(0).alter();
    });
}

export async function down(knex) {
    await knex.schema.alterTable('scan_records', (table) => {
        table.integer('kalori').defaultTo(0).alter();
        table.integer('gula').defaultTo(0).alter();
        table.integer('garam').defaultTo(0).alter();
        table.integer('lemak').defaultTo(0).alter();
        table.integer('karbo').defaultTo(0).alter();
        table.integer('protein').defaultTo(0).alter();
        table.integer('serat').defaultTo(0).alter();
    });
}
