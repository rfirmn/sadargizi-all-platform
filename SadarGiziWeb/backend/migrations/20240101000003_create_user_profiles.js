// FILE: backend/migrations/20240101000003_create_user_profiles.js

export function up(knex) {
    return knex.schema.createTable('user_profiles', (table) => {
        table.increments('id').unsigned().primary();
        table.integer('user_id').unsigned().notNullable().unique();
        table.string('gender', 20).nullable();
        table.date('birth_date').nullable();
        table.decimal('height_cm', 5, 2).nullable();
        table.decimal('weight_kg', 5, 2).nullable();
        table.string('activity', 20).nullable();
        table.boolean('is_profile_complete').defaultTo(false);
        table.timestamp('created_at').defaultTo(knex.fn.now());
        table.timestamp('updated_at').defaultTo(knex.fn.now());

        table.foreign('user_id').references('id').inTable('users').onDelete('CASCADE');
        table.index('user_id', 'idx_profile_user_id');
    });
}

export function down(knex) {
    return knex.schema.dropTableIfExists('user_profiles');
}
