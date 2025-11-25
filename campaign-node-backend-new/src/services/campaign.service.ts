import AppError from '../utils/appError.utils';
import { Campaign, CampaignInputDTO, ICampaign } from '../interfaces/campaign.interface';
// import fs from 'fs';
// import path from 'path';
import { Response } from 'express';
import { format } from 'date-fns';
// import { Parser } from 'json2csv';
import { sandboxEnvs } from '../constants/campaign.constant';
import { campaign as campaignModel } from '../models/campaign.model';
import { campaigField as campaignFieldModel } from '../models/campaignField.model';
import { IUser } from '../interfaces/user.interface';
import { getEloquaAxiosConfig } from '../utils/eloqua-auth.utils';
import axios, { AxiosResponse } from 'axios';
import { AuthenticatedRequest } from '../interfaces/auth.interface';
import config from '../configs/config';
import { logger } from '../shared/logger';
import error from '../constants/error.constants';
import { User as userModel } from '../models/user.model';
import { canvas as canvasModel } from '../models/canvas.model';
import { admin as adminModel } from '../models/admin.model';
import {
  campaignTemplate as campaignTemplateModel,
  ICampaignRegionalTemplate,
} from '../models/campaignRegionalTemplate.model';
import { campaignMapperList, fieldMetaDataMapper } from '../constants/campaign-mapper';
import { campaignRegionalTemplates } from '../constants/campaign.constant';
import {
  campaignMetaField as campaignMetaDetailsModel,
  campaignMetaField,
} from '../models/campaignMetadataValues.model';
import { StatusCodes } from 'http-status-codes';
import errorConstants from '../constants/error.constants';
import { campaignHelper, eloquaCdoHelper } from '../helpers';
import { ICampaignMetaField } from '../interfaces/field.interface';
import { getOrCreateCampaignFolder } from '../eloqua/create-eloqua-campaign';
import ExcelJS from "exceljs";
import { v4 as uuidv4 } from 'uuid';
import { mailerService } from './index';
import { campaignTacticSubtypeExist, formatDescriptor } from '../helpers/campaign.helper';

import { eloquaResposeMessage } from '../utils/eloqua.error.utils';
import { emailQueue } from '../queues/email.queue';
import pLimit from "p-limit";

export const createCampaign = async (user: IUser, newCampaign: CampaignInputDTO): Promise<{ draftId: string }> => {
  const campaignTemplateDetails: Record<string, any> = campaignTemplateMap(newCampaign, user);
  const timestamp: string = Date.now().toString(36).slice(-4); // time component
  const rand: string = Math.random().toString(36).slice(2, 4); // 2-char random component

  const draftId: string = `draft_${timestamp.toUpperCase()}${rand.toUpperCase()}`;

  for (const tacticInfo of newCampaign.tacticsInfo) {
    const campaignDetails: any = await campaignMetaDetailsModel
      .findOne({
        field: 'Tactic Subtype',
        [`campaignValues.${tacticInfo.tacticSubType}`]: { $exists: true },
      })
      .select({ [`campaignValues.${tacticInfo.tacticSubType}`]: 1 });

    for (let touch = 0; touch < tacticInfo.numberOfTouches; touch++) {
      const campaignCreatePromises: Promise<any>[] = [];
      for (const location of tacticInfo.location) {
        // const fiscalYear: string = getFiscalYear(tacticInfo.tacticSubType.split('-')[0], campaignTemplateDetails);
        const campaignInfo: Record<string, string> = await campaignHelper.generateCampaignName({
          ...newCampaign,
          tacticSubType: tacticInfo.tacticSubType,
          region: location.region,
          country: location.country,
        });
        const campaignNames = `${campaignInfo.campaignName}_T`;
        const canvases = campaignDetails?.campaignValues[tacticInfo.tacticSubType]?.canvases || [];
        for (const canvas of canvases) {
          // let nameIndex = 1;
          const count = canvas.count || 1;
          for (let i = 1; i <= count; i++) {
            campaignCreatePromises.push(
              campaignModel.create({
                ...campaignTemplateDetails,
                tactic: tacticInfo.tacticSubType.split('-')[0].trim(),
                tacticSubType: tacticInfo.tacticSubType,
                emailGroup: tacticInfo.tacticSubType.split('-')[0].trim() === 'Eloqua Email' ? tacticInfo.emailGroup : canvas.emailGroup,
                numberOfTouches: tacticInfo.numberOfTouches,
                location: {
                  region: location.region,
                  country: location.country,
                },
                isTranslationRequired: location.isTranslationRequired,
                touchIndex: touch,
                ...(location.isTranslationRequired ? { languageUsed: location.languageUsed } : {}),
                campaignName: `${campaignNames}${touch + 1}`,
                campaignPreview: `${campaignNames}${touch + 1}`,
                ...(tacticInfo.tacticSubType.split('-')[0].trim() !== 'Eloqua Email' ? { canvasType: count > 1 ? `Email Invite ${i}` : canvas.type } : { canvasType: 'Blank Canvas' }),
                parentProgram: campaignInfo.parentProgram,
                draftId,
              }),
            );
            // nameIndex++;
          }
        }
      }
      const createdCampaigns = await Promise.all(campaignCreatePromises);
      const campaignIds = createdCampaigns.map((c) => c._id.toString());
      const canvasDetails = await canvasModel.create({
        campaignIds,
        count: campaignIds.length,
        tacticSubType: tacticInfo.tacticSubType,
        draftId,
        touchIndex: touch
      });
      await campaignModel.updateMany({ _id: { $in: campaignIds } }, { canvasId: canvasDetails._id });
    }
  }
  // await Promise.all(campaignCreatePromises);
  return { draftId };
};

export const updateCampaign = async (req: AuthenticatedRequest) => {
  const newCampaign = req.body;
  const user = req.user as IUser;
  let isCampaignExists: Campaign = await campaignModel.findOne({ _id: newCampaign?._id })
    .populate('userId')
    .select({
      // fiscalYear: 0,
      __v: 0,
      createdAt: 0,
      updatedAt: 0,
    })
    .lean<ICampaign>();

  if (!isCampaignExists) {
    throw new AppError(error.CAMPAIGN_NOT_EXISTS);
  }

  if (isCampaignExists.status === 'accepted') {
    throw new AppError(error.CAMPAIGN_ALREADY_APPROVED);
  };

  if (isCampaignExists.status === 'rejected') {
    throw new AppError(error.CAMPAIGN_ALREADY_REJECTED);
  };

  if (isCampaignExists.status !== 'in-review') {
    throw new AppError(error.CAMPAIGN_NOT_REVIEWED);
  };

  isCampaignExists = {
    ...isCampaignExists,
    ...(req.body.emailSpecialist && { emailSpecialist: req.body.emailSpecialist }),
    ...(req.body.webinarSpecialist && { webinarSpecialist: req.body.webinarSpecialist }),
    ...(req.body.plannedStartDate && { plannedStartDate: req.body.plannedStartDate }),
    ...(req.body.campaignEndDate && { campaignEndDate: req.body.campaignEndDate }),
  };

  let campaignDetails: any;
  let templateData: any;
  if ((isCampaignExists?.tactic === "Eloqua Email" || isCampaignExists?.canvasType !== "Blank Canvas") && newCampaign.status === 'accepted') {
    templateData = await campaignTemplateModel.findOne({ region: isCampaignExists?.location?.region, numberOfTouches: 1 }).lean();
    if (!templateData) {
      throw new AppError(error.CAMPAIGN_TEMPLATE_NOT_EXISTS)
    };
  }

  const campaignStatus = newCampaign.status === 'accepted' || newCampaign.status === 'rejected';

  if (campaignStatus) {
    campaignDetails = await createEloquaCampaign(isCampaignExists, user.email, templateData?.campaignId, newCampaign);
  }
  const updateQuery = {
    ...newCampaign,
    reviewBy: user.email,
    ...(newCampaign?.campaignEndDate ? { campaignEndDate: newCampaign?.campaignEndDate } : {}),
    ...(newCampaign?.status === 'accepted' ? { campaignEloquaId: campaignDetails.eloquaResponse.id, eloquaFolderId: campaignDetails.parentProgramId } : {}),
    ...(templateData?.tactic === "Eloqua Email" ? { sourceTemplateId: templateData?.campaignId } : {})
  };

  const campaign = await campaignModel.findByIdAndUpdate(
    isCampaignExists?._id,
    {
      $set: updateQuery,
    },
    { new: true },
  );

  if (newCampaign?.status === 'accepted') {
    await campaignModel.updateMany(
      { draftId: isCampaignExists?.draftId, tacticSubType: isCampaignExists?.tacticSubType },
      { $set: { allowParentEdit: false } },
    );
  }

  await mailerService.sendCampaignStatusMail({ ...isCampaignExists, status: newCampaign.status }, user);
  return campaign;
};

// export const addTactics = async (_user: IUser, _campaign: Record<string, string>) => {
//   // const campaignDetails = (await campaignModel.findOne({ _id: campaign.camapaignId }).select({
//   //   _id: 0,
//   //   __v: 0,
//   //   createdAt: 0,
//   //   updatedAt: 0,
//   // })) as any;
//   // if (!campaignDetails) {
//   //   throw new AppError(error.CAMPAIGN_NOT_EXISTS);
//   // };
//   // const campaignTemplateDetails: Record<string, any> = campaignTemplateMap(campaignDetails, user);
//   // campaignTemplateDetails.location = campaignDetails.location;
//   // const campaignCreatePromises: Promise<any>[] = [];
//   // for (const subType of campaign.tacticSubType) {
//   //   const campaignName: string = generateCampaignName({ ...campaignDetails, subType });
//   //   // Schedule DB insert
//   //   campaignCreatePromises.push(
//   //     campaignModel.create({
//   //       ...campaignTemplateDetails,
//   //       tactic: subType.split('-')[0],
//   //       tacticSubType: subType,
//   //       campaignName,
//   //       status: 'in-review',
//   //     }),
//   //   );
//   //   const reviewerDetails: IUser[] = await userModel.find({
//   //     $or: [{ tactic: { $in: subType } }, { role: 'admin' }],
//   //   });
//   //   await sendCampaignApprovalMail(reviewerDetails, campaignName, user);
//   // }
//   // // Wait for all campaigns to be created in parallel
//   // await Promise.all(campaignCreatePromises);
// };

export const fetchCampaign = async (req: AuthenticatedRequest) => {
  const options = {
    page: parseInt(req.query.page as string),
    limit: parseInt(req.query.limit as string) || 20,
    sort: { createdAt: -1 }, // Sorting by creation date,
  };

  const result = await campaignModel.paginate({ status: req.query.status }, options);

  return {
    data: result.docs,
    totalItems: result.totalDocs,
    currentPage: result.page,
    totalPages: result.totalPages,
  };
};

export const fetchCampaginsByTemplateId = async (campaignTemplateId: string) => {
  return campaignModel.find({ campaignTemplateId });
};

// export const fetchReviewCampaign = async (req: AuthenticatedRequest) => {
//   const campaignQuery = req.query;

//   const query = { draftId: campaignQuery.draftId, status: 'draft' };

//   const campaignDetails: ICampaign[] = await campaignModel.find(query).lean();
//   const campaigns: any = {};

//   campaignDetails.forEach(({ tactic, parentProgram, ...rest }: ICampaign) => {
//     if (!campaigns[parentProgram]) {
//       campaigns[parentProgram] = {};
//     }
//     if (!campaigns[parentProgram][tactic]) {
//       campaigns[parentProgram][tactic] = [];
//     }

//     campaigns[parentProgram][tactic].push(rest);
//   });

//   return campaigns;
// };

export const fetchReviewCampaign = async (req: AuthenticatedRequest) => {
  const { draftId, tacticSubType } = req.query;
  const user = req.user as IUser;
  const query = {
    draftId,
    ...(tacticSubType && { tacticSubType }),
    status: { $nin: ['accepted'] },
    ...(['admin', 'manager'].includes(user.role)
      ? {} : { userId: user._id }),
  };

  const campaignDetails: ICampaign[] = await campaignModel.find(query).lean();
  if (!campaignDetails.length) {
    throw new AppError(error.CAMPAIGN_NOT_EXISTS_REQUEST);
  }
  const campaigns: any = {};
  const sortOrder = ['Blank Canvas', 'Email Invite Canvas', 'Follow-up Email Canvas'];

  const getTacticNumber = (campaignName: string) => {
    const match = campaignName.match(/_T(\d+)/);
    return match ? parseInt(match[1], 10) : 0;
  };

  campaignDetails.forEach(({ tacticSubType, parentProgram, ...rest }: ICampaign) => {
    if (!campaigns[parentProgram]) campaigns[parentProgram] = {};
    if (!campaigns[parentProgram][tacticSubType]) campaigns[parentProgram][tacticSubType] = [];
    campaigns[parentProgram][tacticSubType].push({ tacticSubType, parentProgram, ...rest });
  });

  // Sort each tactic's array & then flatten per tactic
  Object.keys(campaigns).forEach((parentProgram) => {
    Object.keys(campaigns[parentProgram]).forEach((tactic) => {
      const items = campaigns[parentProgram][tactic];

      // group by tactic number
      const tacticGroups: Record<number, ICampaign[]> = {};
      items.forEach((item: any) => {
        const tNum = getTacticNumber(item.campaignName);
        if (!tacticGroups[tNum]) tacticGroups[tNum] = [];
        tacticGroups[tNum].push(item);
      });

      // sort each tactic group internally
      Object.keys(tacticGroups).forEach((tNumStr) => {
        tacticGroups[+tNumStr].sort((a, b) => {
          const orderA = sortOrder.indexOf(a.canvasType as string);
          const orderB = sortOrder.indexOf(b.canvasType as string);
          if (orderA !== orderB) return orderA - orderB;
          return a.campaignName.localeCompare(b.campaignName);
        });
      });

      // flatten groups back based on tactic number order
      const tacticNums = Object.keys(tacticGroups)
        .map(Number)
        .sort((a, b) => a - b);
      campaigns[parentProgram][tactic] = tacticNums.flatMap((num) => tacticGroups[num]);
    });
  });

  return campaigns;
};

export const reviewCampaign = async (campaignRequest: any, user: IUser) => {
  const { campaign } = campaignRequest;
  const campaignPayload = {
    ...(['admin', 'manager'].includes(user.role)
      ? {} : { userId: user._id }),
    _id: campaign._id
  };

  const campaignDetails = await campaignModel.findOne(campaignPayload);
  if (!campaignDetails) throw new AppError(error.CAMPAIGN_NOT_EXISTS);

  const reviewerDetails: IUser[] = await userModel.find({
    isDeleted: false,
    isAccepted: true,
    $or: [{
      role: 'manager',
      regionalTacticsDetails: {
        $elemMatch: {
          tactic: campaign.tacticSubType,
          region: campaign.location.region // optional if you want region-specific filtering
        }
      }
    }, { role: 'admin' }],
  });

  const reviewerIds = reviewerDetails.map((user) => user._id);

  // let updatedCampaignName: string = campaignDetails.campaignName;
  await campaignModel.findByIdAndUpdate(campaignDetails._id, {
    $set: { status: 'in-review', assignedReviewers: reviewerIds },
  });
  // await sendCampaignApprovalMail(reviewerDetails, updatedCampaignName, user);
};

export const bulkCampaignReview = async (req: AuthenticatedRequest) => {
  const user = req.user as IUser;
  const { draftId, tacticSubtype } = req.query;
  const campaignPayloads = {
    draftId,
    ...(['admin', 'manager'].includes(user.role)
      ? {} : { userId: user._id }),
    isAdditionalFieldAdded: true,
    status: { $nin: ['accepted'] },
    ...(tacticSubtype ? { tacticSubtype } : {})
  };

  const campaigns: ICampaign[] = await campaignModel.find(campaignPayloads);
  if(!campaigns.length) {
    throw new AppError(errorConstants.CAMPAIGN_NOT_EXISTS_REQUEST);
  }

  await Promise.all(
    campaigns.map(async (campaign: any) => {
      const reviewers = await campaignHelper.getReviewerIds(campaign);
      await campaignModel.findByIdAndUpdate(campaign._id, {
        $set: {
          status: 'in-review',
          assignedReviewers: reviewers.map((u) => u._id),
        },
      });
    }),
  );
  await mailerService.campaignSubmittedRequestMail(user, campaigns);

  const reviewerDetails = await campaignHelper.getReviewerIds(campaigns);
  // Exclude admins who are either muted OR deleted
  const excludedAdmins = await userModel.find(
    {
      isDeleted: false,
      isAccepted: true,
      role: 'admin',
      $or: [
        { muteNotification: true },
        { isDeleted: true }
      ],
    },
    { email: 1, _id: 0 }
  );

  const reviewerCampaignMail: { email: string; campaignDetails: ICampaign[] }[] = [];

  reviewerDetails
    .filter((reviewer: IUser) => !excludedAdmins.some((blocked) => blocked.email === reviewer.email))
    .forEach((reviewer: IUser) => {
      // For admin, use all unique tactics; for managers, use their assigned tactics
      const tacticsToUse =
        reviewer.role === 'admin'
          ? Array.from(new Set(campaigns.map(c => c.tacticSubType)))
          : reviewer.regionalTacticsDetails?.flatMap(d => d.tactic) || [];

      tacticsToUse.forEach((tactic) => {
        const campaignsForTactic = campaigns.filter((campaign) => {
          if (reviewer.role === 'admin') return campaign.tacticSubType === tactic;

          // For managers: check both tactic and region
          return reviewer.regionalTacticsDetails?.some((detail) => {
            const tacticMatch = (detail.tactic as string[])?.includes(campaign.tacticSubType);
            const regionMatch = detail.region === campaign.location.region;
            return tacticMatch && regionMatch;
          });
        });

        if (campaignsForTactic.length > 0) {
          reviewerCampaignMail.push({
            email: reviewer.email,
            campaignDetails: campaignsForTactic,
          });
        }
      });
    });

  // Send mails
  await Promise.all(
    reviewerCampaignMail
      .filter((reviewer) => reviewer.email !== user.email)
      .map((reviewer) =>
        mailerService.sendCampaignApprovalMail(reviewer, user, false)
      )
  );

};


