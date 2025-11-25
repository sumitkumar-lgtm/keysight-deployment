import { Response, Request } from 'express';
import { campaignService } from '../services';
import { Campaign, ICampaign } from '../interfaces/campaign.interface';
import { AuthenticatedRequest } from '../interfaces/auth.interface';
import { IUser } from '../interfaces/user.interface';
import { asyncHandler } from '../utils/async-handler.utils';
import { StatusCodes } from 'http-status-codes';
import { insertMetadata } from '../cron/campaign-metadata-db';
import config from '../configs/config';
import { getCDOIdByName } from '../cron/insert-eloqua-cdo-db';
import { ICampaignRegionalTemplate } from '../models/campaignRegionalTemplate.model';
import AppError from '../utils/appError.utils';
import errorConstants from '../constants/error.constants';
import { campaign as campaignModel } from '../models/campaign.model';

export const createCampaign = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const campaignDetails = req.body;
  const user = req.user as IUser;
  const result: Record<string, string> = await campaignService.createCampaign(user, campaignDetails);

  res.status(StatusCodes.CREATED).json({
    message: 'New Campaign created Successfully.',
    success: true,
    result,
  });
});

export const updateCampaign = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const result: Campaign = await campaignService.updateCampaign(req);

  res.status(StatusCodes.OK).json({
    message: 'campaign updated Successfully.',
    success: true,
    result,
  });
});

// export const addTacticsToCampaign = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
//   // const campaignDetails = req.body;
//   // const user = req.user as IUser;
//   // await campaignService.addTactics(user, campaignDetails);
//   // res.status(StatusCodes.CREATED).json({
//   //   message: 'tactics added Successfully.',
//   //   success: true,
//   // });
// });

export const fetchCampaign = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const result = await campaignService.fetchCampaign(req);

  res.status(StatusCodes.OK).json({
    success: true,
    message: 'Campaigns fetched successfully.',
    result,
  });
});

export const fetchCampaignsByTemplateId = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const campaignTemplateId = req.query.campaignTemplateId as string;
  const result: Campaign[] = await campaignService.fetchCampaginsByTemplateId(campaignTemplateId);

  res
    .status(StatusCodes.OK)
    .json({ message: 'Campaigns fetched successfully for the provided campaignTemplateId.', success: true, result });
});

export const fetchReviewCampaign = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const result = await campaignService.fetchReviewCampaign(req);
  res.status(StatusCodes.OK).json({
    message: 'All Campaign fetched successfully.',
    success: true,
    result,
  });
});

export const reviewCampaign = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const user = req.user as IUser;
  await campaignService.reviewCampaign(req.body, user);
  res.status(StatusCodes.OK).json({
    message: 'Campaign sent for review',
    success: true,
  });
});

export const bulkCampaignReview = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  await campaignService.bulkCampaignReview(req);
  res.status(StatusCodes.OK).json({
    message: 'Bulk campaign review submitted',
    success: true,
  });
});

export const addAdditionalField = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  await campaignService.addAdditionalField(req);
  res.status(StatusCodes.OK).json({
    message: 'Added Additional Field to campaign',
    success: true,
  });
});

export const bulkAdditionalField = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const bulkCampaignAdditional = await campaignService.bulkAdditionalField(req);
  res.status(StatusCodes.OK).json({
    bulkCampaignAdditional,
    message: 'Added Bulk Additional Field to campaign',
    success: true,
  });
});

export const fetchCampaignDetails = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const result: Campaign = await campaignService.campaignDetails(req);

  res.status(StatusCodes.OK).json({ message: 'campaign fetch Successfully.', success: true, result });
});

export const fetchCampaignByFilter = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const result = await campaignService.fetchCampaignByFilter(req);

  res.status(StatusCodes.OK).json({
    message: 'Campaigns fetched successfully.',
    success: true,
    result,
  });
});

export const fetchManagerCampaignByFilter = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const result = await campaignService.fetchManagerCampaignByFilter(req);

  res.status(StatusCodes.OK).json({
    message: 'Campaigns fetched successfully.',
    success: true,
    result,
  });
});

