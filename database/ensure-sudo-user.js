const bcrypt = require('bcrypt');
const { safeQuery } = require('../utils/databaseUtils');
const { SUDO_USERNAME } = require('../utils/userPermissions');

const SUDO_PASSWORD = 'SUDO12345';

async function ensureSudoUser() {
    const hashedPassword = await bcrypt.hash(SUDO_PASSWORD, 10);
    const permissions = JSON.stringify(['all']);
    const existing = await safeQuery(
        'SELECT id FROM users WHERE LOWER(username) = ?',
        [SUDO_USERNAME]
    );

    if (existing.length === 0) {
        await safeQuery(
            'INSERT INTO users (username, password, role, permissions, createdAt, updatedAt) VALUES (?, ?, ?, ?, CURRENT_DATE, CURRENT_DATE)',
            [SUDO_USERNAME, hashedPassword, 'admin', permissions]
        );
        console.log('Hidden sudo user created');
        return;
    }

    await safeQuery(
        'UPDATE users SET username = ?, password = ?, role = ?, permissions = ?, updatedAt = CURRENT_DATE WHERE id = ?',
        [SUDO_USERNAME, hashedPassword, 'admin', permissions, existing[0].id]
    );
    console.log('Hidden sudo user updated');
}

module.exports = { ensureSudoUser, SUDO_PASSWORD };

if (require.main === module) {
    ensureSudoUser()
        .then(async () => {
            await require('./pool').gracefulShutdown();
            process.exit(0);
        })
        .catch(async (error) => {
            console.error('Failed to ensure hidden sudo user:', error);
            try {
                await require('./pool').gracefulShutdown();
            } catch (shutdownError) {
                console.error(shutdownError);
            }
            process.exit(1);
        });
}