export const addAdditionalField = async (req: AuthenticatedRequest) => {
  const campaignInfo = req.body;
  const user = req.user as IUser;
  const isReview = req.query.isReview || false;
  const campaignPayload = {
    ...(['admin', 'manager'].includes(user.role)
      ? {} : { userId: user._id }),
    _id: req.params.campaignId
  };

  const campaignDetail = await campaignModel.findOne(campaignPayload);
  const duplicateCampaignName = await campaignModel.findOne({ campaignName: campaignDetail?.campaignName, _id: { $ne: req.params.campaignId }, });
  if (!campaignDetail) {
    throw new AppError(error.CAMPAIGN_NOT_EXISTS_REQUEST);
  }

  const fiscalYear = campaignHelper.getFiscalYear(campaignDetail.tacticSubType, campaignInfo);
  const campaign = campaignInfo.campaignName.split('_');
  campaign.splice(0, 1);
  const campaignName = `${fiscalYear}_${campaign.join('_')}`;
  await campaignModel.findByIdAndUpdate(campaignDetail._id, {
    $set: {
      ...campaignInfo,
      campaignName,
      fiscalYear,
      isAdditionalFieldAdded: true,
      isDuplicateCampaignName: !!duplicateCampaignName
    },
  });


  if (isReview) {
    const reviewerDetails: IUser[] = await userModel.find({
      $or: [{
        role: 'manager',
        regionalTacticsDetails: {
          $elemMatch: {
            tactic: campaignDetail.tacticSubType,
            ...(campaignDetail.location.region ? { region: campaignDetail.location.region } : {}),
          },
        }
      }, { role: 'admin' }],
      muteNotification: false,
      isDeleted: false,
      isAccepted: true,
    });
    const reviewerIds = reviewerDetails.map((user) => user._id);

    const campaignReviewed = await campaignModel.findByIdAndUpdate(campaignDetail._id, {
      $set: {
        status: 'in-review',
        assignedReviewers: reviewerIds,
      },
    }, { new: true });

    await mailerService.campaignSubmittedRequestMail(user, [campaignReviewed]);
    const reviewerCampaignMail = reviewerDetails.map((reviewer: IUser) => {
      let campaignDetails: any = {};

      if (reviewer.role === "admin") {
        campaignDetails = campaignReviewed;
      } else if (reviewer.regionalTacticsDetails?.some(detail =>
        (detail.tactic as string[])?.includes(campaignReviewed?.tacticSubType as string) &&
        detail.region === campaignReviewed?.location.region
      )) {
        campaignDetails = campaignReviewed;
      }

      return { email: reviewer.email, campaignDetails };
    });

    // --- Send mails to reviewers ---
    await Promise.all(
      reviewerCampaignMail
        .filter((reviewer) => reviewer.email !== user.email)
        .map((reviewer) => mailerService.sendCampaignApprovalMail(reviewer, user, true)) // true pass to convert object into array
    );
  }
};


// export const bulkAdditionalField = async (req: AuthenticatedRequest) => {
//   const campaignsInfo = req.body.campaignsInfo;
//   const campaignIds = campaignsInfo.map((c: any) => c._id);
//   const campaignDetails = await campaignModel.find({ _id: { $in: campaignIds } });
//   const campaignMap = new Map(campaignDetails.map((c: any) => [String(c._id), c]));

//   const bulkOps: any[] = [];

//   for (const campaignInfo of campaignsInfo) {
//     const campaignDetail = campaignMap.get(campaignInfo._id);
//     if (!campaignDetail) continue;

//     const duplicateCampaignName = await campaignModel.findOne({
//       campaignName: campaignInfo?.campaignName,
//       _id: { $ne: campaignInfo._id },
//     });

//     const fiscalYear = campaignHelper.getFiscalYear(campaignDetail.tacticSubType, campaignInfo);

//     const campaignParts = campaignInfo.campaignName.split("_");
//     campaignParts.splice(0, 1);
//     const campaignName = `${fiscalYear}_${campaignParts.join("_")}`;

//     bulkOps.push({
//       updateOne: {
//         filter: { _id: campaignInfo._id },
//         update: {
//           $set: {
//             ...campaignInfo,
//             campaignName,
//             isAdditionalFieldAdded: true,
//             fiscalYear,
//             isDuplicateCampaignName: !!duplicateCampaignName,
//           },
//         },
//       },
//     });
//   }

//   if (bulkOps.length > 0) {
//     await campaignModel.bulkWrite(bulkOps);
//   }
// };

export const bulkAdditionalField = async (req: AuthenticatedRequest) => {
  const user = req.user as IUser;
  const campaignsInfo = req.body.campaignsInfo;
  const campaignIds = campaignsInfo.map((c: any) => c._id);
  const payload = {
        ...(['admin', 'manager'].includes(user.role)
      ? {} : { userId: user._id }),
   _id: { $in: campaignIds }
  }
  const campaignDetails = await campaignModel.find(payload);
  if(!campaignDetails.length) {
    throw new AppError(errorConstants.CAMPAIGN_NOT_EXISTS_REQUEST);
  }
  
  const campaignMap = new Map(campaignDetails.map((c: any) => [String(c._id), c]));

  const finalNames: Record<string, string> = {};
  for (const campaignInfo of campaignsInfo) {
    const campaignDetail = campaignMap.get(campaignInfo._id);
    if (!campaignDetail) continue;

    const fiscalYear = campaignHelper.getFiscalYear(campaignDetail.tacticSubType, campaignInfo);

    const campaignParts = campaignInfo.campaignName.split("_");
    campaignParts.splice(0, 1);
    const newName = `${fiscalYear}_${campaignParts.join("_")}`;

    finalNames[campaignInfo._id] = newName;
  }

  const nameCount: Record<string, number> = {};
  Object.values(finalNames).forEach((name) => {
    nameCount[name] = (nameCount[name] || 0) + 1;
  });

  const existingWithSameNames = await campaignModel.find({
    campaignName: { $in: Object.values(finalNames) },
    _id: { $nin: campaignIds },
  });
  const existingNameSet = new Set(existingWithSameNames.map((c: any) => c.campaignName));

  const bulkOps: any[] = [];
  for (const campaignInfo of campaignsInfo) {
    const campaignDetail = campaignMap.get(campaignInfo._id);
    if (!campaignDetail) continue;

    const campaignName = finalNames[campaignInfo._id];
    const fiscalYear = campaignHelper.getFiscalYear(campaignDetail.tacticSubType, campaignInfo);

    const isDuplicate =
      existingNameSet.has(campaignName) || nameCount[campaignName] > 1;

    bulkOps.push({
      updateOne: {
        filter: { _id: campaignInfo._id },
        update: {
          $set: {
            ...campaignInfo,
            campaignName,
            isAdditionalFieldAdded: true,
            fiscalYear,
            isDuplicateCampaignName: isDuplicate,
          },
        },
      },
    });
  }

  if (bulkOps.length > 0) {
    await campaignModel.bulkWrite(bulkOps);
  }
};


export const campaignDetails = async (req: AuthenticatedRequest) => {
  const user = req.user as IUser;
  const campaignId = req.query.campaignId as string;
  const payload = {
    ...(['admin', 'manager'].includes(user.role)
      ? {} : { userId: user._id }),
    _id: campaignId
  };
  
  return campaignModel.findOne(payload);
};

export const fetchCampaignByFilter = async (req: AuthenticatedRequest): Promise<any> => {
  const { campaignId, page, searchQuery } = req.query;
  const { _id: userId } = req.user as IUser;
  const statusQuery = req.query.status ? { status: req.query.status } : {};

  const { filter } = campaignHelper.filterAndQueryParser(req, statusQuery, userId);
  const limit = Number(req.query.limit) || 20;
  const skip = (Number(page) - 1) * limit;
  if (campaignId) {
    const campaign = await campaignModel.findById({ _id: campaignId }).lean();
    return campaign || null;
  }
  const { groupStage, projectData } = campaignHelper.aggregationPipeline(filter);

  // Aggregation with paging
  const result = await campaignModel.aggregate([
    { $match: filter },
    ...campaignHelper.searchQueryPipeline(searchQuery as string),
    { $group: groupStage },
    { $sort: { createdAt: -1 } },
    { $project: projectData },
    {
      $facet: {
        data: [{ $skip: skip }, { $limit: Number(limit) }],
        count: [{ $count: 'totalDocs' }],
      },
    },
  ]);

  const totalDocs = result[0]?.count[0]?.totalDocs || 0;
  const totalPages = Math.ceil(totalDocs / Number(limit)) || 1;
  return {
    campaignResult: result[0]?.data || [],
    totalDocs,
    totalPages,
    limit: Number(limit),
    page: Number(page),
  };
};

export const fetchManagerCampaignByFilter = async (req: AuthenticatedRequest): Promise<any> => {
  const { page, campaignId, searchQuery } = req.query;
  const { _id: userId } = req.user as IUser;
  const statusQuery = req.query.status ? { status: req.query.status } : {};
  let statusFilter: Record<string, any> = {};
  const query = {
    $or: [
      { userId },
      { assignedReviewers: { $in: [userId] } }
    ]
  };
  if (statusQuery.status === 'draft') {
    statusFilter = {
      status: 'draft',
      userId,
    };
  } else if (statusQuery.status === 'in-review') {
    statusFilter = {
      status: 'in-review',
      ...query
    };
  } else if (statusQuery.status === 'accepted' || statusQuery.status === 'rejected') {
    statusFilter = {
      status: statusQuery.status,
      // reviewBy: req.user?.email,
      ...query
    };
  } else {
    statusFilter = {
      $or: [
        { status: 'in-review', ...query },
        { status: 'accepted', ...query },
        { status: 'rejected', ...query },
        { status: 'draft', userId },
      ],
    };
  }
  const { filter } = campaignHelper.filterAndQueryParser(req, statusFilter, '');
  const limit = Number(req.query.limit) || 20;
  const skip = (Number(page) - 1) * limit;
  if (campaignId) {
    const campaign = await campaignModel.findById({ _id: campaignId }).lean();
    return campaign || null;
  }

  const { groupStage, projectData } = campaignHelper.aggregationPipeline(filter);
  // Aggregation with paging
  const result = await campaignModel.aggregate([
    { $match: filter },
    ...campaignHelper.searchQueryPipeline(searchQuery as string),
    { $group: groupStage },
    { $sort: { createdAt: -1 } },
    { $project: projectData },
    {
      $facet: {
        data: [{ $skip: skip }, { $limit: Number(limit) }],
        count: [{ $count: 'totalDocs' }],
      },
    },
  ]);

  const totalDocs = result[0]?.count[0]?.totalDocs || 0;
  const totalPages = Math.ceil(totalDocs / Number(limit)) || 1;

  return {
    campaignResult: result[0]?.data || [],
    totalDocs,
    totalPages,
    limit: Number(limit),
    page: Number(page),
  };
};

export const fetchAdminCampaignByFilter = async (req: AuthenticatedRequest): Promise<any> => {
  const { status, page, campaignId, searchQuery } = req.query;
  const { _id: userId } = req.user as IUser;
  let statusFilter: Record<string, any> = {};

  const defaultStatuses = ['in-review', 'accepted', 'rejected'];

  statusFilter =
    status === 'draft'
      ? { status, userId }
      : defaultStatuses.includes(status as string)
        ? { status }
        : {
          $or: [...defaultStatuses.map((s) => ({ status: s })), { status: 'draft', userId }],
        };

  const { filter } = campaignHelper.filterAndQueryParser(req, statusFilter, '');
  const limit = Number(req.query.limit) || 20;

  const skip = (Number(page) - 1) * limit;
  if (campaignId) {
    const campaign = await campaignModel.findById({ _id: campaignId }).lean();
    return campaign || null;
  }

  const { groupStage, projectData } = campaignHelper.aggregationPipeline(filter);

  // Aggregation with paging
  const result = await campaignModel.aggregate([
    { $match: filter },
    ...campaignHelper.searchQueryPipeline(searchQuery as string),
    { $group: groupStage },
    { $sort: { createdAt: -1 } },
    { $project: projectData },
    {
      $facet: {
        data: [{ $skip: skip }, { $limit: Number(limit) }],
        count: [{ $count: 'totalDocs' }],
      },
    },
  ]);

  const totalDocs = result[0]?.count[0]?.totalDocs || 0;
  const totalPages = Math.ceil(totalDocs / Number(limit)) || 1;
  const adminConfig = await adminModel.findOne({});

  return {
    adminConfig,
    campaignResult: result[0]?.data || [],
    totalDocs,
    totalPages,
    limit: Number(limit),
    page: Number(page),
  };
};

export const removeCampaign = async (campaignId?: string) => {
  const campaignDetail: any = await campaignModel.findOneAndDelete({ _id: campaignId }).lean();
  const duplicateCampaignCount: number = await campaignModel.countDocuments({ campaignName: campaignDetail.campaignName });
  if (duplicateCampaignCount === 1) {
    await campaignModel.findOneAndUpdate({ campaignName: campaignDetail.campaignName }, { $set: { isDuplicateCampaignName: false } });
  }
  const canvasDetails = await canvasModel.findOneAndUpdate(
    { _id: campaignDetail.canvasId },
    {
      $pull: { campaignIds: campaignId },
      $inc: { count: -1 },
    },
    { new: true },
  );
  if (canvasDetails?.count === 0) {
    const deletedTouchIndex = campaignDetail.touchIndex;
    await campaignModel.updateMany(
      { draftId: campaignDetail?.draftId, tacticSubType: campaignDetail?.tacticSubType, parentProgram: campaignDetail.parentProgram, },
      { $inc: { numberOfTouches: -1 } },
    );
    await campaignModel.updateMany(
      {
        draftId: campaignDetail.draftId,
        tacticSubType: campaignDetail.tacticSubType,
        parentProgram: campaignDetail.parentProgram,
        touchIndex: { $gt: deletedTouchIndex }
      },
      {
        $inc: { touchIndex: -1 }
      }
    );
    await canvasModel.deleteOne({ _id: campaignDetail.canvasId });
    await campaignHelper.addTouchesReversal(campaignDetail.campaignName, campaignDetail.draftId as string, campaignDetail.tacticSubType);
  }
};

export const createEloquaCampaign = async (campaign: any, reviewer: string, sourceTemplateId?: string, newCampaign?: any) => {
  try {
    const campaignMapper = eloquaCampaignMapper(campaign);
    const configDetails = getEloquaAxiosConfig(config.eloqua_user, config.eloqua_pass);
    if (newCampaign?.status === 'rejected') {
      return eloquaCdoHelper.createEloquaCampaignWithCDO(campaignMapper, reviewer, configDetails, '', newCampaign);
    };

    const rootFolderId: string = config.parentFolderId;

    const fiscalYearId: string = await getOrCreateCampaignFolder(campaign.fiscalYear, rootFolderId, '');
    const programImplId: string = await getOrCreateCampaignFolder(campaign.programImplementation, fiscalYearId, '');
    const parentProgramId: string = await getOrCreateCampaignFolder(campaign.parentProgram, programImplId, 'parentProgram');

    let elements: any;
    if (campaign.canvasType !== 'Blank Canvas' || campaign.tactic === 'Eloqua Email') {
      elements = await mapCampaignElements(configDetails, sourceTemplateId as string);
    }

    const campaignData: Record<string, any> = {
      name: campaign?.campaignName,
      description: campaign?.campaignSummary,
      folderId: parentProgramId,
      ...(campaign.campaignEndDate ? { endAt: Math.floor(new Date(campaign.campaignEndDate).getTime() / 1000).toString() } : {}),
      ...(campaign.plannedStartDate ? { startAt: Math.floor(new Date(campaign.plannedStartDate).getTime() / 1000).toString() } : {}),
      isEnabled: true,
      elements,
      ...(campaign?.tactic === 'Eloqua Email' || campaign.canvasType !== 'Blank Canvas' ? { sourceTemplateId } : {}),
      fieldValues: (
        await Promise.all(
          Object.keys(campaignMapper).map(async (field: any) => {
            const fieldMapper = campaignMapperList[field];
            const campaignFieldValue = await campaignFieldModel
              .findOne({ campaignFieldName: fieldMapper })
              .select('campaignFieldId');

            const value = (() => {
              if (typeof campaignMapper[field] === 'string') {
                const parsedDate = new Date(campaignMapper[field]);
                if (!isNaN(parsedDate.getTime())) {
                  parsedDate.setUTCHours(12, 0, 0, 0); // avoid timezone issues
                  return Math.floor(parsedDate.getTime() / 1000).toString();
                }
              }

              if (campaignMapper[field] instanceof Date) {
                const date = new Date(campaignMapper[field]);
                date.setUTCHours(12, 0, 0, 0);
                return Math.floor(date.getTime() / 1000).toString();
              }

              return campaignMapper[field];
            })();

            if (!campaignFieldValue?.campaignFieldId) {
              return null;
            }

            return {
              id: campaignFieldValue.campaignFieldId,
              value,
            };
          }),
        )
      ).filter(Boolean),
    };
    const url: string = `${config.eloqua_site}/assets/campaign`;
    const eloquaResponse = await axios.post(url, campaignData, configDetails);
    await eloquaCdoHelper.createEloquaCampaignWithCDO(campaignMapper, reviewer, configDetails, eloquaResponse.data.id, newCampaign);

    return { eloquaResponse: eloquaResponse.data, parentProgramId };
  } catch (err: any) {
    throw new AppError({
      message: err.message,
      httpCode: StatusCodes.BAD_REQUEST,
      customErrorCode: StatusCodes.BAD_REQUEST
    })
  }
};

