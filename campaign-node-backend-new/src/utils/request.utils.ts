import morgan from 'morgan';
import { logger } from '../shared/logger';

morgan.token('user-agent', (req) => req.headers['user-agent'] || '');
morgan.token('ip', (req) => {
  const forwarded = req.headers['x-forwarded-for'];
  if (Array.isArray(forwarded)) return forwarded[0];
  return (forwarded as string) || req.socket.remoteAddress;
});

const stream = {
  write: (message: string) => {
    const match = message.match(/\s(\d{3})\s/);
    const status = match ? parseInt(match[1], 10) : 200;

    const logLevel = status >= 500 ? 'error' : status >= 400 ? 'warn' : 'info';

    logger[logLevel](message.trim());
  },
};

export const requestLogger = morgan(
  ':method :url | :status | from=:ip | UA=":user-agent" | :response-time ms',
  { stream }
);
