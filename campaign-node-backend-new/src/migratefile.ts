import { exec } from 'child_process';
import { promisify } from 'util';
import path from 'path';
import config from './configs/config'
import { logger } from './shared/logger';
const execPromise = promisify(exec);

export const runMigrations = async () => {
  try {
    const migrateConfigPath = path.join(__dirname, 'configs', 'migrate.config.ts');
    const mongoUri = config.mongoose.url;

    logger.info(`Running migrations using config: ${migrateConfigPath}`);
    const { stdout, stderr } = await execPromise(
      `npm run migrate:up -- --uri "${mongoUri}"`,
      {
        maxBuffer: 1024 * 1024, // Limit output to 1MB
        timeout: 5 * 60 * 1000 // 5 minute timeout
      }
    );

    if (stderr) {
      logger.warn('Migration warnings:', stderr.substring(0, 500)); // Limit log size
    }
    logger.info(`Migration output: ${stdout}`);

    logger.info('Migrations completed successfully');
  } catch (error) {
    logger.error(`Migration failed: ${error}`);
    throw error;
  }
};