async function mapCampaignElements(configDetails: any, sourceTemplateId: string) {
  const getTemplateUrl = `${config.eloqua_site}/assets/campaign/${sourceTemplateId}?depth=complete`;
  const templateResponse = await axios.get(getTemplateUrl, configDetails);
  const templateData = templateResponse.data;
  let elementIdCounter = -1;
  let terminalIdCounter = -1;
  const elementIdMap = new Map();
  const terminalIdMap = new Map();

  templateData.elements.forEach((el: any) => {
    const newElementId = (elementIdCounter--).toString();
    elementIdMap.set(el.id, newElementId);

    if (el.outputTerminals && Array.isArray(el.outputTerminals)) {
      el.outputTerminals.forEach((terminal: any) => {
        const newTerminalId = (terminalIdCounter--).toString();
        terminalIdMap.set(terminal.id, newTerminalId);
      });
    }
  });

  const elements: any = templateData.elements.map((el: any) => {
    const mappedElement: any = {
      type: el.type,
      id: elementIdMap.get(el.id),
      name: el.name,
      memberCount: el.memberCount,
      memberErrorCount: el.memberErrorCount,
      position: el.position ? {
        type: el.position.type,
        x: el.position.x,
        y: el.position.y
      } : undefined
    };

    if (el.type === 'CampaignContactFilterMembershipRule') {
      mappedElement.evaluateNoAfter = el.evaluateNoAfter;
      mappedElement.filterId = el.filterId;
    } else if (el.type === 'CampaignWaitAction') {
      mappedElement.isNotificationEnabled = el.isNotificationEnabled;
      mappedElement.waitFor = el.waitFor;
    } else if (el.type === 'CampaignEmail') {
      mappedElement.sendTimePeriod = el.sendTimePeriod;
      mappedElement.emailId = el.emailId;
      mappedElement.includeListUnsubscribeHeader = el.includeListUnsubscribeHeader;
      mappedElement.isAllowingResend = el.isAllowingResend;
      mappedElement.isAllowingSentToMasterExclude = el.isAllowingSentToMasterExclude;
      mappedElement.isAllowingSentToUnsubscribe = el.isAllowingSentToUnsubscribe;
      mappedElement.sendingSignatureRuleId = el.sendingSignatureRuleId;
      mappedElement.stoArbitrationDelay = el.stoArbitrationDelay;
      mappedElement.stoType = el.stoType;
    } else if (el.type === 'CampaignContactFieldComparisonRule') {
      mappedElement.condition = el.condition;
      mappedElement.evaluateNoAfter = el.evaluateNoAfter;
      mappedElement.fieldId = el.fieldId;
    } else if (el.type === 'CampaignSegment') {
      mappedElement.isFinished = el.isFinished;
      mappedElement.isRecurring = el.isRecurring;
      mappedElement.segmentId = el.segmentId;
    }

    if (el.outputTerminals && Array.isArray(el.outputTerminals)) {
      mappedElement.outputTerminals = el.outputTerminals.map((t: any) => {
        return {
          type: t.type,
          id: terminalIdMap.get(t.id),
          connectedType: t.connectedType,
          connectedId: elementIdMap.get(t.connectedId),
          terminalType: t.terminalType
        };
      }).filter((t: any) => t.connectedId !== undefined);
    }

    return mappedElement;
  });

  const brokenConnections: any = [];
  elements.forEach((el: any) => {
    if (el.outputTerminals) {
      el.outputTerminals.forEach((t: any) => {
        if (!t.connectedId) {
          const originalElement = templateData.elements.find((e: any) => e.id === el.id);
          const originalTerminal = originalElement?.outputTerminals?.find((ot: any) => ot.id === Object.keys(terminalIdMap).find(key => terminalIdMap.get(key) === t.id));
          brokenConnections.push({
            elementId: el.id,
            elementName: el.name,
            terminalType: t.terminalType,
            originalConnectedId: originalTerminal?.connectedId
          });
        }
      });
    }
  });

  if (brokenConnections.length > 0) {
    logger.warn('Broken connections found:');
    brokenConnections.forEach((bc: any) => {
      logger.warn(`- Element ${bc.elementId} (${bc.elementName}) has broken connection to ${bc.originalConnectedId} (${bc.terminalType})`);
    });
  }

  return elements;
}



export const fetchCampaignfields = async (): Promise<any> => {
  try {
    const configDetails = getEloquaAxiosConfig(config.eloqua_user, config.eloqua_pass);

    const res = await axios.get(`${config.eloqua_site}/assets/campaign/fields`, configDetails);
    return res;
  } catch (err: any) {
    throw new AppError({
      message: err.message,
      httpCode: StatusCodes.BAD_REQUEST,
      customErrorCode: StatusCodes.BAD_REQUEST
    })
  }
};

export const updateCampaignField = async (field: any) => {
  const configDetails = getEloquaAxiosConfig(config.eloqua_user, config.eloqua_pass);

  // 1. Fetch details of every field;
  const metaRes = await axios.get(
    `${config.eloqua_site}/assets/campaign/field/${field.id}?depth=complete`,
    configDetails,
  );
  const metadata = metaRes.data;

  let optionList = null;

  if (metaRes.data.optionListId) {
    // 2. Fetch option list if available

    const optionRes: any = await axios.get(
      `${config.eloqua_site}/assets/optionList/${metaRes.data.optionListId}`,
      configDetails,
    );

    optionList = optionRes.data;
  }

  const campaignFieldDetails = await campaignFieldModel.findOne({ campaignFieldId: field.id }).lean();
  if (campaignFieldDetails?.optionList as { elements: any[] }) {
    const dbValues =
      (campaignFieldDetails?.optionList as { elements: any[] }).elements.map(
        (el: { value: string; displayName: string }) => el.value
      );

    const incomingValues = optionList.elements as { value: string; displayName: string }[];

    const newValues = incomingValues.filter((el: any) => !dbValues.includes(el.value));
    if (newValues.length > 0) {
      await mailerService.sendNewOptionsEmail(metaRes.data.name, newValues);
    }
  }

  await campaignFieldModel.findOneAndUpdate(
    {
      campaignFieldId: field.id,
    },
    {
      $set: {
        campaignFieldName: field.name,
        metadata,
        optionList,
      },
    },
    { upsert: true },
  );
};

export const fetchCampaignFieldByAdmin = async () => {
  return campaignFieldModel.find().select({ campaignFieldName: 1, 'metadata.isRequired': 1 });
};

export const fetchCampaignField = async (teamDetail: string) => {
  return campaignFieldModel.find({ isAdminSelected: true, teamDetails: { $in: [teamDetail] } }).select({
    campaignFieldName: 1,
    campaignFieldId: 1,
    'metadata.optionList.elements': 1,
  });
};

// update selected field by admin
export const updateCampaignList = async (updateCampaignList: string[], campaignTeam: string) => {
  const updatePromises = updateCampaignList.map((fieldName) =>
    campaignFieldModel.findOneAndUpdate(
      { campaignFieldName: fieldName },
      {
        isAdminSelected: true,
        $addToSet: { teamDetails: campaignTeam },
      },
      { new: true },
    ),
  );

  return await Promise.all(updatePromises);
};

export const getCampaignFieldKey = async (req: AuthenticatedRequest) => {
  if (req.query.filterQuery === 'tactics') {
    const campaignDetails = await campaignMetaDetailsModel
      .findOne({ field: 'Tactic Subtype' })
      .select('campaignValues');
    return Object.keys(campaignDetails?.campaignValues);
  }
  const campaignMetaDetails = await campaignMetaDetailsModel
    .find()
    .select('field campaignValues isInclude fieldColumn isRequired description');
  const result: Record<string, any> = {};
  campaignMetaDetails.forEach((campaignMetaDetail) => {
    const { field, campaignValues, isInclude, fieldColumn, isRequired, description } = campaignMetaDetail;

    if (!field) return;

    result[field] = {
      description,
      isInclude,
      fieldColumn,
      isRequired,
      ...(campaignValues && {
        value: Array.isArray(campaignValues)
          ? campaignValues
          : Array.isArray(Object.keys(campaignValues))
            ? campaignValues
            : Object.keys(campaignValues)
      })
    };
  });

  return result;
};

// export const exportCampaignsToCSV = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
//   const { _id: userId } = req.user as IUser;
//   const statusQuery = req.query.status ? { status: req.query.status } : {};
//   const { filter } = campaignHelper.filterAndQueryParser(req, statusQuery, userId);

//   const campaigns = await campaignModel.aggregate([
//     {
//       $match: filter,
//     },
//     ...campaignHelper.searchQueryPipeline(req.query.searchQuery as string),
//     { $sort: { startDate: 1 } },
//   ]);

//   const csvMapper: any[] = csvDataMapper(campaigns);


//   const workbook = new ExcelJS.Workbook();
//   const worksheet = workbook.addWorksheet("Campaigns");

//   const allKeys = Array.from(
//     new Set(csvMapper.flatMap((record) => Object.keys(record)))
//   );

//   worksheet.columns = allKeys.map((key) => ({
//     header: key,
//     key,
//     width: 20,
//   }));
//   worksheet.addRows(csvMapper);

//   const reportsDir = path.resolve(process.cwd(), "reports");
//   if (!fs.existsSync(reportsDir)) {
//     fs.mkdirSync(reportsDir, { recursive: true });
//   }

//   const fileName = `campaigns_data.xlsx`;
//   const filePath = path.join(reportsDir, fileName);

//   await workbook.xlsx.writeFile(filePath);
//   logger.info(`Excel file generated at: ${filePath}`);

//   // Stream file to response
//   res.setHeader("Content-Disposition", `attachment; filename=${fileName}`);
//   res.setHeader("Content-Type", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");

//   const fileStream = fs.createReadStream(filePath);
//   fileStream.pipe(res);

//   fileStream.on("close", () => {
//     // Delete file after sending
//     fs.unlink(filePath, (unlinkErr) => {
//       if (unlinkErr) logger.error("Error deleting file after download:", unlinkErr);
//     });
//   });

//   fileStream.on("error", (err) => {
//     logger.error("Error streaming file:", err);
//     if (!res.headersSent) res.status(500).send("Error sending file.");
//   });
// };

// export const exportManagerCampaignCSV = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
//   const { status } = req.query;
//   const { _id: userId } = req.user as IUser;
//   const statusQuery = req.query.status ? { status: req.query.status } : {};
//   let statusFilter: Record<string, any> = {};

//   if (statusQuery.status === 'in-review') {
//     statusFilter = {
//       status: 'in-review',
//       assignedReviewers: { $in: [userId] },
//     };
//   } else if (statusQuery.status === 'accepted' || statusQuery.status === 'rejected') {
//     statusFilter = {
//       status,
//       reviewBy: req.user?.email,
//     };
//   } else {
//     statusFilter = {
//       $or: [
//         { status: 'in-review', assignedReviewers: { $in: [userId] } },
//         { status: 'accepted', reviewBy: req.user?.email },
//         { status: 'rejected', reviewBy: req.user?.email },
//       ],
//     };
//   }
//   const { filter } = campaignHelper.filterAndQueryParser(req, statusFilter, '');

//   const campaigns = await campaignModel.aggregate([
//     { $match: filter },
//     ...campaignHelper.searchQueryPipeline(req.query.searchQuery as string),
//     { $sort: { startDate: 1 } },
//   ]);
//   const csvMapper: any[] = csvDataMapper(campaigns);

//   const workbook = new ExcelJS.Workbook();
//   const worksheet = workbook.addWorksheet("Campaigns");

//   const allKeys = Array.from(
//     new Set(csvMapper.flatMap((record) => Object.keys(record)))
//   );

//   // Define worksheet columns from all keys
//   worksheet.columns = allKeys.map((key) => ({
//     header: key,
//     key,
//     width: 20,
//   }));

//   worksheet.addRows(csvMapper);

//   const reportsDir = path.resolve(process.cwd(), "reports");
//   if (!fs.existsSync(reportsDir)) {
//     fs.mkdirSync(reportsDir, { recursive: true });
//   }

//   const fileName = `campaigns_data.xlsx`;
//   const filePath = path.join(reportsDir, fileName);

//   await workbook.xlsx.writeFile(filePath);
//   logger.info(`Excel file generated at: ${filePath}`);

//   // Stream file to response
//   res.setHeader("Content-Disposition", `attachment; filename=${fileName}`);
//   res.setHeader("Content-Type", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");

//   const fileStream = fs.createReadStream(filePath);
//   fileStream.pipe(res);

//   fileStream.on("close", () => {
//     // Delete file after sending
//     fs.unlink(filePath, (unlinkErr) => {
//       if (unlinkErr) logger.error("Error deleting file after download:", unlinkErr);
//     });
//   });

//   fileStream.on("error", (err) => {
//     logger.error("Error streaming file:", err);
//     if (!res.headersSent) res.status(500).send("Error sending file.");
//   });
// };

// export const exportAdminCampaignCSV = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
//   const statusQuery = req.query.status ? { status: req.query.status } : {};
//   const { filter } = campaignHelper.filterAndQueryParser(req, statusQuery, '');
//   const campaigns = await campaignModel.aggregate([
//     {
//       $match: filter,
//     },
//     ...campaignHelper.searchQueryPipeline(req.query.searchQuery as string),
//     { $sort: { startDate: 1 } },
//   ]);



//   const csvMapper: any[] = csvDataMapper(campaigns);

//   const workbook = new ExcelJS.Workbook();
//   const worksheet = workbook.addWorksheet("Campaigns");

//   const allKeys = Array.from(
//     new Set(csvMapper.flatMap((record) => Object.keys(record)))
//   );

//   // Define worksheet columns from all keys
//   worksheet.columns = allKeys.map((key) => ({
//     header: key,
//     key,
//     width: 20,
//   }));

//   worksheet.addRows(csvMapper);

//   const reportsDir = path.resolve(process.cwd(), "reports");
//   if (!fs.existsSync(reportsDir)) {
//     fs.mkdirSync(reportsDir, { recursive: true });
//   }


//   const fileName = `campaigns_data.xlsx`;
//   const filePath = path.join(reportsDir, fileName);

//   await workbook.xlsx.writeFile(filePath);

//   res.download(filePath, fileName, (err) => {
//     if (err) {
//       logger.error("Error sending file:", err);
//       if (!res.headersSent) {
//         res.status(500).send("Failed to download file.");
//       }
//     } else {
//       fs.unlink(filePath, (unlinkErr) => {
//         if (unlinkErr) {
//           logger.error("Error deleting file after download:", unlinkErr);
//         }
//       });
//     }
//   });
// };

export const exportCampaignsToCSV = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
  const { _id: userId } = req.user as IUser;
  const statusQuery = req.query.status ? { status: req.query.status } : {};
  const { filter } = campaignHelper.filterAndQueryParser(req, statusQuery, userId);

  try {
    // Build aggregation pipeline
    const pipeline = [
      { $match: filter },
      ...campaignHelper.searchQueryPipeline(req.query.searchQuery as string),
      { $sort: { startDate: 1 } },
    ];

    // Use MongoDB cursor to fetch in batches (safe for large datasets)
    const cursor = campaignModel.aggregate(pipeline).cursor({ batchSize: 100 });

    // Setup Excel workbook for streaming directly to the response
    const workbook = new ExcelJS.stream.xlsx.WorkbookWriter({
      stream: res,
      useStyles: true,
      useSharedStrings: true,
    });
    const worksheet = workbook.addWorksheet("Campaigns");

    let isHeaderSet = false;
    let totalProcessed = 0;

    // Configure response headers
    res.setHeader("Content-Disposition", 'attachment; filename="campaigns_data.xlsx"');
    res.setHeader("Content-Type", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");

    // Stream documents into Excel row-by-row
    for await (const campaign of cursor) {
      const mapped = csvDataMapper([campaign])[0];

      // Create columns on first record
      if (!isHeaderSet) {
        const allKeys = Object.keys(mapped);
        worksheet.columns = allKeys.map((key) => ({ header: key, key, width: 25 }));
        isHeaderSet = true;
      }

      worksheet.addRow(mapped).commit();
      totalProcessed++;

      if (totalProcessed % 1000 === 0) {
        logger.info(`Employee export: Processed ${totalProcessed} campaigns...`);
      }
    }

    // Finalize workbook
    await workbook.commit();
    logger.info(`Employee export completed. Total ${totalProcessed} campaigns.`);
  } catch (error: any) {
    logger.error("Error exporting employee campaigns", { error });

    if (!res.headersSent) {
      res.status(500).json({
        success: false,
        message: "Failed to export campaign data",
        error: error.message,
      });
    }
  }
};

