const { spawn } = require('child_process');
const { ensureDatabaseUrl } = require('../lib/databaseUrl');

ensureDatabaseUrl();

const args = process.argv.slice(2);
if (args.length === 0) {
    console.error('Usage: node scripts/with-database-url.js <command> [...args]');
    process.exit(1);
}

const child = spawn(args[0], args.slice(1), {
    stdio: 'inherit',
    env: process.env,
    shell: true
});

child.on('exit', (code) => {
    process.exit(code ?? 1);
});
