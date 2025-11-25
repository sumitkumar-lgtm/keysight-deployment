import cron from 'node-cron';
import { logger } from '../shared/logger';
import { campaignService } from '../services';
import AppError from '../utils/appError.utils';
import { admin as adminModel } from '../models/admin.model';
import error from '../constants/error.constants';

/* Function to fetch Eloqua campaign and sync to event campaign */

let isSyncRunning = false;

async function handleCampaignUpdatedNotification() {
  if (isSyncRunning) {
    logger.warn('Campaign sync: Previous execution still running, skipping...');
    return;
  };
  try{
    const currentTime = new Date();
    const adminConfig = await adminModel.findOne({}).lean();
  
    const lastSyncAt = new Date(adminConfig?.lastSyncAt as Date);
  
    const diffMs = currentTime.getTime() - lastSyncAt.getTime();
    const diffMinutes = diffMs / (1000 * 60);
  
  
    if (diffMinutes <= 10) {
      throw new AppError(error.SYNC_TRIGGERED_BEFORE_TEN_MINUTES);
    };
  
    if (adminConfig?.syncStatus === 'in-progress') {
      throw new AppError(error.SYNC_INPROGRESS);
    };
  
    await campaignService.fetchAndSyncUpdatedCampaignsFromEloqua();
  
    logger.info('Campaign sync: Completed successfully');
  }catch(err: any) {
    logger.error(`Campaign sync: Failed with error: ${err.message}`);
  }finally {
    // Always clean up
    isSyncRunning = false;
    
    // Force garbage collection if available (Node.js with --expose-gc)
    if (global.gc) {
      global.gc();
    }
    
    // Add a small delay to allow memory cleanup
    await new Promise(resolve => setTimeout(resolve, 1000));
  }

};

/* run cron at 12 am midnight every day of month */
cron.schedule('0 */6 * * *', async () => {
logger.info('Starting Eloqua campaign fetch and sync...');
  
  try {
    await handleCampaignUpdatedNotification();
  } catch (error) {
    // This catch prevents the cron from stopping on unhandled errors
    logger.error(`Cron job execution failed: ${error}`);
  }
});


// Graceful shutdown handlers
process.on('SIGTERM', () => {
  logger.info('Received SIGTERM, shutting down cron jobs...');
  process.exit(0);
});

process.on('SIGINT', () => {
  logger.info('Received SIGINT, shutting down cron jobs...');
  process.exit(0);
});