export const exportManagerCampaignCSV = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
  const { status } = req.query;
  const { _id: userId } = req.user as IUser;
  const statusQuery = req.query.status ? { status: req.query.status } : {};
  let statusFilter: Record<string, any> = {};

  // Build manager-specific status filter
  if (statusQuery.status === "in-review") {
    statusFilter = {
      status: "in-review",
      assignedReviewers: { $in: [userId] },
    };
  } else if (statusQuery.status === "accepted" || statusQuery.status === "rejected") {
    statusFilter = {
      status,
      reviewBy: req.user?.email,
    };
  } else {
    statusFilter = {
      $or: [
        { status: "in-review", assignedReviewers: { $in: [userId] } },
        { status: "accepted", reviewBy: req.user?.email },
        { status: "rejected", reviewBy: req.user?.email },
      ],
    };
  }

  // Parse filters + search pipeline
  const { filter } = campaignHelper.filterAndQueryParser(req, statusFilter, "");
  const pipeline = [
    { $match: filter },
    ...campaignHelper.searchQueryPipeline(req.query.searchQuery as string),
    { $sort: { startDate: 1 } },
  ];

  try {
    // Use MongoDB cursor to stream results in batches
    const cursor = campaignModel.aggregate(pipeline).cursor({ batchSize: 100 });

    // Setup streaming Excel workbook directly to response
    const workbook = new ExcelJS.stream.xlsx.WorkbookWriter({
      stream: res,
      useStyles: true,
      useSharedStrings: true,
    });
    const worksheet = workbook.addWorksheet("Campaigns");

    let isHeaderSet = false;
    let totalProcessed = 0;

    // Set response headers before streaming
    res.setHeader("Content-Disposition", 'attachment; filename="campaigns_data.xlsx"');
    res.setHeader("Content-Type", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");

    // Stream Mongo data into Excel row-by-row
    for await (const campaign of cursor) {
      const mapped = csvDataMapper([campaign])[0]; // Convert to CSV structure

      if (!isHeaderSet) {
        const allKeys = Object.keys(mapped);
        worksheet.columns = allKeys.map((key) => ({ header: key, key, width: 25 }));
        isHeaderSet = true;
      }

      worksheet.addRow(mapped).commit();
      totalProcessed++;

      // Optional: Log progress every 1000 records
      if (totalProcessed % 1000 === 0) {
        logger.info(`Manager export: Processed ${totalProcessed} campaigns...`);
      }
    }

    await workbook.commit();
    logger.info(`Manager export completed. Total ${totalProcessed} campaigns.`);
  } catch (error: any) {
    logger.error("Error exporting manager campaigns", { error });

    if (!res.headersSent) {
      res.status(500).json({
        success: false,
        message: "Failed to export manager campaign data",
        error: error.message,
      });
    }
  }
};