export const fetchAdminCampaignByFilter = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const result = await campaignService.fetchAdminCampaignByFilter(req);

  res.status(StatusCodes.OK).json({
    message: 'Campaigns fetched successfully.',
    success: true,
    result,
  });
});

export const removeCampaign = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const user = req.user as IUser;
  const campaignId = req.query.campaignId;
  const campaignPayload = {
    ...(['admin', 'manager'].includes(user.role)
      ? {} : { userId: user._id }),
    _id: campaignId
  };

  const campaignDetail = (await campaignModel.findOne(campaignPayload)) as ICampaign;
  if (!campaignDetail) {
    throw new AppError(errorConstants.CAMPAIGN_NOT_EXISTS_REQUEST);
  }
  await campaignService.removeCampaign(campaignId as string);

  res.status(StatusCodes.OK).json({ message: 'campaign removed Successfully.', success: true });
});

// export const generateCampaignName = asyncHandler(
//   async (req: Request, res: Response) => {
//     const { fiscalYear, primaryCampaign, region } = req.body;
//     const name = await campaignService.generateCampaignName(
//       fiscalYear,
//       primaryCampaign,
//       region,
//     );
//     res.status(StatusCodes.OK).json({ campaignName: name, success: true });
//   },
// );

export const addCampaignField = asyncHandler(async (req: Request, res: Response) => {
  const campaignFields = req.query.campaignFields as string[];
  const campaignTeam = req.query.campaignTeam as string;
  await campaignService.updateCampaignList(campaignFields, campaignTeam);
  res.status(StatusCodes.OK).json({ message: 'field Updated successfully', success: true });
});

export const fetchCampaignFieldByAdmin = asyncHandler(async (_req: Request, res: Response) => {
  const campaignFields = await campaignService.fetchCampaignFieldByAdmin();
  res.status(StatusCodes.OK).json({ campaignFields, success: true });
});

export const fetchCampaignField = asyncHandler(async (req: Request, res: Response) => {
  const teamDetail = req.query.teamDetail as string;
  const campaignFields = await campaignService.fetchCampaignField(teamDetail);
  res.status(StatusCodes.OK).json({ campaignFields, success: true });
});

export const getCampaignFieldKey = async (req: AuthenticatedRequest, res: Response) => {
  const campaignField: any = await campaignService.getCampaignFieldKey(req);
  res.status(StatusCodes.OK).json({ campaignField, success: true });
};

export const exportCampaignCSV = asyncHandler(async (req: AuthenticatedRequest, res: Response): Promise<void> => {
  await campaignService.exportCampaignsToCSV(req, res);
});

export const exportManagerCampaignCSV = asyncHandler(async (req: AuthenticatedRequest, res: Response): Promise<void> => {
  await campaignService.exportManagerCampaignCSV(req, res);
});

export const exportAdminCampaignCSV = asyncHandler(async (req: AuthenticatedRequest, res: Response): Promise<void> => {
  await campaignService.exportAdminCampaignCSV(req, res);
});

export const insertCampaignfields = asyncHandler(async (_req: Request, res: Response): Promise<void> => {
  await insertMetadata();
  res.status(StatusCodes.OK).json({ success: true, message: 'field has been updated successfully' });
});

export const fetchCampaignFieldValues = asyncHandler(async (req: Request, res: Response) => {
  const { fieldName } = req.query;
  const result: any = await campaignService.fetchCampaignFieldValues(fieldName as string);
  res.status(StatusCodes.OK).json({
    success: true,
    message: "Campaign field fetched successfully",
    data: result.data || result,
    description: result.description,
    displayCampaignMetaDetails: result.displayCampaignMetaDetails
  });
});

export const addKeyToField = asyncHandler(async (req: Request, res: Response) => {
  const result = await campaignService.addKeyToField(req);
  res.status(StatusCodes.CREATED).json({
    success: true,
    message: `Campaign field  key created successfully.`,
    data: result
  });
});

