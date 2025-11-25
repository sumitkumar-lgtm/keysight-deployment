import cron from 'node-cron';
import { campaign as campaignModel } from '../models/campaign.model';
import sendEmail from '../utils/sendMail.utils';
import { User as userModel } from '../models/user.model';
import config from '../configs/config';
import { generateCampaignSpreadsheet } from '../services/campaign.service'//'src/services/campaign.service';
import { logger } from '../shared/logger';

const days = [7, 14, 21];

// create an array of date ranges for each day
const dateRanges = days.map((d) => {
  const now = new Date();
  const startOfDay = new Date(now.getTime() - d * 24 * 60 * 60 * 1000);
  startOfDay.setHours(0, 0, 0, 0);

  const endOfDay = new Date(startOfDay);
  endOfDay.setHours(23, 59, 59, 999);

  return { start: startOfDay, end: endOfDay };
});

const reminderDraftScheduler = async () => {
  let campaigns;
  try {
    const now = new Date();
    campaigns = await campaignModel.aggregate([
      {
        $match: {
          status: 'draft', $or: dateRanges.map(({ start, end }) => ({
            createdAt: { $gte: start, $lte: end },
          })),
        }
      },
      {
        $group: {
          _id: '$userId',
          draftId: { $first: '$draftId' },
          campaignName: { $first: '$campaignName' },
          createdAt: { $first: '$createdAt' },
        },
      },
      {
        $project: {
          _id: 0,
          userId: '$_id',
          draftId: 1,
          campaignName: 1,
          createdAt: 1,
        },
      },
    ]);

    let processedCount = 0;
    for (const campaign of campaigns) {
      const reminderCampaignLink = `${config.frontendBaseUrl}/#/additional-details-route/${campaign.draftId}`;
      const { createdAt }: any = campaign;
      const diffDays = Math.floor((now.getTime() - createdAt?.getTime()) / (1000 * 60 * 60 * 24));
      const userDetails = await userModel.findOne({
        _id: campaign.userId,
        isDeleted: false,
        isAccepted: true
      });

      if (!userDetails) continue;

      const emailPayload = {
        name: `${userDetails?.firstName} ${userDetails?.lastName}`,
        email: userDetails?.email,
        subject: 'Your campaign is still in draft',
        campaignName: campaign.campaignName,
        link: reminderCampaignLink,
        HTMLtemplate: 'reminder-campaign-draft.ejs.html',
      };

      if ([7, 14, 21].includes(diffDays)) {
        await sendEmail(emailPayload);
        processedCount++;
      }

      // Memory cleanup every 50 emails
      if (processedCount % 50 === 0 && global.gc) {
        global.gc();
      }
    }

    logger.info('Cron executed successfully');
  } catch (error) {
    logger.error('Error running campaign reminder cron job:', error);
    throw error;
  } finally {
    // Force cleanup
    campaigns = null;
    if (global.gc) global.gc();
  }
};

// Weekly reminders (up to 3 weeks) to Managers with pending request approvals.

const reminderManagerReviewScheduler = async () => {
  let campaigns;
  try {
    campaigns = await campaignModel.find({
      status: "in-review", $or: dateRanges.map(({ start, end }) => ({
        createdAt: { $gte: start, $lte: end },
      })),
    });
    const currentDate = new Date();
    // mapp to collect campaigns per reviewer
    const reviewerCampaignMap = new Map<string, any[]>();

    for (const cam of campaigns) {
      if (!Array.isArray(cam.assignedReviewers)) continue;

      for (const userId of cam.assignedReviewers) {
        const normalizedId = typeof userId === "string" ? userId : userId.toString();

        if (!reviewerCampaignMap.has(normalizedId)) {
          reviewerCampaignMap.set(normalizedId, []);
        }

        const createdAt = cam.createdAt as Date;
        const diffDays = Math.floor(
          (currentDate.getTime() - createdAt.getTime()) / (1000 * 60 * 60 * 24)
        );

        if ([7, 14, 21].includes(diffDays)) {
          // deviding the campaigns list on the baiss of id
          reviewerCampaignMap.get(normalizedId)?.push(cam);
        }
      }
    }
    // Send email per reviewer with all their campaigns
    let emailCount = 0;
    for (const [reviewerId, assignedCampaigns] of reviewerCampaignMap.entries()) {
      if (assignedCampaigns.length === 0) continue;

      try {
        const userDetails = await userModel.findOne({
          _id: reviewerId,
          role: "manager",
          isDeleted: false,
          isAccepted: true
        }).select('firstName lastName email').lean();

        if (!userDetails) continue;

        // Generate spreadsheet in chunks if too many campaigns
        let buffer;
        if (assignedCampaigns.length > 50) {
          logger.warn(`Large campaign set for reviewer ${reviewerId}: ${assignedCampaigns.length} campaigns`);
          // Process in chunks or implement streaming in generateCampaignSpreadsheet
        }

        buffer = await generateCampaignSpreadsheet(assignedCampaigns);

        const emailPayload = {
          reviewerName: `${userDetails.firstName} ${userDetails.lastName}`,
          email: userDetails.email,
          subject: 'Campaigns assigned to you are still in review',
          campaigns: assignedCampaigns,
          reviewLink: `${config.frontendBaseUrl}/#/dashboard-route`,
          HTMLtemplate: 'reminder-campaign-to-manager.ejs.html',
          attachments: [
            {
              filename: 'Campaign_metadata.xlsx',
              content: buffer,
              contentType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            },
          ],
        };

        await sendEmail(emailPayload);
        emailCount++;

        // Cleanup after each email
        buffer = null;
        if (emailCount % 10 === 0 && global.gc) {
          global.gc();
        }

      } catch (reviewerError) {
        logger.error(`Error sending reminder to reviewer ${reviewerId}:`, reviewerError);
      }
    }
  } catch (error) {
    logger.error('Error in reminderManagerReviewScheduler:', error);
    throw error;
  } finally {
    // Force cleanup
    campaigns = null;
    if (global.gc) global.gc();
  }
};


// Main cron job with proper error handling
const setupReminderCron = () => {
  let isRunning = false;

  const cronTask = cron.schedule('0 8 * * *', async () => {
    if (isRunning) {
      logger.warn('Reminder cron already running, skipping...');
      return;
    }

    isRunning = true;
    logger.info('Starting reminder cron job...');

    try {
      await reminderDraftScheduler();
      await reminderManagerReviewScheduler();
      logger.info('Reminder cron job completed successfully');
    } catch (error) {
      logger.error('Reminder cron job failed:', error);
    } finally {
      isRunning = false;
      
      // Final memory cleanup
      await new Promise(resolve => setTimeout(resolve, 1000));
      if (global.gc) global.gc();
    }
  });

  // Graceful shutdown
  process.on('SIGTERM', () => {
    logger.info('Stopping reminder cron...');
    cronTask.stop();
    process.exit(0);
  });

  process.on('SIGINT', () => {
    logger.info('Stopping reminder cron...');
    cronTask.stop();
    process.exit(0);
  });

  return cronTask;
};

// Initialize the cron
export const reminderCron = setupReminderCron();