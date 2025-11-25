// import mongoose from 'mongoose';
// import axios from "axios";
// import config from "./src/configs/config";
// import EloquaFieldMappingSchema from './src/models/eloquaSchema.model';
// import { getEloquaAuthHeader } from "./src/utils/eloqua-auth.utils";
// import { StatusCodes } from "http-status-codes";
// import AppError from "./src/utils/appError.utils";
// import { logger } from "./src/shared/logger";
// import connectDB from "./src/configs/db.config";

// const token = getEloquaAuthHeader(config.eloqua_user, config.eloqua_pass);
// const headers = {
//   Authorization: `Basic ${token}`,
//   "Content-Type": "application/json",
//   Accept: "application/json",
// };

// const axiosConfig = {
//   headers,
//   maxRedirects: 0,
//   validateStatus: (status: number) => status < 400,
// };

// export const AddFieldKeysONDB = async (cdoId: number): Promise<void> => {
//   try {
//     logger.info(`➡️  Starting Eloqua field sync for CDO ID: ${cdoId}`);

//     const url = `${config.eloqua_site}/assets/customObject/${cdoId}`;
//     const response = await axios.get(url, axiosConfig);
//     const cdo = response.data;

//     if (!cdo || !Array.isArray(cdo.fields) || cdo.fields.length === 0) {
//       throw new AppError("No fields found for the specified CDO", StatusCodes.NOT_FOUND);
//     }

//     const fields = cdo.fields.map((field: any) => ({
//       key: field.name,
//       eloquaFieldId: String(field.id),
//     }));

//     await EloquaFieldMappingSchema.updateOne(
//       { customDataObjectId: cdoId },
//       {
//         $set: { fields },
//       },
//       { upsert: true }
//     );

//     logger.info(`✅ Field mappings successfully saved for CDO "${cdo.name}" (ID: ${cdoId})`);
//   } catch (err: any) {
//     console.error("Failed to fetch CDO definition:", {
//       status: err.response?.status,
//       data: err.response?.data,
//     });
//     throw new AppError("Failed to sync Eloqua CDO fields", StatusCodes.INTERNAL_SERVER_ERROR);
//   }
// };

// const getCDOIdByName = async (cdoName: string): Promise<number | null> => {
//   try {
//     const response = await axios.get(`${config.eloqua_site}/assets/customObjects`, axiosConfig);
//     const cdoList = response.data?.elements;

//     if (!Array.isArray(cdoList) || cdoList.length === 0) {
//       console.log('No Custom Data Objects found.');
//       return null;
//     }

//     const matched = cdoList.find((cdo: any) => cdo.name === cdoName);
//     return matched ? Number(matched.id) : null;
//   } catch (err: any) {
//     console.error('Error fetching CDO list:', {
//       status: err.response?.status,
//       data: err.response?.data,
//     });
//     return null;
//   }
// };

// // 👉 Script runner
// (async () => {
//   try {
//     await connectDB();

//     const cdoName = process.env.ELOQUA_CDO_NAME;
//     const cdoId = await getCDOIdByName(cdoName as string);

//     await AddFieldKeysONDB(cdoId as number);

//     console.log(`✅ Fields synced for CDO "${cdoName}" (ID: ${cdoId}).`);
//   } catch (error) {
//     console.error('❌ Error during sync:', error);
//   } finally {
//     await mongoose.disconnect();
//   }
// })();
