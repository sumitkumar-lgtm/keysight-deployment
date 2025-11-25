// services/team.service.ts
import { campaignMetaField as campaignMetaDetailsModel } from "../models/campaignMetadataValues.model";
import { StatusCodes } from 'http-status-codes';
import AppError from '../utils/appError.utils';
import { IAdmin, admin as adminModel } from '../models/admin.model';
import { IFieldUpdate } from "../interfaces/field.interface";

export const createTeam = async (data: IAdmin) => {
  // const existingTeam = await adminModel.findOne({ teamName: data.teamName });
  // if (existingTeam) {
  //   throw new AppError({
  //     httpCode: StatusCodes.CONFLICT,
  //     customErrorCode: 'TEAM_ALREADY_EXISTS',
  //     message: 'A team with this name already exists.',
  //   });
  // }

  const team = await adminModel.create(data);
  return {
    success: true,
    message: 'Team created successfully.',
    data: team,
  };
};

export const fetchAllTeams = async () => {
  const teams = await adminModel.find().sort({ createdAt: -1 });

  return {
    success: true,
    total: teams.length,
    data: teams,
  };
};

export const updateTeam = async (teamId: string, updateData: Partial<any>) => {
  const updatedTeam = await adminModel.findByIdAndUpdate(teamId, updateData, { new: true });

  if (!updatedTeam) {
    throw new AppError({
      httpCode: StatusCodes.NOT_FOUND,
      customErrorCode: 4041,
      message: 'Team not found.',
    });
  }

  return {
    success: true,
    message: 'Team updated successfully.',
    data: updatedTeam,
  };
};

export const deleteTeam = async (teamId: string) => {
  const deletedTeam = await adminModel.findByIdAndDelete(teamId);

  if (!deletedTeam) {
    throw new AppError({
      httpCode: StatusCodes.NOT_FOUND,
      customErrorCode: 4041,
      message: 'Team not found.',
    });
  }

  return {
    success: true,
    message: 'Team deleted successfully.',
  };
};

export const fetchCampaignMetaDetailService = async () => {
  return campaignMetaDetailsModel.find({}).select({campaignValues: 0, displayCampaignValues: 0}).lean();
};

export const updateCampaignMetaFieldService = async (updates: IFieldUpdate[]) => {
  const bulkOperations = updates.map(({ field, isInclude, isRequired }) => ({
    updateOne: {
      filter: { field },
      update: { $set: { isInclude, isRequired } },
    },
  }));

  return campaignMetaDetailsModel.bulkWrite(bulkOperations);
};