export const exportAdminCampaignCSV = async (req: AuthenticatedRequest, res: Response): Promise<void> => {
  const statusQuery = req.query.status ? { status: req.query.status } : {};
  const { filter } = campaignHelper.filterAndQueryParser(req, statusQuery, "");

  try {
    const pipeline = [
      { $match: filter },
      ...campaignHelper.searchQueryPipeline(req.query.searchQuery as string),
      { $sort: { startDate: 1 } },
    ];

    const cursor = campaignModel.aggregate(pipeline).cursor({ batchSize: 100 });

    // Setup Excel workbook streaming to response
    const workbook = new ExcelJS.stream.xlsx.WorkbookWriter({
      stream: res,
      useStyles: true,
      useSharedStrings: true,
    });
    const worksheet = workbook.addWorksheet("Campaigns");

    let isHeaderSet = false;
    let totalProcessed = 0;

    res.setHeader("Content-Disposition", `attachment; filename="campaigns_data.xlsx"; filename*=UTF-8''campaigns_data.xlsx`);
    res.setHeader("Content-Type", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");

    // Stream Mongo data
    for await (const campaign of cursor) {
      const mapped = csvDataMapper([campaign])[0];

      if (!isHeaderSet) {
        const allKeys = Object.keys(mapped);
        worksheet.columns = allKeys.map((key) => ({ header: key, key, width: 25 }));
        isHeaderSet = true;
      }

      worksheet.addRow(mapped).commit();
      totalProcessed++;

      if (totalProcessed % 1000 === 0) {
        logger.info(`Processed ${totalProcessed} campaigns...`);
      }
    }

    await workbook.commit();
    logger.info(`xport completed. Total ${totalProcessed} campaigns.`);
  } catch (error: any) {
    logger.error("Error exporting campaigns", { error });
    if (!res.headersSent) {
      res.status(500).json({
        success: false,
        message: "Failed to export campaign data",
        error: error.message,
      });
    }
  }
};

const campaignTemplateMap = (newCampaign: CampaignInputDTO, user: IUser) => {
  return {
    userId: user._id,
    fiscalYear: newCampaign.fiscalYear,
    topic: newCampaign.topic,
    primaryCampaign: newCampaign.primaryCampaign,
    parentProgramDescriptor: newCampaign.parentProgramDescriptor,
    offerType: newCampaign.offerType,
    programFamily: newCampaign.programFamily,
    programImplementation: newCampaign.programImplementation,
    ...(newCampaign.audience ? { audience: newCampaign.audience } : {}),
    marcomLead: newCampaign.marcomLead,
    ...(newCampaign.mimUser ? { mimUser: newCampaign.mimUser } : {}),
  };
};

const eloquaCampaignMapper = (campaign: any) => {
  const { location, _id, ...rest } = campaign;
  return {
    ...rest,
    region: location?.region,
    country: location?.country,
  };
};

export const generateAiDescriptor = async (req: AuthenticatedRequest): Promise<string> => {
  const { prompt, charLimit } = req.body;

  // const additionalInstructions =
  //   `- The output must be within ${charLimit} characters (truncate if needed). ` +
  //   `- Join words using hyphens. ` +
  //   `- Do not include asterisks (*) or any other special characters. ` +
  //   `- Ignore the input if it is not related to a campaign.`;

  const additionalInstructions =
    `Return a single string with no more than ${charLimit} characters. ` +
    `If the output exceeds ${charLimit} characters, truncate it cleanly at the last full word or hyphen before that limit. ` +
    `Use hyphens to join words. ` +
    `Avoid special characters (like *, !, etc). ` +
    `If not campaign-related, return an empty string.`;

  // Trim and limit the initial prompt to leave room for instructions
  const maxPromptLength = 8000 - additionalInstructions.length; // Gemini's max is 8192 tokens
  let optimizedText = prompt.trim().substring(0, maxPromptLength);

  if (!optimizedText.endsWith('.')) {
    optimizedText += '.';
  }

  optimizedText += additionalInstructions;

  // Create final request body
  const data = JSON.stringify({
    contents: [
      {
        parts: [
          {
            text: optimizedText,
          },
        ],
      },
    ],
  });

  let apiConfig: Record<string, any> = {
    method: 'post',
    maxBodyLength: Infinity,
    url: config.geminiApiUrl,
    headers: {
      'Content-Type': 'application/json',
      'X-goog-api-key': config.geminiApiSecret,
    },
    data: data,
  };

  const response: AxiosResponse<any> = await axios.request(apiConfig);
  const descriptorResponse: string = response.data.candidates[0].content.parts[0].text.replace(/\n/g, '').trim();

  return descriptorResponse.substring(0, charLimit);
};

export const csvDataMapper = (campaigns: ICampaign[]): any[] => {
  return campaigns.map((campaign) => {
    const record: any = {
      'Campaign Name': campaign?.campaignName,
      Tactic: campaign?.tactic,
      'Tactic SubType': campaign?.tacticSubType,
      Status: campaign?.status,
      'Fiscal Year': campaign?.fiscalYear,
      'Campaign Summary': campaign?.campaignSummary,
      Topic: campaign?.topic,
      'Primary Campaign': campaign?.primaryCampaign,
      Region: campaign?.location?.region,
      Country: campaign?.location?.country,
      'Parent Program Descriptor': campaign?.parentProgramDescriptor,
      'Additional Campaign Descriptor': campaign?.additionalCampaignDescriptor,
      'Offer Type': campaign?.offerType,
      'Program Family': campaign?.programFamily,
      'Campaign Product': campaign?.campaignProduct,
      'Offer SubType': campaign?.offerSubType,
      'Campaign Product Subtype': campaign?.campaignProductSubtype,
      'Primary Sales Channel': campaign?.primarySalesChannel,
      'Program Implementation': campaign?.programImplementation,
      Audience: campaign?.audience,
      'Marcom Lead': campaign?.marcomLead,
      'MIM User': campaign?.mimUser,
      'Email Group': campaign?.emailGroup,
      'Funnel Type': campaign?.funnelType,
      'Campaign Services': campaign?.campaignServices,
      'Campaign Software': campaign?.campaignSoftware,
      'Number of Touches': campaign?.numberOfTouches ?? '',
      'Is Translation Required': campaign?.isTranslationRequired ?? '',
      'Language Used': campaign?.languageUsed,
      'Routing Instructions': campaign?.routingInstructions,
      'Planned Start Date': campaign?.plannedStartDate ? format(new Date(campaign.plannedStartDate), 'dd/MM/yyyy') : '',
      'Campaign End Date': campaign?.campaignEndDate ? format(new Date(campaign.campaignEndDate), 'dd/MM/yyyy') : '',
      'Event Start Date': campaign?.eventEndDate ? format(new Date(campaign.eventEndDate), 'dd/MM/yyyy') : '',
      'Event End Date': campaign?.createdAt ? format(new Date(campaign.createdAt), 'dd/MM/yyyy') : '',
      'Created At': campaign.createdAt ? format(new Date(campaign.createdAt), 'dd/MM/yyyy') : '',
      'Customer Viewable Campaign Name': campaign?.customerViewableCampName,
      'Parent Program': campaign?.parentProgram,
      ...(campaign?.webSiteLink && { 'Website Link': campaign.webSiteLink }),
      ...(campaign?.eventLocation && { 'Event Location': campaign.eventLocation }),
      ...(campaign.status === 'accepted' ? { 'Reviewed By': campaign.reviewBy } : {}),
      ...(campaign.status === 'rejected' ? { 'Rejection Reason': campaign.reason } : {}),
      ...(campaign?.campaignEloquaId ? { 'Campaign ID': campaign.campaignEloquaId } : {}),
    };

    return record;
  });
};

// const campaignFilterMapper = (campaignResultInfo: ICampaign[], parentProgram: string, tacticSubType: string) => {
//   const campaignDetail: Record<string, any[]> = {};
//   const campaignDetails: any = [];
//   const shouldUseArray = parentProgram;

//   campaignResultInfo.forEach((campaign) => {
//     const startDate = campaign.plannedStartDate || '-';
//     const endDate = campaign.campaignEndDate || '-';

//     if (parentProgram && tacticSubType) {
//       campaignDetails.push({
//         campaignId: campaign._id,
//         campaignName: campaign.campaignName,
//         region: campaign.location.region,
//         startDate,
//         endDate,
//       });
//     } else if (parentProgram) {
//       campaignDetails.push({
//         tactic: campaign.tactic,
//         tacticSubType: campaign.tacticSubType,
//         numberOfTouches: campaign.numberOfTouches,
//         emailGroup: campaign.emailGroup,
//         startDate,
//         endDate,
//       });
//     } else {
//       const program = campaign.parentProgram;

//       if (!campaignDetail[program]) {
//         campaignDetail[program] = [
//           {
//             primaryCampaign: campaign.primaryCampaign,
//             status: campaign.status,
//             topic: campaign.topic,
//             startDate,
//             endDate,
//           },
//         ];
//       } else {
//         campaignDetail[program].push({
//           primaryCampaign: campaign.primaryCampaign,
//           status: campaign.status,
//           topic: campaign.topic,
//           startDate,
//           endDate,
//         });
//       }
//     }
//   });

//   const campaignResult = shouldUseArray ? { campaignDetails } : campaignDetail;

//   return campaignResult;
// };

// const exportCsvfilterAndQueryParser = (req: AuthenticatedRequest, statusQuery: any, userId: string) => {
//   const { startDate, endDate, draftId, tacticSubType, searchQuery } = req.query;

//   const start = startDate ? new Date(startDate as string) : null;
//   const end = endDate ? new Date(endDate as string) : null;
//   let searchRegex;
//   if (searchQuery) {
//     searchRegex = new RegExp((searchQuery as string).replace(/\*/g, '.*'), 'i');
//   }
//   const queryData = {
//     $or: [
//       { primaryCampaign: { $regex: searchRegex } },
//       { campaignName: { $regex: searchRegex } },
//       { tactic: { $regex: searchRegex } },
//       { topic: { $regex: searchRegex } },
//       { parentProgram: { $regex: searchRegex } },
//       { tacticSubType: { $regex: searchRegex } },
//       { 'location.region': { $regex: searchRegex } },
//       { 'location.country': { $regex: searchRegex } },
//       { emailGroup: { $regex: searchRegex } },
//     ],
//   };

//   const filter = {
//     ...((searchQuery as string)?.trim() && queryData),
//     ...statusQuery,
//     ...(userId && { userId }),
//     ...(start &&
//       end && {
//         plannedStartDate: {
//           $gte: start,
//           $lt: new Date(end.setDate(end.getDate() + 1)),
//         },
//       }),
//     ...(draftId && { draftId }),
//     ...(tacticSubType && { tacticSubType }),
//   };

//   return filter;
// };



// Edit Campaign On Parent Program Level;
// export const editCampaignOnParentProgram = async (user: IUser, newCampaign: CampaignInputDTO): Promise<any> => {
//   const campaignTemplateDetails: Record<string, any> = campaignTemplateMap(newCampaign, user);

//   for (const tacticInfo of newCampaign.tacticsInfo) {
//     const campaignDetails = await campaignModel
//       .find({ draftId: newCampaign.draftId, tacticSubType: tacticInfo.tacticSubType })
//       .select('_id numberOfTouches');
//     const numberOfTouches = campaignDetails?.[0]?.numberOfTouches ?? 0;

//     const campaignRemoval = campaignDetails.map((campaign: any) => campaign._id);
//     const campaignMetaDetails: any = await campaignMetaDetailsModel
//       .findOne({
//         field: 'Tactic Subtype',
//         [`campaignValues.${tacticInfo.tacticSubType}`]: { $exists: true },
//       })
//       .select({ [`campaignValues.${tacticInfo.tacticSubType}`]: 1 });

//     for (let touch = 0; touch < tacticInfo.numberOfTouches; touch++) {
//       const campaignPromises: Promise<any>[] = [];
//       for (const location of tacticInfo.location) {
//         const campaignInfo = await generateCampaignName({
//           ...newCampaign,
//           tacticSubType: tacticInfo.tacticSubType,
//           region: location.region,
//           country: location.country,
//         });

//         const campaignNames = `${campaignInfo.campaignName}_T`;
//         const canvases = campaignMetaDetails?.campaignValues[tacticInfo.tacticSubType]?.canvases || [];

//         for (const canvas of canvases) {
//           // let nameIndex = 1;
//           const count = canvas.count || 1;

//           for (let i = 1; i <= count; i++) {
//             const existingCampaignId = campaignRemoval.shift();

//             if (existingCampaignId && touch + 1 <= numberOfTouches) {
//               const existingCampaign = await campaignModel
//                 .findOne(
//                   { _id: existingCampaignId },
//                   { offerType: 1, additionalCampaignDescriptor: 1 }, // projection
//                 )
//                 .lean();
//               const offerType = existingCampaign?.offerType as string;
//               campaignPromises.push(
//                 campaignModel.updateOne(
//                   { _id: existingCampaignId },
//                   {
//                     $set: {
//                       ...campaignTemplateDetails,
//                       tactic: tacticInfo.tacticSubType.split('-')[0].trim(),
//                       tacticSubType: tacticInfo.tacticSubType,
//                       emailGroup:
//                         tacticInfo.tacticSubType === 'Eloqua Email' ? tacticInfo.emailGroup : canvas.emailGroup,
//                       numberOfTouches: tacticInfo.numberOfTouches,
//                       location: {
//                         region: location.region,
//                         country: location.country,
//                       },
//                       isTranslationRequired: location.isTranslationRequired,
//                       languageUsed: location.languageUsed,
//                       campaignPreview: `${campaignNames}${touch + 1}`,
//                       campaignName: `${campaignNames}${touch + 1}`
//                         .replace('*', formatDescriptor(existingCampaign?.additionalCampaignDescriptor as string))
//                         .replace('*', campaignInfo.maps['Offer Type']?.[offerType!]),
//                       // campaignName: count > 1 ? `${campaignNames}${touch + 1}_C${i}` : `${campaignNames}${touch + 1}`,
//                       ...(tacticInfo.tacticSubType.split('-')[0].trim() !== 'Eloqua Email' ? { canvasType: count > 1 ? `Email Invite ${i}` : canvas.type } : {}),
//                       parentProgram: campaignInfo.parentProgram,
//                     },
//                   },
//                 ),
//               );
//             }
//             //  else if (existingCampaignId && touch + 1 > numberOfTouches) {
//             //   campaignPromises.push(
//             //     campaignModel.create({
//             //       ...campaignTemplateDetails,
//             //       draftId: newCampaign.draftId,
//             //       tactic: tacticInfo.tacticSubType.split('-')[0].trim(),
//             //       tacticSubType: tacticInfo.tacticSubType,
//             //       emailGroup: tacticInfo.tacticSubType === 'Eloqua Email' ? tacticInfo.emailGroup : canvas.emailGroup,
//             //       numberOfTouches: tacticInfo.numberOfTouches,
//             //       location: {
//             //         region: location.region,
//             //         country: location.country,
//             //       },
//             //       isTranslationRequired: location.isTranslationRequired,
//             //       languageUsed: location.languageUsed,
//             //       campaignName: `${campaignNames}${touch + 1}`,
//             //       campaignPreview: `${campaignNames}${touch + 1}`,
//             //       ...(tacticInfo.tacticSubType.split('-')[0].trim() !== 'Eloqua Email' ? { canvasType: count > 1 ? `Email Invite ${i}` : canvas.type } : {}),
//             //       parentProgram: campaignInfo.parentProgram,
//             //     }),
//             //   );
//             // } 
//             else {
//               campaignPromises.push(
//                 campaignModel.create({
//                   ...campaignTemplateDetails,
//                   draftId: newCampaign.draftId,
//                   tactic: tacticInfo.tacticSubType.split('-')[0].trim(),
//                   tacticSubType: tacticInfo.tacticSubType,
//                   emailGroup: tacticInfo.tacticSubType === 'Eloqua Email' ? tacticInfo.emailGroup : canvas.emailGroup,
//                   numberOfTouches: tacticInfo.numberOfTouches,
//                   location: {
//                     region: location.region,
//                     country: location.country,
//                   },
//                   isTranslationRequired: location.isTranslationRequired,
//                   languageUsed: location.languageUsed,
//                   campaignName: `${campaignNames}${touch + 1}`,
//                   campaignPreview: `${campaignNames}${touch + 1}`,
//                   ...(tacticInfo.tacticSubType.split('-')[0].trim() !== 'Eloqua Email' ? { canvasType: count > 1 ? `Email Invite ${i}` : canvas.type } : {}),
//                   parentProgram: campaignInfo.parentProgram,
//                 }),
//               );
//             }
//             // nameIndex++;
//           }
//         }
//       }
//       await Promise.all(campaignPromises);

//       const campaignIds = await campaignModel.find({ draftId: newCampaign.draftId, tacticSubType: tacticInfo.tacticSubType }).distinct('_id');
//       const canvasDetails = await canvasModel.findOneAndUpdate(
//         { draftId: newCampaign.draftId, tacticSubType: tacticInfo.tacticSubType },
//         {
//           $set: {
//             campaignIds,
//             count: campaignIds.length,
//             tacticSubType: tacticInfo.tacticSubType,
//             draftId: newCampaign.draftId,
//           },
//         },
//         { upsert: true, new: true },
//       );

//       await campaignModel.updateMany({ _id: { $in: campaignIds } }, { canvasId: canvasDetails._id });
//     }
//   }
// };

export const editCampaignOnParentProgram = async (
  user: IUser,
  newCampaign: CampaignInputDTO,
): Promise<any> => {
  const campaignTemplateDetails: Record<string, any> = campaignTemplateMap(newCampaign, user);

  const touchedCampaignIds: string[] = [];
  let campaignPayload: any = {
    draftId: newCampaign.draftId,
    status: { $nin: ['accepted'] },
    ...(['admin', 'manager'].includes(user.role)
      ? {} : { userId: user._id }),
  };

  const campaignDetails = await campaignModel.find(campaignPayload);
  if(!campaignDetails.length) {
    throw new AppError(errorConstants.CAMPAIGN_NOT_EXISTS_REQUEST);
  }

  if (newCampaign.oldTacticSubType) {
    campaignPayload.tacticSubType = newCampaign.oldTacticSubType;
    await campaignModel.deleteMany(campaignPayload);
    await canvasModel.deleteMany({ draftId: newCampaign.draftId, tacticSubType: newCampaign.oldTacticSubType })
  };

  for (const tacticInfo of newCampaign.tacticsInfo) {
    try {
      campaignPayload.tacticSubType = tacticInfo.tacticSubType;
      const existingCampaigns = await campaignModel
        .find(campaignPayload)
        .lean();
      const campaignMetaDetails: any = await campaignMetaDetailsModel
        .findOne({
          field: "Tactic Subtype",
          [`campaignValues.${tacticInfo.tacticSubType}`]: { $exists: true },
        })
        .select({ [`campaignValues.${tacticInfo.tacticSubType}`]: 1 })
        .lean();

      const canvases = campaignMetaDetails?.campaignValues[tacticInfo.tacticSubType]?.canvases || [];

      const allOps: Promise<any>[] = [];

      for (let touch = 0; touch < tacticInfo.numberOfTouches; touch++) {
        for (const location of tacticInfo.location) {
          const campaignInfo = await campaignHelper.generateCampaignName({
            ...newCampaign,
            tacticSubType: tacticInfo.tacticSubType,
            region: location.region,
            country: location.country,
          });
          const campaignNames = `${campaignInfo.campaignName}_T`;

          for (const canvas of canvases) {
            const count = canvas.count || 1;
            for (let i = 1; i <= count; i++) {
              const canvasType = count > 1 ? `Email Invite ${i}` : canvas.type;
              const existingCampaign = existingCampaigns.find(
                (c) =>
                  c.location?.region === location.region &&
                  c.location?.country === location.country &&
                  c.tacticSubType === tacticInfo.tacticSubType &&
                  c.canvasType === canvasType &&
                  c.touchIndex === touch
              );

              const basePayload = {
                ...campaignTemplateDetails,
                draftId: newCampaign.draftId,
                tactic: tacticInfo.tacticSubType.split("-")[0].trim(),
                tacticSubType: tacticInfo.tacticSubType,
                emailGroup:
                  tacticInfo.tacticSubType === "Eloqua Email"
                    ? tacticInfo.emailGroup
                    : canvas.emailGroup,
                numberOfTouches: tacticInfo.numberOfTouches,
                touchIndex: touch,
                location: {
                  region: location.region,
                  country: location.country,
                },
                isTranslationRequired: location.isTranslationRequired,
                ...(location.isTranslationRequired ? { languageUsed: location.languageUsed } : {}),
                campaignPreview: `${campaignNames}${touch + 1}`,
                parentProgram: campaignInfo.parentProgram,
                ...(tacticInfo.tacticSubType.split("-")[0].trim() !== "Eloqua Email"
                  ? { canvasType }
                  : { canvasType: 'Blank Canvas' }),
              };

              if (existingCampaign) {
                touchedCampaignIds.push(existingCampaign._id.toString());

                // keep descriptors/offerType
                const offerType = existingCampaign?.offerType;
                const descriptor = existingCampaign?.additionalCampaignDescriptor;
                const campaignName = `${campaignNames}${touch + 1}`
                  .replace("*", formatDescriptor(descriptor ?? ""))
                  .replace("*", campaignInfo.maps["Offer Type"]?.[offerType!]);

                const duplicateCampaignName = await campaignModel.findOne({ campaignName, _id: { $ne: existingCampaign._id }, });
                allOps.push(
                  campaignModel.updateOne(
                    { _id: existingCampaign._id },
                    {
                      $set: {
                        ...basePayload,
                        campaignName,
                        isDuplicateCampaignName: !!duplicateCampaignName
                      },
                    },
                  ),
                );
              }
              else {
                const created = await campaignModel.create({
                  ...basePayload,
                  campaignName: `${campaignNames}${touch + 1}`,
                });
                touchedCampaignIds.push(created._id.toString());
              }
            }
          }
        }
        const campaignIds = await campaignModel
          .find({ draftId: newCampaign.draftId, tacticSubType: tacticInfo.tacticSubType, touchIndex: touch }).select('_id').lean();
        const ids = campaignIds.map(c => c._id.toString());
        const canvasDetails = await canvasModel.findOneAndUpdate(
          { draftId: newCampaign.draftId, tacticSubType: tacticInfo.tacticSubType, touchIndex: touch },
          {
            $set: {
              campaignIds: ids,
              count: campaignIds.length,
              tacticSubType: tacticInfo.tacticSubType,
              draftId: newCampaign.draftId,
              touchIndex: touch
            },
          },
          { upsert: true, new: true },
        );

        await campaignModel.updateMany(
          { _id: { $in: campaignIds } },
          { $set: { canvasId: canvasDetails._id } },
        );
      }

      await Promise.all(allOps);
      const staleCampaigns = existingCampaigns
        .filter((c) => !touchedCampaignIds.includes(c._id.toString()))
        .map((c) => c._id.toString());

      if (staleCampaigns.length > 0) {
        for (const removedCampaignId of staleCampaigns) {
          await removeCampaign(removedCampaignId as string);
        }
      }

    } catch (err: any) {
      throw new AppError({
        message: err.message,
        httpCode: StatusCodes.BAD_REQUEST,
        customErrorCode: StatusCodes.BAD_REQUEST
      });
    }
  }
};


export const addCampaignTemplate = async (req: AuthenticatedRequest) => {
  const { campaignTemplate, campaignId, description, region, numberOfTouches } = req.body;
  if (req.body.onBulk) {
    await bulkUploadCampaignTemplates();
    return;
  }
  const isCampaignTemplate = await campaignTemplateModel.findOne({ campaignId });
  if (isCampaignTemplate) {
    throw new AppError(error.CAMPAIGN_TEMPLATE_EXISTS); // if campaign template Exists then throw error.
  };

  try {
    const configDetails = getEloquaAxiosConfig(config.eloqua_user, config.eloqua_pass);
    const metaRes = await axios.get(
      `${config.eloqua_site}/assets/campaign/${campaignId}`,
      configDetails,
    );

    if (!metaRes.data?.elements?.length) {
      logger.info('No updated Eloqua campaigns found.');
      throw new AppError(error.CAMPAIGN_ID_NOT_EXISTS)
    }
  } catch (err: any) {
    throw new AppError({
      customErrorCode: err.response.status,
      message: eloquaResposeMessage(err),
      httpCode: err.response.status,
    });
  }

  await campaignTemplateModel.create({ campaignTemplate, description, campaignId, region, numberOfTouches });
};

export const fetchCampaignTemplate = async (): Promise<ICampaignRegionalTemplate[]> => {
  return campaignTemplateModel.find();
};

export const updateCampaignTemplate = async (req: AuthenticatedRequest) => {
  const { description, campaignTemplateId, campaignId, isEnabled, campaignTemplate, region } = req.body;
  const isExists = await campaignTemplateModel.findOne({ campaignId })
  if (!isExists) {
    throw new AppError(error.CAMPAIGN_TEMPLATE_NOT_EXISTS)
  }
  await campaignTemplateModel.findByIdAndUpdate(campaignTemplateId, { $set: { description, campaignId, isEnabled, campaignTemplate, region } });
};

export const removeCampaignRegionalTemplate = async (req: AuthenticatedRequest) => {
  return campaignTemplateModel.deleteOne({ _id: req.query.templateId });
};

export const bulkUploadCampaignTemplates = async () => {
  const templates = sandboxEnvs.includes(config.env)
    ? campaignRegionalTemplates.sandbox
    : campaignRegionalTemplates.production;
  await campaignTemplateModel.insertMany(templates, { ordered: false });
};

export const fetchCampaignFieldValues = async (fieldName: string) => {
  if (fieldMetaDataMapper[fieldName]) {
    fieldName = fieldMetaDataMapper[fieldName];
  };
  const data = await campaignMetaDetailsModel.findOne({ field: fieldName }).lean() as ICampaignMetaField;
  if (fieldName === 'Campaign Tactics' && data?.campaignValues) {
    const mappedData = await Promise.all(Object.keys(data.campaignValues).map(async (outerKey: string) => {
      let campaignDetails: Record<string, any> = {};
      await Promise.all(Object.keys(data.campaignValues[outerKey]).map(async (innerKey: string) => {
        const campaignDetailsValues = await campaignMetaDetailsModel.findOne({ field: 'Tactic Subtype', [`campaignValues.${innerKey}`]: { $exists: true } }).select({ [`campaignValues.${innerKey}`]: 1 });
        ;
        const dataValue = campaignDetailsValues?.campaignValues?.[innerKey];

        campaignDetails[innerKey] = dataValue
      }))

      return {
        ...data,
        campaignValues: {
          [outerKey]: campaignDetails
        }
      }
    }))
    return mappedData;
  }
  return {
    data: data?.campaignValues || [],
    ...(data.description && { description: data.description }),
    displayCampaignMetaDetails: data.displayCampaignValues
  }
};

async function handleArrayDependencyAdd(data: any) {
  const { fieldDoc, fieldName, fieldValue, dependentField, backendValue, displayName } = data;

  // for offer Subtype like data type dependency OfferTypeToSubTypes
  if (dependentField) {
    await campaignMetaDetailsModel.findOneAndUpdate(
      { field: fieldDoc.dependency, [`campaignValues.${dependentField}`]: { $exists: true } },
      {
        $addToSet: { [`campaignValues.${dependentField}`]: fieldValue },
        $set: { [`displayCampaignValues.${dependentField}.${fieldValue}`]: { name: displayName } }
      },
      { new: true },
    );
  } else { // for offer type like data type dependency OfferTypeToSubTypes
    await campaignMetaDetailsModel.findOneAndUpdate(
      { field: fieldDoc.dependency, [`campaignValues.${fieldValue}`]: { $exists: false } },
      {
        $set: { [`campaignValues.${fieldValue}`]: [] },
      },
      { new: true },
    );
  }
  if (Array.isArray(fieldDoc.campaignValues)) { // for offer Subtype like data
    return campaignMetaDetailsModel.findOneAndUpdate(
      { field: fieldName },
      {
        $addToSet: { campaignValues: fieldValue },
        $set: { [`displayCampaignValues.${fieldValue}`]: { name: displayName } } // adds/updates object entry
      },
      { new: true },
    );
  } else {
    return campaignMetaDetailsModel.findOneAndUpdate( // for offer Type like data
      { field: fieldName, [`campaignValues.${fieldValue}`]: { $exists: false } },
      {
        $set: { [`campaignValues.${fieldValue}`]: backendValue, [`displayCampaignValues.${fieldValue}`]: { name: displayName } },
      },
      { new: true },
    );
  }
}

async function handleObjectDependencyAdd(data: any) {
  const { fieldDoc, fieldName, fieldValue, dependentField, backendValue, displayName } = data;
  if (dependentField) {  // for topics like data type dependency Campaign Topics
    await campaignMetaDetailsModel.
      findOneAndUpdate(
        {
          field: fieldDoc.dependency,
          [`campaignValues.${dependentField}.${fieldValue}`]: { $exists: false },
        },
        {
          $set: { [`campaignValues.${dependentField}.${fieldValue}`]: backendValue, [`displayCampaignValues.${dependentField}.${fieldValue}`]: { name: displayName } },
        },
        {
          new: true,
        },
      );
  } else { // for primary campaign like data type dependency Campaign Topics
    await campaignMetaDetailsModel.findOneAndUpdate(
      { field: fieldDoc.dependency, [`campaignValues.${fieldValue}`]: { $exists: false } },
      {
        $set: {
          [`campaignValues.${fieldValue}`]: {},
        },
      },
    );
  }

  if (Array.isArray(fieldDoc.campaignValues)) { // for field Name which campaignValues value is in array like data
    return campaignMetaDetailsModel.findOneAndUpdate(
      { field: fieldName },
      {
        $addToSet: { campaignValues: fieldValue },
        $set: { [`displayCampaignValues.${fieldValue}`]: { name: displayName } } // adds/updates object entry
      },
      { new: true },
    );
  } else {  // for field Name which campaignValues value is in object like data
    const data = fieldName === 'Tactic Subtype' ? { [`campaignValues.${fieldValue}.name`]: backendValue, [`displayCampaignValues.${fieldValue}`]: { name: displayName } } : { [`campaignValues.${fieldValue}`]: backendValue, [`displayCampaignValues.${fieldValue}`]: { name: displayName } }
    return campaignMetaDetailsModel.findOneAndUpdate(
      { field: fieldName, [`campaignValues.${fieldValue}`]: { $exists: false } },
      {
        $set: data,
      },
      { new: true },
    );
  }
}

export const addKeyToField = async (req: AuthenticatedRequest): Promise<any> => {
  const { fieldName } = req.query;
  const { fieldValue, backendValue, dependentField, canvasObj, displayName } = req.body;
  const fieldDoc = await campaignMetaField.findOne({ field: fieldName });
  const isArrayCampaignValues = Array.isArray(fieldDoc?.campaignValues);
  if (!!isArrayCampaignValues) {
    if (fieldMetaDataMapper[fieldName as string]) {
      const campaignDependency = fieldMetaDataMapper[fieldName as string];
      const campaignMetaFields = await campaignMetaField.findOne({
        field: campaignDependency,
        $or: [
          { [`campaignValues.${dependentField}.${fieldValue}`]: { $exists: true } },

          { [`campaignValues.${dependentField}`]: fieldValue }
        ]
      });
      if (campaignMetaFields) {
        throw new AppError(error.CAMAPAIGN_FIELD_VALUE_EXISTS);
      }
    } else {
      const campaignMetaFields = await campaignMetaField.findOne({
        field: fieldName,
        campaignValues: { $in: [fieldValue] },
      });
      if (campaignMetaFields) {
        throw new AppError(error.CAMAPAIGN_FIELD_VALUE_EXISTS);
      }
    }
  } else {
    if (fieldMetaDataMapper[fieldName as string]) {
      const campaignDependency: string = fieldMetaDataMapper[fieldName as string];
      if (fieldName === 'Tactic Subtype') {
        const campaignMetaFields = await campaignTacticSubtypeExist(campaignDependency, fieldValue);
        if (campaignMetaFields) {
          throw new AppError(error.CAMAPAIGN_FIELD_VALUE_EXISTS);
        }
      }
      const campaignMetaFields = await campaignMetaField.findOne({
        field: campaignDependency,
        [`campaignValues.${dependentField}.${fieldValue}`]: { $exists: true }
      });

      if (campaignMetaFields) {
        throw new AppError(error.CAMAPAIGN_FIELD_VALUE_EXISTS);
      }
    }
  }

  // Dependency case
  if (fieldDoc?.dependency) {
    const dependencyField = await campaignMetaField.findOne({ field: fieldDoc?.dependency });
    const depValues = Object.values(dependencyField?.campaignValues || {});
    const isArrayBased = depValues.length > 0 && Array.isArray(depValues[0]);
    const data = { fieldDoc, fieldName, fieldValue, dependentField, backendValue, displayName };
    const updatedCampaignValues = isArrayBased ? await handleArrayDependencyAdd(data) : await handleObjectDependencyAdd(data);
    if (fieldName === 'Tactic Subtype' && canvasObj) {
      await updateTacticCanvas({ oldFieldValue: fieldValue, canvasObj })
    };

    return updatedCampaignValues;
  } else {
    if (isArrayCampaignValues) {
      return campaignMetaDetailsModel.findOneAndUpdate(
        { field: fieldName },
        {
          $addToSet: { campaignValues: fieldValue },
          $set: { [`displayCampaignValues.${fieldValue}`]: { name: displayName } } // adds/updates object entry
        },
        { new: true },
      );
    } else {
      return campaignMetaDetailsModel.findOneAndUpdate(
        { field: fieldName },
        {
          $set: { [`campaignValues.${fieldValue}`]: backendValue, [`displayCampaignValues.${fieldValue}`]: { name: displayName } },
        },
        { new: true },
      );
    }
  }
};

// export const updateValueInField = async (req: AuthenticatedRequest) => {
//   const { fieldName } = req.params;
//   const { oldFieldValue, newFieldValue, backendValue, dependentField } = req.body;
//   const fieldDoc = await campaignMetaField.findOne({ field: fieldName });
//   if (!fieldDoc) throw new AppError(error.CAMPAIGN_FIELD_NOT_FOUND);
//   const values = fieldDoc.campaignValues as Record<string, string>;

//   if (fieldDoc.dependency) {
//     const dependencyField = await campaignMetaField.findOne({ field: fieldDoc.dependency });
//     const values = Object.values(dependencyField?.campaignValues || {});
//     const isArrayBased = values.length > 0 && Array.isArray(values[0]);

//     if (isArrayBased) {
//       if (dependentField) {
//         await campaignMetaDetailsModel.findOneAndUpdate(
//           {
//             field: fieldDoc.dependency,
//             [`campaignValues.${dependentField}`]: oldFieldValue,
//           },
//           {
//             $set: { [`campaignValues.${dependentField}.$`]: newFieldValue }, // update matched element
//           },
//           { new: true },
//         );
//       } else {
//         if (oldFieldValue !== newFieldValue) {
//           await campaignMetaDetailsModel.findOneAndUpdate(
//             { field: fieldDoc.dependency },
//             { $rename: { [`campaignValues.${oldFieldValue}`]: `campaignValues.${newFieldValue}` } },
//             { new: true },
//           );
//         }
//       }
//       return campaignMetaDetailsModel.findOneAndUpdate(
//         { field: fieldName },
//         { $set: { 'campaignValues.$[elem]': newFieldValue } },
//         { arrayFilters: [{ elem: oldFieldValue }], new: true },
//       );
//     } else {
//       if (dependentField) {
//         if (oldFieldValue !== newFieldValue) {
//           await campaignMetaDetailsModel.findOneAndUpdate(
//             {
//               field: fieldDoc.dependency,
//               [`campaignValues.${dependentField}.${oldFieldValue}`]: { $exists: true },
//             },
//             {
//               $rename: {
//                 [`campaignValues.${dependentField}.${oldFieldValue}`]: `campaignValues.${dependentField}.${newFieldValue}`,
//               },
//             },
//           );
//         }
//         await campaignMetaDetailsModel.findOneAndUpdate(
//           {
//             field: fieldDoc.dependency,
//             [`campaignValues.${dependentField}.${newFieldValue}`]: { $exists: true },
//           },
//           {
//             $set: { [`campaignValues.${dependentField}.${newFieldValue}`]: backendValue },
//           },
//         );
//       } else {
//         if (oldFieldValue !== newFieldValue) {
//           await campaignMetaDetailsModel.findOneAndUpdate(
//             {
//               field: fieldDoc.dependency,
//               [`campaignValues.${oldFieldValue}`]: { $exists: true },
//             },
//             {
//               $rename: {
//                 [`campaignValues.${oldFieldValue}`]: `campaignValues.${newFieldValue}`,
//               },
//             },
//           );
//         }
//       }
//       if (oldFieldValue !== newFieldValue) {
//         await campaignMetaDetailsModel.findOneAndUpdate(
//           {
//             field: fieldName,
//           },
//           {
//             $rename: {
//               [`campaignValues.${oldFieldValue}`]: `campaignValues.${newFieldValue}`,
//             },
//           },
//         );
//       }
//       const existing = await campaignMetaDetailsModel.findOne({
//         field: fieldName,
//         [`campaignValues.${newFieldValue}.name`]: { $exists: true },
//       });
//       if (existing) {
//         return campaignMetaDetailsModel.findOneAndUpdate(
//           { field: fieldName },
//           {
//             $set: { [`campaignValues.${newFieldValue}.name`]: backendValue },
//           },
//           { new: true },
//         );
//       } else {
//         return campaignMetaDetailsModel.findOneAndUpdate(
//           { field: fieldName },
//           {
//             $set: { [`campaignValues.${newFieldValue}`]: backendValue },
//           },
//           { new: true },
//         );
//       }
//     }

//     // return campaignMetaDetailsModel.findOneAndUpdate(
//     //   { field: fieldName },
//     //   { $set: { 'campaignValues.$[elem]': newFieldValue } },
//     //   { arrayFilters: [{ elem: oldFieldValue }] },
//     // );
//   }

//   if (Array.isArray(values)) {
//     const index = values.indexOf(oldFieldValue);
//     values[index] = newFieldValue; // replace the value
//     fieldDoc.markModified('campaignValues');
//     return await fieldDoc.save();
//   }
//   // Remove old key and add new key
//   delete values[oldFieldValue];
//   values[newFieldValue] = backendValue;
//   fieldDoc.markModified('campaignValues'); // 👈 Important for Mixed types

//   const updatedDoc = await fieldDoc.save();
//   return updatedDoc;
// };

// --- Helpers ---

async function handleArrayDependencyUpdate(
  fieldDoc: any,
  fieldName: string,
  oldFieldValue: string,
  newFieldValue: string,
  dependentField?: string,
  backendValue?: string,
  displayName?: string,
) {
  if (dependentField) {
    // update field like offer subtype who is dependent on offer type
    const updateQuery = oldFieldValue !== newFieldValue ? {
      $set: {
        [`campaignValues.${dependentField}.$`]: newFieldValue,
        [`displayCampaignValues.${dependentField}.${newFieldValue}`]: {
          name: displayName,
        },
      },
    } : {
      $set: {
        [`displayCampaignValues.${dependentField}.${newFieldValue}`]: {
          name: displayName,
        },
      },
    };
    if (oldFieldValue !== newFieldValue) {
      await campaignMetaDetailsModel.findOneAndUpdate(
        {
          field: fieldDoc.dependency,
          [`campaignValues.${dependentField}`]: oldFieldValue,
        },
        {
          $rename: {
            [`displayCampaignValues.${dependentField}.${oldFieldValue}`]: `displayCampaignValues.${dependentField}.${newFieldValue}`,
          },
        },
        { new: true },
      )
    }
    await campaignMetaDetailsModel.findOneAndUpdate(
      {
        field: fieldDoc.dependency,
        [`campaignValues.${dependentField}`]: oldFieldValue,
      },
      updateQuery,
      { new: true },
    );
  } else if (oldFieldValue !== newFieldValue) {
    await campaignMetaDetailsModel.findOneAndUpdate(
      { field: fieldDoc.dependency },
      {
        $rename: {
          [`campaignValues.${oldFieldValue}`]: `campaignValues.${newFieldValue}`,
        },
      },
      { new: true },
    );
  }
  const campaignFieldDetails = await campaignMetaDetailsModel.findOne({ field: fieldName }) as ICampaignMetaField;
  if (Array.isArray(campaignFieldDetails?.campaignValues)) {
    const updateQuery: any = {
      $set: {
        [`displayCampaignValues.${newFieldValue}`]: { name: displayName },
      },
    };

    if (oldFieldValue !== newFieldValue) {
      updateQuery.$set["campaignValues.$[elem]"] = newFieldValue;
      updateQuery.$unset = { [`displayCampaignValues.${oldFieldValue}`]: "" };
    }

    const options: any = { new: true };
    if (oldFieldValue !== newFieldValue) {
      options.arrayFilters = [{ elem: { $eq: oldFieldValue } }];
    }


    return campaignMetaDetailsModel.findOneAndUpdate(
      { field: fieldName },
      updateQuery,
      options,
    );

  } else {
    const updateQuery =
      oldFieldValue !== newFieldValue
        ? {
          $unset: {
            [`campaignValues.${oldFieldValue}`]: "", [`displayCampaignValues.${oldFieldValue}`]: ""
          },
          $set: { [`campaignValues.${newFieldValue}`]: backendValue, [`displayCampaignValues.${newFieldValue}`]: { name: displayName } }
        }
        : {
          $set: { [`campaignValues.${newFieldValue}`]: backendValue, [`displayCampaignValues.${newFieldValue}`]: { name: displayName } }
        };
    return campaignMetaDetailsModel.findOneAndUpdate(
      { field: fieldName, [`campaignValues.${oldFieldValue}`]: { $exists: true } },
      updateQuery,
      { new: true }
    );
  }
}

async function handleObjectDependencyUpdate(
  fieldDoc: any,
  fieldName: string,
  oldFieldValue: string,
  newFieldValue: string,
  backendValue: any,
  dependentField?: string,
  displayName?: string,
) {
  if (dependentField) {
    const configDetails = oldFieldValue !== newFieldValue ?
      { $set: { [`campaignValues.${dependentField}.${newFieldValue}`]: backendValue } } :
      {
        $set: { [`campaignValues.${dependentField}.${newFieldValue}`]: backendValue }, [`displayCampaignValues.${dependentField}.${newFieldValue}.name`]: displayName,
      };

    if (oldFieldValue !== newFieldValue) {
      await campaignMetaDetailsModel.findOneAndUpdate(
        {
          field: fieldDoc.dependency,
          [`campaignValues.${dependentField}.${oldFieldValue}`]: { $exists: true },
        },
        {
          $rename: {
            [`campaignValues.${dependentField}.${oldFieldValue}`]: `campaignValues.${dependentField}.${newFieldValue}`,
          },
          $set: { [`displayCampaignValues.${dependentField}.${newFieldValue}`]: { name: displayName } },
          $unset: { [`displayCampaignValues.${dependentField}.${oldFieldValue}`]: "" },
        },
      );
    }

    await campaignMetaDetailsModel.findOneAndUpdate(
      {
        field: fieldDoc.dependency,
        [`campaignValues.${dependentField}.${newFieldValue}`]: { $exists: true },
      },
      configDetails
    );
  } else if (oldFieldValue !== newFieldValue) {

    await campaignMetaDetailsModel.findOneAndUpdate(
      {
        field: fieldDoc.dependency,
        [`campaignValues.${oldFieldValue}`]: { $exists: true },
      },
      {
        $rename: {
          [`campaignValues.${oldFieldValue}`]: `campaignValues.${newFieldValue}`,
        },
      },
      { new: true }
    );
  }

  if (oldFieldValue !== newFieldValue) {
    const existing = await campaignMetaDetailsModel.findOne({
      field: fieldName,
    });
    if (existing?.campaignValues.length) {
      await campaignMetaDetailsModel.updateOne(
        { field: fieldName },
        {
          $set: {
            "campaignValues.$[elem]": newFieldValue, [`displayCampaignValues.${newFieldValue}`]: { name: displayName }
          },
          $unset: { [`displayCampaignValues.${oldFieldValue}`]: "" },
        },
        {
          arrayFilters: [{ "elem": oldFieldValue }]
        }
      );
    } else {
      await campaignMetaDetailsModel.findOneAndUpdate(
        { field: fieldName },
        {
          $rename: {
            [`campaignValues.${oldFieldValue}`]: `campaignValues.${newFieldValue}`,
          },
          $set: { [`displayCampaignValues.${newFieldValue}`]: { name: displayName } },
          $unset: { [`displayCampaignValues.${oldFieldValue}`]: "" },
        },
      );
    }
  }

  const existing = await campaignMetaDetailsModel.findOne({
    field: fieldName,
    [`campaignValues.${newFieldValue}.name`]: { $exists: true },
  });

  const updateQuery: any = existing
    ? {
      $set: {
        [`campaignValues.${newFieldValue}.name`]: backendValue,
        [`displayCampaignValues.${newFieldValue}`]: { name: displayName },
      },
      ...(oldFieldValue !== newFieldValue && {
        $unset: { [`displayCampaignValues.${oldFieldValue}`]: "" },
      }),
    }
    : {
      $set: {
        [`campaignValues.${newFieldValue}`]: backendValue,
        [`displayCampaignValues.${newFieldValue}`]: { name: displayName },
      },
      ...(oldFieldValue !== newFieldValue && {
        $unset: { [`displayCampaignValues.${oldFieldValue}`]: "" },
      }),
    };

  return campaignMetaDetailsModel.findOneAndUpdate(
    { field: fieldName },
    updateQuery,
    { new: true },
  );

}

export const updateValueInField = async (req: AuthenticatedRequest) => {
  const { fieldName } = req.query;
  const { oldFieldValue, newFieldValue, backendValue, dependentField, canvasObj, displayName } = req.body;
  if (fieldName === 'Tactic Subtype' && canvasObj) {
    await updateTacticCanvas({ oldFieldValue, canvasObj })
  }
  const fieldDoc = await campaignMetaField.findOne({ field: fieldName });
  if (!fieldDoc) throw new AppError(error.CAMPAIGN_FIELD_NOT_FOUND);

  const isArrayCampaignValues = Array.isArray(fieldDoc?.campaignValues);
  if (!!isArrayCampaignValues) {
    if (fieldMetaDataMapper[fieldName as string]) {
      const campaignDependency = fieldMetaDataMapper[fieldName as string];
      const campaignMetaFields = await campaignMetaField.findOne({
        field: campaignDependency,
        $or: [
          { [`campaignValues.${dependentField}.${oldFieldValue}`]: { $exists: true } },

          { [`campaignValues.${dependentField}`]: oldFieldValue }
        ]
      });
      if (!campaignMetaFields) {
        throw new AppError(error.CAMAPAIGN_FIELD_VALUE_NOT_EXISTS);
      }

      if (oldFieldValue !== newFieldValue) {
        const newValueExists = await campaignMetaField.findOne({
          field: campaignDependency,
          $or: [
            { [`campaignValues.${dependentField}.${newFieldValue}`]: { $exists: true } },
            { [`campaignValues.${dependentField}`]: newFieldValue }
          ]
        });

        if (newValueExists) {
          throw new AppError(error.CAMAPAIGN_FIELD_VALUE_EXISTS);
        }
      }
    } else {
      const campaignMetaFields = await campaignMetaField.findOne({
        field: fieldName,
      });
      if (campaignMetaFields) {
        if (!campaignMetaFields.campaignValues.includes(oldFieldValue)) {
          throw new AppError(error.CAMAPAIGN_FIELD_VALUE_NOT_EXISTS);
        }
        if (oldFieldValue !== newFieldValue) {
          if (campaignMetaFields.campaignValues.includes(newFieldValue)) {
            throw new AppError(error.CAMAPAIGN_FIELD_VALUE_EXISTS);
          }
        }
      }
    }

  } else {
    if (fieldMetaDataMapper[fieldName as string]) {
      const campaignDependency = fieldMetaDataMapper[fieldName as string];
      const campaignMetaFields = await campaignMetaField.findOne({
        field: campaignDependency,
        [`campaignValues.${dependentField}.${oldFieldValue}`]: { $exists: true }
      });

      if (!campaignMetaFields) {
        throw new AppError(error.CAMAPAIGN_FIELD_VALUE_NOT_EXISTS);
      }
      if (oldFieldValue !== newFieldValue) {
        const newValueExists = await campaignMetaField.findOne({
          field: campaignDependency,
          $or: [
            { [`campaignValues.${dependentField}.${newFieldValue}`]: { $exists: true } },
            { [`campaignValues.${dependentField}`]: newFieldValue }
          ]
        });

        if (newValueExists) {
          throw new AppError(error.CAMAPAIGN_FIELD_VALUE_EXISTS);
        }
      }
    } else {
      const campaignMetaFields = await campaignMetaField.findOne({
        field: fieldName,
        $or: [
          { [`campaignValues.${oldFieldValue}`]: { $exists: false } },
          { [`campaignValues.${newFieldValue}`]: { $exists: true } },
        ],
      });
      if (campaignMetaFields) {
        if (!(campaignMetaFields.campaignValues?.[oldFieldValue])) {
          throw new AppError(error.CAMAPAIGN_FIELD_VALUE_NOT_EXISTS);
        }
        if (oldFieldValue !== newFieldValue) {
          if (campaignMetaFields.campaignValues?.[newFieldValue]) {
            throw new AppError(error.CAMAPAIGN_FIELD_VALUE_EXISTS);
          }
        }
      }
    }
  };

  const values = fieldDoc.campaignValues as Record<string, string>;

  // Dependency case
  if (fieldDoc.dependency) {
    const dependencyField = await campaignMetaField.findOne({ field: fieldDoc.dependency });
    const depValues = Object.values(dependencyField?.campaignValues || {});
    const isArrayBased = depValues.length > 0 && Array.isArray(depValues[0]);
    return isArrayBased
      ? handleArrayDependencyUpdate(fieldDoc, fieldName as string, oldFieldValue, newFieldValue, dependentField, backendValue, displayName)
      : handleObjectDependencyUpdate(fieldDoc, fieldName as string, oldFieldValue, newFieldValue, backendValue, dependentField, displayName);
  }

  // No dependency case
  if (Array.isArray(values)) {
    // campaignValues is an array
    const index = values.indexOf(oldFieldValue);
    if (index !== -1) {
      values[index] = newFieldValue;

      // update displayCampaignValues as well
      if (fieldDoc.displayCampaignValues?.[oldFieldValue]) {
        fieldDoc.displayCampaignValues[newFieldValue] = {
          ...fieldDoc.displayCampaignValues[oldFieldValue],
          name: displayName, // update display name
        };
        if (oldFieldValue !== newFieldValue) {
          delete fieldDoc.displayCampaignValues[oldFieldValue];
        }
      }

      fieldDoc.markModified("campaignValues");
      fieldDoc.markModified("displayCampaignValues");
      return fieldDoc.save();
    }
  } else {
    // campaignValues is an object/map
    const backendValue = values[oldFieldValue]; // keep old backend value
    delete values[oldFieldValue];
    values[newFieldValue] = backendValue;

    // update displayCampaignValues as well
    if (fieldDoc.displayCampaignValues?.[oldFieldValue]) {
      fieldDoc.displayCampaignValues[newFieldValue] = {
        ...fieldDoc.displayCampaignValues[oldFieldValue],
        name: displayName, // update display name
      };
      if (oldFieldValue !== newFieldValue) {
        delete fieldDoc.displayCampaignValues[oldFieldValue];
      }
    }

    fieldDoc.markModified("campaignValues");
    fieldDoc.markModified("displayCampaignValues");
    return fieldDoc.save();
  }


  return fieldDoc;
};

export const updateFieldDescription = async (req: AuthenticatedRequest) => {
  let { fieldName, description } = req.query;

  if (fieldMetaDataMapper[fieldName as string]) {
    fieldName = fieldMetaDataMapper[fieldName as string];
  };

  const fieldDoc = await campaignMetaDetailsModel.findOneAndUpdate(
    { field: fieldName },
    {
      $set: { description },
    },
    { new: true }
  );

  if (!fieldDoc) {
    throw new AppError(error.CAMPAIGN_FIELD_NOT_FOUND);
  }

  return fieldDoc
}

async function handleArrayDependencyRemove(data: any): Promise<any> {
  const { fieldDoc, fieldName, fieldValue, dependentField } = data;
  if (dependentField) {
    await campaignMetaDetailsModel.findOneAndUpdate(
      {
        field: fieldDoc.dependency,
        [`campaignValues.${dependentField}`]: { $exists: true },
      },
      {
        $pull: {
          [`campaignValues.${dependentField}`]: fieldValue,
        },
        $unset: {
          [`displayCampaignValues.${dependentField}.${fieldValue}`]: '',
        },
      },
      { new: true },
    );
  } else {
    await campaignMetaDetailsModel.findOneAndUpdate(
      {
        field: fieldDoc.dependency,
        [`campaignValues.${fieldValue}`]: { $exists: true },
      },
      {
        $unset: {
          [`displayCampaignValues.${fieldValue}`]: '',
        },
      },
      { new: true },
    );
  }
  if (Array.isArray(fieldDoc.campaignValues)) {
    return campaignMetaDetailsModel.findOneAndUpdate(
      { field: fieldName },
      {
        $pull: { campaignValues: fieldValue },
        $unset: {
          [`displayCampaignValues.${fieldValue}`]: '',
        },
      },
      { new: true },
    );
  } else {
    return campaignMetaDetailsModel.findOneAndUpdate(
      {
        field: fieldName,
        [`campaignValues.${fieldValue}`]: { $exists: true },
      },
      {
        $unset: {
          [`campaignValues.${fieldValue}`]: '',
          [`displayCampaignValues.${fieldValue}`]: '',
        },
      },
      { new: true },
    );
  }
}

async function handleObjectDependencyRemove(data: any) {
  const { fieldDoc, fieldName, fieldValue, dependentField, displayName } = data;
  if (dependentField) {
    await campaignMetaDetailsModel.findOneAndUpdate(
      {
        field: fieldDoc.dependency,
        [`campaignValues.${dependentField}.${fieldValue}`]: { $exists: true },
      },
      {
        $unset: {
          [`campaignValues.${dependentField}.${fieldValue}`]: '', // Empty object
          [`displayCampaignValues.${dependentField}.${displayName}`]: '', // Empty object
        },
      },
      {
        new: true,
      },
    );
  } else {
    await campaignMetaDetailsModel.findOneAndUpdate(
      { field: fieldDoc.dependency, [`campaignValues.${fieldValue}`]: { $exists: true } },
      {
        $unset: {
          [`campaignValues.${fieldValue}`]: '',
        },
      },
    );
  }

  if (Array.isArray(fieldDoc.campaignValues)) {
    return campaignMetaDetailsModel.findOneAndUpdate(
      { field: fieldName },
      {
        $pull: { campaignValues: fieldValue },
        $unset: { [`displayCampaignValues.${fieldValue}`]: '' },
      },
      { new: true },
    );
  } else {
    return campaignMetaDetailsModel.findOneAndUpdate(
      { field: fieldName, [`campaignValues.${fieldValue}`]: { $exists: true } },
      {
        $unset: { [`campaignValues.${fieldValue}`]: '', [`displayCampaignValues.${fieldValue}`]: '' },
      },
      { new: true },
    );
  }
}

export const deleteKeyInField = async (req: AuthenticatedRequest) => {
  try {
    const { fieldName } = req.query;
    const { fieldValue, backendValue, dependentField, canvasType, isCanvasOnlyDeleted } = req.body;
    if (fieldName === 'Tactic Subtype' && canvasType) {
      const deleteCanvas = await deleteTacticCanvas({ fieldValue, canvasType })
      if (isCanvasOnlyDeleted) {
        return deleteCanvas;
      }
    }
    const fieldDoc = await campaignMetaField.findOne({ field: fieldName });
    const isArrayCampaignValues = Array.isArray(fieldDoc?.campaignValues);
    if (!!isArrayCampaignValues) {
      if (fieldMetaDataMapper[fieldName as string]) {
        const campaignDependency = fieldMetaDataMapper[fieldName as string];
        const campaignMetaFields = await campaignMetaField.findOne({
          field: campaignDependency,
          $or: [
            { [`campaignValues.${dependentField}.${fieldValue}`]: { $exists: true } },

            { [`campaignValues.${dependentField}`]: fieldValue }
          ]
        });
        if (!campaignMetaFields) {
          throw new AppError(error.CAMAPAIGN_FIELD_VALUE_NOT_EXISTS);
        }
      } else {
        const campaignMetaFields = await campaignMetaField.findOne({
          field: fieldName,
          campaignValues: { $in: [fieldValue] },
        });
        if (!campaignMetaFields) {
          throw new AppError(error.CAMAPAIGN_FIELD_VALUE_NOT_EXISTS);
        }
      }
    } else {
      if (fieldMetaDataMapper[fieldName as string]) {
        const campaignDependency = fieldMetaDataMapper[fieldName as string];
        const campaignMetaFields = await campaignMetaField.findOne({
          field: campaignDependency,
          [`campaignValues.${dependentField}.${fieldValue}`]: { $exists: true }
        });

        if (!campaignMetaFields) {
          throw new AppError(error.CAMAPAIGN_FIELD_VALUE_NOT_EXISTS);
        }
      }
    }
    // Dependency case
    if (fieldDoc?.dependency) {
      const dependencyField = await campaignMetaField.findOne({ field: fieldDoc?.dependency });
      const depValues = Object.values(dependencyField?.campaignValues || {});
      const isArrayBased = depValues.length > 0 && Array.isArray(depValues[0]);
      const data = { fieldDoc, fieldName, fieldValue, dependentField, backendValue };
      return isArrayBased ? handleArrayDependencyRemove(data) : handleObjectDependencyRemove(data);
    } else {
      if (isArrayCampaignValues) {
        return campaignMetaDetailsModel.findOneAndUpdate(
          { field: fieldName },
          {
            $pull: { campaignValues: fieldValue },
            $unset: {
              [`displayCampaignValues.${fieldValue}`]: '',
            },
          },
          { new: true },
        );
      } else {
        return campaignMetaDetailsModel.findOneAndUpdate(
          { field: fieldName, [`campaignValues.${fieldValue}`]: { $exists: false } },
          {
            $unset: { [`campaignValues.${fieldValue}`]: '', [`displayCampaignValues.${fieldValue}`]: '' },
          },
          { new: true },
        );
      }
    }
  } catch (err: any) {
    throw new AppError({
      message: err.message,
      httpCode: StatusCodes.BAD_REQUEST,
      customErrorCode: 400,
    });
  }
};

export const updateTacticCanvas = async ({ oldFieldValue, canvasObj }: { oldFieldValue: string, canvasObj: any[] }) => {
  const updated = await campaignMetaDetailsModel.findOneAndUpdate(
    { field: "Tactic Subtype", [`campaignValues.${oldFieldValue}`]: { $exists: true } },
    {
      $set: {
        [`campaignValues.${oldFieldValue}.canvases`]: canvasObj
      }
    },
    { new: true }
  );

  if (!updated) {
    throw new AppError(error.CAMPAIGN_FIELD_NOT_FOUND);
  }

  return updated;
};

export const deleteTacticCanvas = async ({ fieldValue, canvasType }: { fieldValue: string, canvasType: string }) => {

  const isTacticSubTypeExist = await campaignMetaDetailsModel.findOne({ field: 'Tactic Subtype', [`campaignValues.${fieldValue}`]: { $exists: true } });
  if (!isTacticSubTypeExist) {
    throw new AppError(error.CAMPAIGN_FIELD_NOT_FOUND);
  }

  return campaignMetaDetailsModel.updateOne(
    { field: 'Tactic Subtype', [`campaignValues.${fieldValue}.canvases.type`]: canvasType },
    { $pull: { [`campaignValues.${fieldValue}.canvases`]: { type: canvasType } } }
  );
};

export const fetchAndSyncUpdatedCampaignsFromEloqua = async () => {
  try {
    const adminSyncDetails = await adminModel.findOneAndUpdate({}, { $set: { lastTriggeredAt: new Date(), syncStatus: 'in-progress' } }, { upsert: true });
    const configDetails = getEloquaAxiosConfig(config.eloqua_user, config.eloqua_pass);

    const lastSync: Date = new Date(adminSyncDetails?.lastSyncAt as Date);
    const lastSyncEpoch: number = Math.floor(lastSync.getTime() / 1000);

    // 1. Fetch details of every field;
    const metaRes = await axios.get(
      `${config.eloqua_site}/assets/campaigns?lastUpdatedAt=${lastSyncEpoch}&depth=complete`,
      configDetails,
    );

    await adminModel.findOneAndUpdate(
      {},
      { $set: { lastSyncAt: new Date(), syncStatus: "completed" } },
      { new: true }
    );

    const campaignsFromEloqua = metaRes.data?.elements || [];
    const syncTime = new Date();
    logger.info('campaignsFromEloqua-###', campaignsFromEloqua.length)


    if (!campaignsFromEloqua.length) {
      logger.info("No updated Eloqua campaigns found.");
      await sendSyncConfirmationMail(syncTime, null);
      return;
    }

    // Sync campaigns into DB
    const campaignDetails = await updateEloquaCampaignInward(campaignsFromEloqua);

    logger.info(`${campaignsFromEloqua.length} campaigns synced from Eloqua.`);

    // Always send confirmation mail
    await sendSyncConfirmationMail(syncTime, campaignDetails as any);

  } catch (err: any) {
    await adminModel.findOneAndUpdate({}, { $set: { syncStatus: "failed" } });

    await mailerService.sendEmailWhenSyncFailed(err);

    throw new AppError({
      customErrorCode: err.response?.status,
      message: eloquaResposeMessage(err),
      httpCode: err.response?.status,
    });
  }
};

export const updateEloquaCampaignInward = async (metaCampaignDetails: any) => {
  try {
    const collectFieldIds = [...new Set(metaCampaignDetails.flatMap((campaign: any) => (campaign.fieldValues ? campaign.fieldValues.map((fv: any) => fv.id) : [])))];

    const fieldDocs = await campaignFieldModel
      .find({ campaignFieldId: { $in: collectFieldIds } })
      .select('campaignFieldId campaignFieldName').lean();

    const idToNameMap = fieldDocs.reduce((acc: any, doc: any) => {
      acc[doc.campaignFieldId] = doc.campaignFieldName;
      return acc;
    }, {});

    const batchSize = 50;
    const concurrencyLimit = 5;
    const limit = pLimit(concurrencyLimit);

    const allMapperData: any[] = [];

    for (let i = 0; i < metaCampaignDetails.length; i += batchSize) {
      const batch = metaCampaignDetails.slice(i, i + batchSize);

      const batchResults = await Promise.all(
        batch.map((campaign: any) =>
          limit(async () => {
            try {
              if (campaign.fieldValues) {
                campaign.fieldValues = campaign.fieldValues.reduce((acc: any, fv: any) => {
                  const name = idToNameMap[fv.id];
                  if (name) acc[name] = fv.value;
                  return acc;
                }, {});
              }

              const mapperData = inwardCampaignMapper(campaign);
              await campaignModel.findOneAndUpdate(
                { campaignEloquaId: mapperData.campaignId },
                { $set: mapperData },
                { upsert: true }
              );

              return mapperData;
            } catch (err) {
              logger.error(`Error updating campaign ${campaign.id}:`, err);
              return null;
            }
          })
        )
      );

      allMapperData.push(...batchResults);
    }

    return allMapperData.filter(Boolean);

  } catch (err) {
    logger.error('Error in updateEloquaCampaignInward:', err);
    return [];
  }
};

function inwardCampaignMapper(campaign: any) {
  return {
    campaignId: campaign?.id,
    campaignName: campaign?.name,
    campaignEloquaStatus: campaign?.currentStatus,
    primaryCampaign: campaign?.fieldValues ? campaign?.fieldValues['Primary Campaign'] : '',
    topic: campaign?.fieldValues ? campaign?.fieldValues['Topic'] : '',
    parentProgram: campaign?.fieldValues ? campaign?.fieldValues['Parent Program'] : '',
    offerType: campaign?.fieldValues ? campaign?.fieldValues['Offer Type'] : '',
    offerSubType: campaign?.fieldValues ? campaign?.fieldValues['Offer Sub-type'] : '',
    programFamily: campaign?.fieldValues ? campaign?.fieldValues['Program Family'] : '',
    location: {
      region: campaign?.region,
      country: campaign?.fieldValues ? campaign?.fieldValues['Target Countries'] : '',
    },
    ...(campaign?.fieldValues && campaign?.fieldValues['Event Start Date'] && {
      eventStartDate: new Date(campaign?.fieldValues['Event Start Date'] * 1000).toISOString(),
    }),
    ...(campaign?.fieldValues && campaign?.fieldValues['Event End Date'] && {
      eventEndDate: new Date(campaign?.fieldValues['Event End Date'] * 1000).toISOString(),
    }),
    ...(campaign?.fieldValues && campaign?.fieldValues['Event Location (City, State)'] && {
      eventLocation: campaign.fieldValues['Event Location (City, State)'],
    }),
    ...(campaign?.fieldValues && campaign.fieldValues['Languages used in Campaign'] && {
      languageUsed: campaign?.fieldValues['Languages used in Campaign'],
    }),
    ...(campaign?.fieldValues && campaign?.startAt && { plannedStartDate: new Date(campaign.startAt * 1000).toISOString() }),
    ...(campaign?.fieldValues && campaign?.fieldValues['Tactic'] && { tactic: campaign.fieldValues['Tactic'].split('-')[0] }),
    ...(campaign?.fieldValues && campaign?.fieldValues['Tactic'] && { tacticSubType: campaign.fieldValues['Tactic'] }),
    ...(campaign?.fieldValues && campaign?.endAt && {
      campaignEndDate: new Date(campaign.endAt * 1000).toISOString(),
    }),
    campaignSummary: campaign?.description,
    customerViewableCampName: campaign?.fieldValues ? campaign?.fieldValues['Customer viewable Camp Name'] : '',
    routingInstructions: campaign?.fieldValues ? campaign?.fieldValues['Routing Instructions'] : '',
    campaignServices: campaign?.fieldValues ? campaign?.fieldValues['Campaign: Services'] : '',
    campaignSoftware: campaign?.fieldValues ? campaign?.fieldValues['Campaign: Software'] : '',
    funnelType: campaign?.fieldValues ? campaign?.fieldValues['Funnel Type'] : '',
    ...(campaign?.fieldValues && campaign?.fieldValues['Email Group'] && { emailGroup: campaign.fieldValues['Email Group'] }),
    mimUser: campaign?.fieldValues ? campaign?.fieldValues['MIM User'] : '',
    marcomLead: campaign?.fieldValues ? campaign?.fieldValues['Marcom / Implementation Lead'] : '',
    programImplementation: campaign?.fieldValues ? campaign?.fieldValues['Program Implementation'] : '',
    primarySalesChannel: campaign?.fieldValues ? campaign?.fieldValues['Primary Sales Channel'] : '',
    campaignProductSubtype: campaign?.fieldValues ? campaign?.fieldValues['Product / Industry Subcategory'] : '',
    campaignProduct: campaign?.fieldValues ? campaign?.fieldValues['Campaign: Product'] : '',
    product: campaign?.product || '',
  };
}

// function convertDateFormat(dateString: string) {
//   if (!dateString) return undefined;
//   const date = new Date(Number(dateString) * 1000);
//   return date.toISOString();
// }

export const syncEloquaCampaign = async () => {
  const currentTime = new Date();
  const adminConfig = await adminModel.findOne({}).lean();

  const lastSyncAt = new Date(adminConfig?.lastSyncAt as Date);

  const diffMs = currentTime.getTime() - lastSyncAt.getTime();
  const diffMinutes = diffMs / (1000 * 60);

  if (diffMinutes <= 10) {
    throw new AppError(error.SYNC_TRIGGERED_BEFORE_TEN_MINUTES);
  };

  if (adminConfig?.syncStatus === 'in-progress') {
    throw new AppError(error.SYNC_INPROGRESS);
  };

  await fetchAndSyncUpdatedCampaignsFromEloqua();
};

export const fetchParentProgramTactics = async (req: AuthenticatedRequest) => {
  const user = req.user as IUser;
  const payload = {
    ...(['admin', 'manager'].includes(user.role)
      ? {} : { userId: user._id }),
    parentProgram: req.query.parentProgram
  };
  const campaignFetch = await campaignModel.find(payload);
  if (!campaignFetch.length) {
    throw new AppError(error.CAMPAIGN_NOT_EXISTS_REQUEST)
  }

  return [...new Set(campaignFetch.map((campaign: any) => campaign.tacticSubType))];
};

export const fetchDuplicateCampaign = async (req: AuthenticatedRequest) => {
  const user = req.user as IUser;
  const campaignId = req.query.campaignId as string;
  const payload = {
    ...(['admin', 'manager'].includes(user.role)
      ? {} : { userId: user._id }),
    campaignId
  };
  const campaignDetail = await campaignModel.findOne(payload);
  if (!campaignDetail) {
    throw new AppError(errorConstants.CAMPAIGN_NOT_EXISTS);
  };

  const duplicateCampaign = await campaignModel.find({ campaignName: campaignDetail?.campaignName, _id: { $ne: campaignId }, });


  return duplicateCampaign;
};

export const sendSyncConfirmationMail = async (syncTime: Date, campaignsFromEloqua: ICampaign[] | null) => {
  const adminDetails = await userModel.find({
    role: "admin", isDeleted: false,
    isAccepted: true,
  }).lean();

  if (!adminDetails.length) {
    logger.warn("No active admin found for sending sync confirmation emails.");
    return;
  }
  const formattedSyncTime = formatReadableDateTime(syncTime);
  const user = { role: "admin" };
  let spreadsheetBuffer: Buffer | null = null;
  let sanitizedSyncTime = '';
  const timezone = Intl.DateTimeFormat().resolvedOptions().timeZone;

  if (campaignsFromEloqua && campaignsFromEloqua.length > 0) {
    sanitizedSyncTime = formattedSyncTime.replace(/[\/:,]/g, "-");
    spreadsheetBuffer = await generateexcelSpreadsheet(campaignsFromEloqua, user);
  }

  const commonEmailData = {
    subject: `Data Sync with Eloqua Completed on ${formattedSyncTime} (${timezone})`,
    syncTime: formattedSyncTime,
    dashboardLink: `${config.frontendBaseUrl}/#/dashboard-route`,
    HTMLtemplate: "eloqua-sync-completed.ejs.html",
    timezone,
    attachments: spreadsheetBuffer
      ? [
        {
          filename: `Eloqua-Campaigns-${sanitizedSyncTime}.xlsx`,
          content: spreadsheetBuffer,
          contentType:
            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        },
      ]
      : [],
  };

  // await Promise.all(
  //   adminDetails.map(async (admin) => {
  //     const emailPayload = {
  //       ...commonEmailData,
  //       name: `${admin.firstName} ${admin.lastName}`,
  //       email: admin.email,
  //     };

  //     await emailQueue.add("send-email", emailPayload, {
  //       jobId: `eloqua-sync-${uuidv4()}`,
  //       removeOnComplete: true,
  //       removeOnFail: true,
  //       attempts: 3,
  //       backoff: { type: "exponential", delay: 2000 },
  //     });

  //     logger.info(`Sync confirmation email queued for ${admin.email}`);
  //   })
  // );
  for (const admin of adminDetails) {
    const emailPayload = { ...commonEmailData, name: `${admin.firstName} ${admin.lastName}`, email: admin.email };
    await emailQueue.add("send-email", emailPayload, {
      jobId: `eloqua-sync-${uuidv4()}`,
      removeOnComplete: true,
      removeOnFail: true,
      attempts: 3,
      backoff: { type: "exponential", delay: 2000 },
    });
    logger.info(`Queued email for ${admin.email}`);
  }
};

export const generateexcelSpreadsheet = async (campaignsFromEloqua: any[], _user: any) => {
  try {

    const workbook = new ExcelJS.Workbook();
    const worksheet = workbook.addWorksheet("Campaigns");

    worksheet.columns = [
      { header: "Campaign Id", key: "campaignId", width: 30 },
      { header: "Campaign Name", key: "campaignName", width: 80 },
      { header: "Primary Campaign", key: "primaryCampaign", width: 30 },
      { header: "Topic", key: "topic", width: 30 },
      { header: "Parent Program", key: "parentProgramDescriptor", width: 40 },
      { header: "Offer Type", key: "offerType", width: 25 },
      { header: "Offer Sub-type", key: "offerSubType", width: 25 },
      { header: "Program Family", key: "programFamily", width: 25 },
      { header: "Region", key: "region", width: 20 },
      { header: "Country", key: "country", width: 25 },
      { header: "Event Start Date", key: "eventStartDate", width: 30 },
      { header: "Event End Date", key: "eventEndDate", width: 30 },
      { header: "Event Location", key: "eventLocation", width: 40 },
      { header: "Language Used", key: "languageUsed", width: 25 },
      { header: "Planned Start Date", key: "plannedStartDate", width: 30 },
      { header: "Email Specialist", key: "emailSpecialist", width: 30 },
      { header: "Webinar Specialist", key: "webinarSpecialist", width: 30 },
      { header: "Website Link", key: "webSiteLink", width: 40 },
      { header: "Tactic", key: "tactic", width: 40 },
      { header: "Tactic Sub-type", key: "tacticSubType", width: 40 },
      { header: "Campaign End Date", key: "campaignEndDate", width: 30 },
      { header: "Campaign Summary", key: "campaignSummary", width: 60 },
      { header: "Customer Viewable Camp Name", key: "customerViewableCampName", width: 40 },
      { header: "Routing Instructions", key: "routingInstructions", width: 40 },
      { header: "Campaign Services", key: "campaignServices", width: 30 },
      { header: "Campaign Software", key: "campaignSoftware", width: 30 },
      { header: "Funnel Type", key: "funnelType", width: 25 },
      { header: "Email Group", key: "emailGroup", width: 25 },
      { header: "MIM User", key: "mimUser", width: 25 },
      { header: "Marcom Lead", key: "marcomLead", width: 30 },
      { header: "Program Implementation", key: "programImplementation", width: 30 },
      { header: "Primary Sales Channel", key: "primarySalesChannel", width: 30 },
      { header: "Campaign Product Subtype", key: "campaignProductSubtype", width: 40 },
      { header: "Campaign Product", key: "campaignProduct", width: 40 },
      { header: "Product", key: "product", width: 30 },
      { header: "Eloqua Campaign Status", key: "campaignEloquaStatus", width: 25 }
    ];

    campaignsFromEloqua.forEach((c: any) => {
      worksheet.addRow({
        campaignId: c?.campaignId,
        campaignName: c?.campaignName,
        primaryCampaign: c?.primaryCampaign,
        topic: c?.topic,
        parentProgramDescriptor: c?.parentProgramDescriptor,
        offerType: c?.offerType,
        offerSubType: c?.offerSubType,
        programFamily: c?.programFamily,
        region: c?.location?.region,
        country: c?.location?.country,
        eventStartDate: c?.eventStartDate,
        eventEndDate: c?.eventEndDate,
        eventLocation: c?.eventLocation,
        languageUsed: c?.languageUsed,
        plannedStartDate: c?.plannedStartDate,
        emailSpecialist: c?.emailSpecialist,
        webinarSpecialist: c?.webinarSpecialist,
        webSiteLink: c?.webSiteLink,
        tactic: c?.tactic,
        tacticSubType: c?.tacticSubType,
        campaignEndDate: c?.campaignEndDate,
        campaignSummary: c?.campaignSummary,
        customerViewableCampName: c?.customerViewableCampName,
        routingInstructions: c?.routingInstructions,
        campaignServices: c?.campaignServices,
        campaignSoftware: c?.campaignSoftware,
        funnelType: c?.funnelType,
        emailGroup: c?.emailGroup,
        mimUser: c?.mimUser,
        marcomLead: c?.marcomLead,
        programImplementation: c?.programImplementation,
        primarySalesChannel: c?.primarySalesChannel,
        campaignProductSubtype: c?.campaignProductSubtype,
        campaignProduct: c?.campaignProduct,
        product: c?.product,
        campaignEloquaStatus: c?.currentStatus
      });
    });
    const arrayBuffer = await workbook.xlsx.writeBuffer();
    return Buffer.from(arrayBuffer);
  }
  catch (err) {
    logger.error("Error generating Excel:", err);
    return null;
  }

};

export const formatReadableDateTime = (value: Date): string => {
  const date = new Date(value);

  return date.toLocaleString("en-US", {
    year: "numeric",
    month: "numeric",
    day: "numeric",
    hour: "numeric",
    minute: "numeric",
    second: "numeric",
    hour12: true,
  });
};


export const generateCampaignSpreadsheet = async (campaigns: any) => {
  const workbook = new ExcelJS.Workbook();
  const worksheet = workbook.addWorksheet('Campaigns');

  worksheet.columns = [
    { header: 'Campaign Name', key: 'campaignName', width: 40 },
    { header: 'Topic', key: 'topic', width: 30 },
    { header: 'Fiscal Year', key: 'fiscalYear', width: 15 },
    { header: 'Region', key: 'region', width: 20 },
    { header: 'Country', key: 'country', width: 20 },
    { header: 'Primary Campaign', key: 'primaryCampaign', width: 30 },
    { header: 'Parent Program', key: 'parentProgram', width: 40 },
    { header: 'Program Family', key: 'programFamily', width: 25 },
    { header: 'Program Implementation', key: 'programImplementation', width: 25 },
    { header: 'Audience', key: 'audience', width: 25 },
    { header: 'Marcom Lead', key: 'marcomLead', width: 25 },
    { header: 'Email Group', key: 'emailGroup', width: 20 },
    { header: 'Tactic', key: 'tactic', width: 30 },
    { header: 'Tactic SubType', key: 'tacticSubType', width: 40 },
    { header: 'Status', key: 'status', width: 20 },
    { header: 'Draft Id', key: 'draftId', width: 25 },
    { header: 'Asset Type', key: 'assetType', width: 20 },
    { header: 'Funnel Type', key: 'funnelType', width: 20 },
    { header: 'Offer Type', key: 'offerType', width: 20 },
    { header: 'Offer SubType', key: 'offerSubType', width: 20 },
    { header: 'Customer Viewable Name', key: 'customerViewableCampName', width: 40 },
    { header: 'Campaign Summary', key: 'campaignSummary', width: 50 },
    { header: 'Campaign Product', key: 'campaignProduct', width: 25 },
    { header: 'Campaign Product Subtype', key: 'campaignProductSubtype', width: 25 },
    { header: 'Campaign Services', key: 'campaignServices', width: 25 },
    { header: 'Campaign Software', key: 'campaignSoftware', width: 25 },
    { header: 'Planned Start Date', key: 'plannedStartDate', width: 20 },
    { header: 'Campaign End Date', key: 'campaignEndDate', width: 20 },
    { header: 'Primary Sales Channel', key: 'primarySalesChannel', width: 30 },
    { header: 'Product', key: 'product', width: 30 },
    { header: 'Reason', key: 'reason', width: 30 },
    { header: 'Review By', key: 'reviewBy', width: 30 },
    { header: 'Webinar Specialist', key: 'webinarSpecialist', width: 30 },
    { header: 'Email Specialist', key: 'emailSpecialist', width: 30 },
    { header: 'Additional Campaign Descriptor', key: 'additionalCampaignDescriptor', width: 40 },
    { header: 'Routing Instructions', key: 'routingInstructions', width: 40 },
  ];

  campaigns.forEach((campaigns: any) => {
    worksheet.addRow({
      campaignName: campaigns?.campaignName,
      topic: campaigns?.topic,
      fiscalYear: campaigns?.fiscalYear,
      region: campaigns?.location?.region,
      country: campaigns?.location?.country,
      primaryCampaign: campaigns?.primaryCampaign,
      parentProgram: campaigns?.parentProgram,
      programFamily: campaigns?.programFamily,
      programImplementation: campaigns?.programImplementation,
      audience: campaigns?.audience,
      marcomLead: campaigns?.marcomLead,
      emailGroup: campaigns?.emailGroup,
      tactic: campaigns?.tactic,
      tacticSubType: campaigns?.tacticSubType,
      status: campaigns?.status,
      draftId: campaigns?.draftId,
      assetType: campaigns?.assetType,
      funnelType: campaigns?.funnelType,
      offerType: campaigns?.offerType,
      offerSubType: campaigns?.offerSubType,
      customerViewableCampName: campaigns?.customerViewableCampName,
      campaignSummary: campaigns?.campaignSummary,
      campaignProduct: campaigns?.campaignProduct,
      campaignProductSubtype: campaigns?.campaignProductSubtype,
      campaignServices: campaigns?.campaignServices,
      campaignSoftware: campaigns?.campaignSoftware,
      plannedStartDate: campaigns?.plannedStartDate,
      campaignEndDate: campaigns?.campaignEndDate,
      primarySalesChannel: campaigns?.primarySalesChannel,
      product: campaigns?.product,
      reason: campaigns?.reason,
      reviewBy: campaigns?.reviewBy,
      webinarSpecialist: campaigns?.webinarSpecialist,
      emailSpecialist: campaigns?.emailSpecialist,
      additionalCampaignDescriptor: campaigns?.additionalCampaignDescriptor,
      routingInstructions: campaigns?.routingInstructions,
    });

  });
  const arrayBuffer = await workbook.xlsx.writeBuffer();
  return Buffer.from(arrayBuffer);
}
