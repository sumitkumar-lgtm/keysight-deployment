import axios from 'axios';
import config from '../configs/config';
import { eloquaCdoDetails as eloquaCdoDetailsModel } from '../models/eloquaCdo.model';
import { getEloquaAxiosConfig } from '../utils/eloqua-auth.utils';
import { StatusCodes } from 'http-status-codes';
import AppError from '../utils/appError.utils';
import { logger } from '../shared/logger';
// import connectDB from '../configs/db.config';
import errorConstants from '../constants/error.constants';

export const addFieldKeysONDB = async (cdoId: number): Promise<void> => {
  try {
    logger.info(`Starting Eloqua field sync for CDO ID: ${cdoId}`);

    const url = `${config.eloqua_site}/assets/customObject/${cdoId}`;
    const response = await axios.get(url, getEloquaAxiosConfig(config.eloqua_user, config.eloqua_pass));
    const cdo = response.data;

    if (!cdo || !Array.isArray(cdo.fields) || cdo.fields.length === 0) {
      throw new AppError("No fields found for the specified CDO", StatusCodes.NOT_FOUND);
    }

    const fields = cdo.fields.map((field: any) => ({
      key: field.name,
      eloquaFieldId: String(field.id),
    }));

    await eloquaCdoDetailsModel.updateOne(
      { customDataObjectId: cdoId },
      {
        $set: { fields },
      },
      { upsert: true }
    );

    logger.info(`Field mappings successfully saved for CDO "${cdo.name}" (ID: ${cdoId})`);
  } catch (err: any) {
    logger.error("Failed to fetch CDO definition:", {
      status: err.response?.status,
      data: err.response?.data,
    });
    throw new AppError("Failed to sync Eloqua CDO fields", StatusCodes.INTERNAL_SERVER_ERROR);
  }
};

export const getCDOIdByName = async (cdoName: string) => {
  try {
    const response = await axios.get(`${config.eloqua_site}/assets/customObjects`, getEloquaAxiosConfig(config.eloqua_user, config.eloqua_pass));
    const cdoList = response.data?.elements;

    if (!Array.isArray(cdoList) || cdoList.length === 0) {
      logger.info('No Custom Data Objects found.');
      throw new AppError(errorConstants.NO_CDO_EXISTED)
    }

    const matched = cdoList.find((cdo: any) => cdo.name === cdoName);
    if(!matched) {
      throw new AppError(errorConstants.NO_CDO_EXISTED);
    };

    await addFieldKeysONDB(Number(matched.id));
  } catch (err: any) {
    logger.error('Error fetching CDO list:', {
      status: err.response?.status,
      data: err.response?.data,
    });
    throw new AppError({
      message: err.response.data,
      customErrorCode: 500,
      httpCode: StatusCodes.INTERNAL_SERVER_ERROR,
    });
  }
};

// (async () => {
//   await connectDB();
//   await AddFieldKeysONDB(199);
//   mongoose.disconnect(); // gracefully close the connection after the script
// })();
