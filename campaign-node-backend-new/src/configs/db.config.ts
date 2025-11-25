import mongoose from "mongoose";
import * as dotenv from "dotenv";
dotenv.config();
import { logger } from "../shared/logger";

const MONGO_URI: any = process.env.DB_URI;

const connectDB = async () => {
  try {
    await mongoose.connect(MONGO_URI);
    logger.info("MongoDb is connected:");
    
  } catch (error: any) {
    logger.error(`BACKEND | MongoDB Connect | ${error}`);
    process.exit(1);
  }
};

export default connectDB;

