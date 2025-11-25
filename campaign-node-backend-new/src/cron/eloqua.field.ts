import cron from "node-cron";
import {
  fetchCampaignfields,
  updateCampaignField,
} from "../services/campaign.service";
import { logger } from "../shared/logger";
// import connectDB from "../configs/db.config";
// import mongoose from "mongoose";
// import AppError from "src/utils/appError.utils";

const BATCH_SIZE = 5; // Number of fields to process concurrently
const BATCH_DELAY = 1000; // Increased delay for better resource cleanup

async function processBatch(batch: any[]): Promise<number> {
  let successCount = 0;

  for (const field of batch) {
    try {
      await updateCampaignField(field);
      successCount++;
    } catch (err: any) {
      logger.error(`Failed to update field ${field.id}: ${err.message}`);
    }
  }

  return successCount;
}
// Function to fetch Eloqua fields and update MongoDB
async function fetchFieldsWithValues() {
  let eloquaFields;
  let fields: any[] = [];
  try {
    logger.info("Starting Eloqua field update...");
    eloquaFields = await fetchCampaignfields();

    if (!eloquaFields?.data?.elements) {
      logger.warn("No fields found in Eloqua response");
      return;
    }
    fields = eloquaFields?.data?.elements;
    logger.info(`Processing ${fields.length} fields`);

    let totalProcessed = 0;
    let totalSuccess = 0;
    // Process fields in parallel
    for (let i = 0; i < fields.length; i += BATCH_SIZE) {
      const batch = fields.slice(i, i + BATCH_SIZE);
      const batchNumber = Math.floor(i / BATCH_SIZE) + 1;
      const totalBatches = Math.ceil(fields.length / BATCH_SIZE);
      logger.info(`Processing batch ${batchNumber} of ${totalBatches} (${batch.length} fields)`);
      const successCount = await processBatch(batch);
      totalSuccess += successCount;
      totalProcessed += batch.length;

      // Force garbage collection if available
      if (global.gc) {
        global.gc();
      }

      if (i + BATCH_SIZE < fields.length) {
        await new Promise((resolve) => setTimeout(resolve, BATCH_DELAY));
      }
    }

    logger.info("Eloqua field update completed");
  } catch (error: any) {
    logger.error(`Critical error in field update: ${error.message}`);
  } finally {
    // Clean up memory
    eloquaFields = null;
    fields.length = 0; // Clear array

    // Final memory cleanup
    if (global.gc) {
      global.gc();
    }
  }
}

let isCronRunning = false;

const fieldSyncCron = cron.schedule('0 0 1 * *', async () => {
  if (isCronRunning) {
    logger.warn("Field sync cron is already running, skipping...");
    return;
  }

  isCronRunning = true;
  const startTime = Date.now();

  try {
    logger.info("Starting scheduled Eloqua field update...");
    await fetchFieldsWithValues();

    const duration = Date.now() - startTime;
    logger.info(`Field sync completed in ${duration}ms`);

  } catch (error: any) {
    logger.error(`Field sync cron failed: ${error.message}`);
  } finally {
    isCronRunning = false;

    // Final memory cleanup
    await new Promise(resolve => setTimeout(resolve, 2000));
    if (global.gc) {
      global.gc();
    }
  }
});

// Graceful shutdown
process.on('SIGTERM', () => {
  logger.info("Received SIGTERM, stopping field sync cron...");
  fieldSyncCron.stop();
});

process.on('SIGINT', () => {
  logger.info("Received SIGINT, stopping field sync cron...");
  fieldSyncCron.stop();
});


// if (process.argv.includes("--runNow")) {
//   (async () => {
//     try {
//       await connectDB();
//       await fetchFieldsWithValues();
//     } catch (error) {
//       logger.error("Error during sync:", error);
//       process.exit(1);
//     } finally {
//       await mongoose.disconnect(); // Always try to disconnect
//       process.exit(0);
//     }
//   })();
// }
