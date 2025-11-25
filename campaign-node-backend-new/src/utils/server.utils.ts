// import express from "express";
// import cors from "cors";
// import morgan from "morgan";
// import router from "../router";
// import errorHandlerMiddleware from "../middleware/errorHandler.middleware";
// import swaggerUi from "swagger-ui-express";
// import swaggerDocument from "../swagger/swagger.json";

// const init = () => {
//   const app = express();
//   app.use(cors());
//   app.use(morgan("dev"));
//   app.use(express.json({ limit: "50mb" }));

//   app.use(express.urlencoded({ extended: false }));
//   app.use("/swagger", swaggerUi.serve, swaggerUi.setup(swaggerDocument));

//   app.use("/api/v1", router);

//   app.use(errorHandlerMiddleware);

//   app.use("/", (req, res) => {
//     res.status(404).json({
//       success: false,
//       message: "Route not found",
//     });
//   });

//   return app;
// };

// export default init;
