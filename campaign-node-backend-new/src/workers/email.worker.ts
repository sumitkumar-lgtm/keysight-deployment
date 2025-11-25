import { Worker, Job } from 'bullmq';
import { connection } from '../utils/redis.utils';
import sendEmail from '../utils/sendMail.utils';
import { logger } from '../shared/logger';

const emailWorker = new Worker('email-queue', async (job: Job) => {
  logger.info(`job-details: ${job.data}`);
  await sendEmail(job.data);
},
  {
    connection, concurrency: 3, limiter: {
      max: 5,
      duration: 1000,
    },
  },
);

emailWorker.on('completed', async (job) => {
  logger.info(`Email job ${job.id} completed.`);
});

emailWorker.on('failed', (job, err) => {
  logger.error(`Email job ${job?.id} failed:`, err);
});
