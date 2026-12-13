require('dotenv').config();

function buildDatabaseUrl() {
    if (process.env.DATABASE_URL) {
        return process.env.DATABASE_URL;
    }

    const user = encodeURIComponent(process.env.DB_USER || 'root');
    const password = encodeURIComponent(process.env.DB_PASSWORD || '');
    const host = process.env.DB_HOST || 'localhost';
    const port = process.env.DB_PORT || 3306;
    const database = process.env.DB_NAME || 'chanic_db';
    return `mysql://${user}:${password}@${host}:${port}/${database}`;
}

function ensureDatabaseUrl() {
    process.env.DATABASE_URL = buildDatabaseUrl();
    return process.env.DATABASE_URL;
}

module.exports = {
    buildDatabaseUrl,
    ensureDatabaseUrl
};