export const updateKeyInField = asyncHandler(async (req: Request, res: Response) => {
  const result = await campaignService.updateValueInField(req);
  res.status(StatusCodes.OK).json({
    success: true,
    message: `Campaign field key updated successfully`,
    data: result,
  });
});

export const updateFieldDescription = asyncHandler(async (req: Request, res: Response) => {
  const result = await campaignService.updateFieldDescription(req);
  res.status(StatusCodes.OK).json({
    success: true,
    message: `Campaign field description updated successfully`,
    data: result,
  });
});

export const deleteKeyInField = asyncHandler(async (req: Request, res: Response) => {
  const result = await campaignService.deleteKeyInField(req);

  res.status(StatusCodes.OK).json({
    success: true,
    message: `Campaign field key deleted successfully`,
    data: result,
  });
});

// export const addTacticCanvas = asyncHandler(async (req: Request, res: Response) => {
//   const result = await campaignService.addTacticCanvas(req);

//   res.status(StatusCodes.OK).json({
//     success: true,
//     message: `added canvas successfully`,
//     data: result,
//   });
// });

// export const updateTacticCanvas = asyncHandler(async (req: Request, res: Response) => {
//   const result = await campaignService.updateTacticCanvas(req);

//   res.status(StatusCodes.OK).json({
//     success: true,
//     message: `update canvas successfully`,
//     data: result,
//   });
// });

// export const deleteTacticCanvas = asyncHandler(async (req: Request, res: Response) => {
//   await campaignService.deleteTacticCanvas(req);

//   res.status(StatusCodes.OK).json({
//     success: true, 
//     message: `delete canvas successfully`,
//   });
// });

export const runCdoScript = asyncHandler(async (_req: AuthenticatedRequest, res: Response) => {
  await getCDOIdByName(config.eloqua_cdo_name);
  res.status(200).send({ success: true, message: "cdo's details added successfully" });
});

export const generateDescriptor = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const generateDescriptor: string = await campaignService.generateAiDescriptor(req);
  res.status(200).send({ success: true, message: "descriptor Generated Successfully", result: { generateDescriptor } });
});

export const editCampaignOnParentProgram = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const campaignDetails = req.body;
  const user = req.user as IUser;
  await campaignService.editCampaignOnParentProgram(user, campaignDetails);

  res.status(StatusCodes.OK).json({
    message: 'Campaign Edited Successfully.',
    success: true,
  });
});

export const addCampaignTemplate = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  await campaignService.addCampaignTemplate(req);

  res.status(StatusCodes.CREATED).json({
    message: 'Campaign Template Added Successfully.',
    success: true,
  });
});

export const fetchCampaignTemplate = asyncHandler(async (_req: AuthenticatedRequest, res: Response) => {
  const result: ICampaignRegionalTemplate[] = await campaignService.fetchCampaignTemplate();

  res.status(StatusCodes.CREATED).json({
    message: 'Campaign Template Added Successfully.',
    success: true,
    result
  });
});

export const updateCampaignTemplate = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  await campaignService.updateCampaignTemplate(req);

  res.status(StatusCodes.CREATED).json({
    message: 'Campaign Template Updated Successfully.',
    success: true,
  });
});

export const removeCampaignRegionalTemplate = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  await campaignService.removeCampaignRegionalTemplate(req);

  res.status(StatusCodes.CREATED).json({
    message: 'Campaign Template deleted Successfully.',
    success: true
  });
});

export const syncEloquaCampaign = asyncHandler(async (_req: AuthenticatedRequest, res: Response) => {
  await campaignService.syncEloquaCampaign();

  res.status(200).send({ success: true, message: "sync campaign successfully" })
});

export const fetchParentProgramTactics = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const result: string[] = await campaignService.fetchParentProgramTactics(req);

  res.status(200).send({ success: true, message: "fetch tactics for particular parentProgram", result })
});

export const fetchDuplicateCampaign = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const result: ICampaign[] = await campaignService.fetchDuplicateCampaign(req);

  res.status(200).send({ success: true, message: "fetch duplicate campaign", result })
});