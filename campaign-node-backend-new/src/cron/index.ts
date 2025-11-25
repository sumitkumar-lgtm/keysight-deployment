import { logger } from '../shared/logger';

// Track cron job references
const cronJobs: { start: () => void; stop: () => void }[] = [];
let cronsInitialized = false;

export const initializeCrons = (): void => {
  if (cronsInitialized) {
    logger.warn('Cron jobs already initialized');
    return;
  }
  
  try {
    logger.info('Initializing cron jobs...');
    
    // Import cron modules
    const campaignUpdateCron = require('./campaign-update.cron');
    const eloquaFieldCron = require('./eloqua.field');
    const sendReminderCron = require('./sendReminder.cron');
    
    // Store references for graceful shutdown
    if (campaignUpdateCron.cronTask) {
      cronJobs.push(campaignUpdateCron.cronTask);
    }
    if (eloquaFieldCron.cronTask) {
      cronJobs.push(eloquaFieldCron.cronTask);
    }
    if (sendReminderCron.cronTask) {
      cronJobs.push(sendReminderCron.cronTask);
    }
    
    cronsInitialized = true;
    logger.info(`${cronJobs.length} cron jobs initialized successfully`);
    
  } catch (error: any) {
    logger.error(`Failed to initialize cron jobs: ${error.message}`);
    throw error;
  }
};

export const stopCrons = (): void => {
  if (!cronsInitialized) {
    return;
  }
  
  logger.info('Stopping all cron jobs...');
  
  let stoppedCount = 0;
  cronJobs.forEach((cronJob, index) => {
    try {
      cronJob.stop();
      stoppedCount++;
    } catch (error: any) {
      logger.error(`Failed to stop cron job ${index}: ${error.message}`);
    }
  });
  
  cronJobs.length = 0; // Clear array
  cronsInitialized = false;
  logger.info(`Stopped ${stoppedCount} cron jobs`);
};
