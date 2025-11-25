// file for migration change
import config from "./config";
import path from "path";

export default {
  uri: config.mongoose.url,
  collection: "migrations",
  migrationsPath: path.join(__dirname, "../../migrations"),
  templatePath: path.join(__dirname, "../../migrations/template.ts"),
  autosync: true,
};
