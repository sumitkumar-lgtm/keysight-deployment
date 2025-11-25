import winston from "winston";
import LokiTransport from "winston-loki";

const transportsList: winston.transport[] = [
  new winston.transports.Console({
    level: "debug",
    format: winston.format.combine(
      winston.format.timestamp(),
      winston.format.colorize(),
      winston.format.printf(({ level, message, timestamp }) => {
        return `${timestamp} [${level}] ${message}`;
      })
    ),
  }),
];

if (process.env.LOKI_HOST) {
  transportsList.push(
    new LokiTransport({
      host: process.env.LOKI_HOST!,
      labels: {
        app: process.env.APP_NAME || "campaign-backend",
        env: process.env.NODE_ENV || "dev",
      },
      json: true,
    })
  );
}

export const logger = winston.createLogger({
  level: process.env.LOG_LEVEL || "info",
  transports: transportsList,
});
