import "dotenv/config"
import express, { Application, Request, Response } from "express"
import helmet from "helmet"
import cors from "cors"
import router from "./route"
import swaggerUi from "swagger-ui-express"
import swaggerDocument from "./swagger/swagger.json";
import errorHandlerMiddleware from "./middleware/error-handler.middleware"
import { initializeCrons } from "./cron"; // Controlled cron initialization
import { requestLogger } from "./utils/request.utils"
import config from "./configs/config"

const createServer = (): express.Application => {
  const app: Application = express()
  app.use(helmet({ crossOriginResourcePolicy: false }))
  const allowedOrigins = config.allowedOrigin?.split(',').map((origin: string) => origin.trim()).filter(Boolean);

  app.use(cors({
    origin: function (origin, callback) {
      if (!origin || allowedOrigins.includes(origin)) {
        callback(null, true);
      } else {
        callback(new Error("Not allowed by CORS"));
      }
    },
    credentials: true
  }));

  app.use(requestLogger);

  app.use(express.json({
    limit: '10mb'
  }))
  app.use(express.urlencoded({ extended: true, limit: '10mb' }))


  app.use("/api", router);
  app.use("/swagger", swaggerUi.serve, swaggerUi.setup(swaggerDocument))

  // eslint-disable-next-line no-unused-vars
  app.get("/", async (_req: Request, res: Response): Promise<Response> => {
    return res.status(200).send({
      success: true,
      message: "The server is running",
    })
  })



  // Health check with memory info
  app.get("/health", async (_req: Request, res: Response): Promise<Response> => {
    const used = process.memoryUsage();
    return res.status(200).send({
      success: true,
      message: "Server is healthy",
      memory: {
        rss: `${Math.round(used.rss / 1024 / 1024)} MB`,
        heapUsed: `${Math.round(used.heapUsed / 1024 / 1024)} MB`,
      },
      uptime: process.uptime(),
    })
  })

  app.use("/", (_req, res) => {
    res.status(404).json({
      success: false,
      message: "Route not found",
    })
  })

  app.use(errorHandlerMiddleware);

  initializeCrons();

  return app
}

export default createServer
