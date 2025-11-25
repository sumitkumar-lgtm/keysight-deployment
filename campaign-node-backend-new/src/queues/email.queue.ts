import { Queue } from 'bullmq'
import { connection } from '../utils/redis.utils'

export const emailQueue = new Queue('email-queue', { connection })
