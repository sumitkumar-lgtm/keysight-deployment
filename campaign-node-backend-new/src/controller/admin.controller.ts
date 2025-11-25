import { Request, Response } from 'express';
import { StatusCodes } from 'http-status-codes';
import * as adminService from '../services/admin.service';
import { asyncHandler } from "../utils/async-handler.utils";
import { fetchCampaignMetaDetailService } from '../services/admin.service';

export const addTeam = asyncHandler(async (req: Request, res: Response) => {
  const { teamName, campaignName } = req.body;
  const newTeam = await adminService.createTeam({ teamName, campaignName } as any);

  res.status(StatusCodes.CREATED).json({
    success: true,
    message: 'Team created successfully',
    data: newTeam,
  });
});

export const fetchTeams = asyncHandler(async (_req: Request, res: Response) => {
  const teams = await adminService.fetchAllTeams();

  res.status(StatusCodes.OK).json({
    success: true,
    message: 'Teams fetched successfully',
    data: teams,
  });
});

export const fetchCampaignMetaDetails = asyncHandler(async (_req: Request, res: Response) => {
  const metadata = await fetchCampaignMetaDetailService();
  res.status(StatusCodes.OK).json({
    success: true,
    data: metadata,
  });
});

export const updateCampaignMetaField = asyncHandler(async (req: Request, res: Response) => {
  const updates = req.body; // expecting array of { field, isInclude, isRequired }

  if (!Array.isArray(updates)) {
    return res.status(StatusCodes.BAD_REQUEST).json({
      success: false,
      message: "Invalid input format. Expected an array.",
    });
  }

  await adminService.updateCampaignMetaFieldService(updates);

  return res.status(StatusCodes.OK).json({
    success: true,
    message: "Fields updated successfully"
  });
});

