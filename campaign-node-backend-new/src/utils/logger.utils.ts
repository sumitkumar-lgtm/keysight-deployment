// import winston, { format, transports } from "winston";
// import LokiTransport from 'winston-loki';
// import * as dotenv from "dotenv";

// dotenv.config();

// const commonOptions: winston.LoggerOptions = {
//   level: "info",
//   format: winston.format.combine(
//     winston.format.timestamp(),
//     winston.format.printf(({ timestamp, level, message }) => {
//       return `[${timestamp}] [${level.toUpperCase()}]: ${message}`;
//     })
//   ),
// };
// const productionConfig: winston.LoggerOptions = {
//   transports: [
//     new LokiTransport({
//       host: process.env.LOKI_HOST as string,
//       labels: { app: process.env.BUYER_LOKI_APP || "node-app" },
//       json: true,
//       format: format.json(),
//       replaceTimestamp: true,
//       onConnectionError: (err: any) =>
//         console.error("Loki logging error:", err), // ✅ safer
//     }),
//     new transports.Console({
//       format: format.combine(format.simple(), format.colorize()),           
//     }),
//   ],
// };

// const config: winston.LoggerOptions = productionConfig;

// const logger = winston.createLogger({ ...commonOptions, ...config });

// export { logger };
