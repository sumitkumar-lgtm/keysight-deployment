
import { logger } from "./shared/logger";
import createServer from "./app";
import connectDB from "./configs/db.config";
import { runMigrations } from "./migratefile";

const port = process.env.PORT || 8000;

const app = createServer();

const startServer = async () => {
  try {
    await runMigrations()
    await connectDB();
    app.listen(port, (): void => {
      logger.info(`Connected successfully on port ${port}`);
    });
  } catch (error) {
    logger.error(`Error occurred: ${(error as any).message}`);
  }
};

startServer();
