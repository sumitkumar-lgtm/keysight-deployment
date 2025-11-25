import config from '../configs/config'
import { Redis } from 'ioredis'

export const connection = new Redis({
  host: config.redis_host, // or your Redis host
  port: config.redis_port,
  maxRetriesPerRequest: null
})
