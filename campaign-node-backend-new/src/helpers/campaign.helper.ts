import { campaignTableTemplate } from '../constants/campaign-mapper';
import { IUser } from '../interfaces/user.interface';
import { User as userModel } from '../models/user.model';
import { campaign as campaignModel } from '../models/campaign.model';
import { AuthenticatedRequest } from '../interfaces/auth.interface';
import {
  campaignMetaField as campaignMetaDetailsModel,
  campaignMetaField,
} from '../models/campaignMetadataValues.model';
import { ICampaign } from '../interfaces/campaign.interface';


const EVENT_TACTICS = ['Keysight Event', 'Partner Event', 'Third Party Event'];

export const getReviewerIds = async (input: ICampaign | ICampaign[]) => {
  if (Array.isArray(input)) {
    const orConditions: any = input.map((tr) => ({
      isDeleted: false, isAccepted: true,
      role: 'manager',
      regionalTacticsDetails: {
        $elemMatch: {
          tactic: tr.tactic,
          ...(tr.location.region ? { region: tr.location.region } : {}),
        },
      },
    }));

    // Always include admins
    orConditions.push({
      role: 'admin', isDeleted: false, isAccepted: true,
    });

    return userModel.find({ $or: orConditions });
  }
  const reviewers: IUser[] = await userModel.find({
    isDeleted: false, isAccepted: true,
    $or: [{
      role: 'manager',
      regionalTacticsDetails: {
        $elemMatch: {
          tactic: input.tacticSubType,
          region: input.location.region
        }
      }
    }, { role: 'admin' }],
  });
  return reviewers;
};

// export function generateTableHtml(campaignDetails: Record<string, any>[]): string {
//   // const selectedFields = [
//   //   "primaryCampaign",
//   //   "topic",
//   //   "numberOfTouches",
//   //   "tacticSubType",
//   //   "region",
//   //   "country",
//   //   "parentProgram",
//   //   "emailGroup",
//   //   "offerType",
//   //   "campaignName"
//   // ];
//   const selectedFields = [
//     "tactic",
//     "tacticSubType",
//     "campaignName",
//     "region",
//     "primaryCampaign",
//     "topic",
//     "offerType",
//     "offerSubType",
//     "plannedStartDate",
//     "campaignEndDate"
//   ];

//   let html = '<table style="width:100%; border-collapse: collapse;">';

//   // Table Header
//   html += "<thead><tr>";
//   for (const key of selectedFields) {
//     const heading = campaignTableTemplate[key] || key;
//     html += `<th style="border:1px solid #ddd; padding:8px; text-align:left;">${heading}</th>`;
//   }
//   html += "</tr></thead>";

//   // Table Body
//   html += "<tbody>";
//   for (const campaign of campaignDetails) {
//     html += "<tr>";
//     for (const key of selectedFields) {
//       html += `<td style="border:1px solid #ddd; padding:8px;">${key === "region"
//         ? campaign.location?.region ?? ""
//         : key === "country"
//           ? campaign.location?.country ?? ""
//           : campaign[key] ?? ""}</td>`;
//     }
//     html += "</tr>";
//   }
//   html += "</tbody>";

//   html += "</table>";
//   return html;
// }

export function generateTableHtml(campaignDetails: Record<string, any>[]): string {

  const selectedFields = [
    "tactic",
    "tacticSubType",
    "campaignName",
    "region",
    "primaryCampaign",
    "topic",
    "offerType",
    "offerSubType",
    "plannedStartDate",
    "campaignEndDate"
  ];

  // Inline CSS for Outlook-safe rendering
  const thStyle = "background:#f5f5f5; border:1px solid #dcdcdc; padding:9px; text-align:left; font-weight:bold;";
  const tdStyle = "border:1px solid #dcdcdc; padding:9px; text-align:left;";
  const tableStyle = "width:100%; border-collapse:collapse; font-size:14px;";

  let html = `<table style="${tableStyle}">`;

  // Table Header
  html += `<tr>`;
  for (const key of selectedFields) {
    const heading = campaignTableTemplate[key] || key;
    html += `<th style="${thStyle}">${heading}</th>`;
  }
  html += `</tr>`;

  // Table Body
  for (const campaign of campaignDetails) {
    html += `<tr>`;
    for (const key of selectedFields) {
      const cellValue =
        key === "region"
          ? campaign.location?.region ?? ""
          : key === "country"
            ? campaign.location?.country ?? ""
            : campaign[key] ?? "";
      html += `<td style="${tdStyle}">${cellValue}</td>`;
    }
    html += `</tr>`;
  }

  html += `</table>`;
  return html;
}


export const addTouchesReversal = async (campaignName: string, draftId: string, tacticSubType: string) => {
  const campaignQuery = campaignName.split('_');
  const campaignDetails = await campaignModel.find({ draftId, tacticSubType }).select('campaignName campaignPreview');
  const targetTNum = parseInt(campaignQuery[campaignQuery.length - 1].slice(1), 10);
  const campaignsToShift = campaignDetails
    .reduce((acc, campaign) => {
      const match = campaign.campaignName.match(/_T(\d+)$/);
      if (!match) return acc;

      const tNum = parseInt(match[1], 10);
      if (tNum > targetTNum) {
        acc.push({ ...campaign.toObject(), tNum });
      }
      return acc;
    }, [] as any[])
    .sort((a, b) => a.tNum - b.tNum);
  for (const campaign of campaignsToShift) {
    const newTNum = campaign.tNum - 1;
    const newCampaignName = campaign.campaignName.replace(/_T\d+$/, `_T${newTNum}`);
    const campaignPreview = campaign.campaignPreview.replace(/_T\d+$/, `_T${newTNum}`)
    await campaignModel.updateOne({ _id: campaign._id }, { $set: { campaignName: newCampaignName, campaignPreview } });
  }
};

export const filterAndQueryParser = (req: AuthenticatedRequest, statusQuery: any, userId: string): any => {
  const {
    startDate,
    endDate,
    parentProgram,
    tacticSubType,
    campaignId,
    page,
    limit,
    primaryCampaign,
    topic,
    tactic,
    tacticSubTypeFilter,
    regionFilter,
    countryFilter,
  } = req.query;

  const start = startDate ? new Date(startDate as string) : null;
  const end = endDate ? new Date(endDate as string) : null;

  const filter = {
    ...statusQuery,
    ...(userId && { userId }),
    ...(start &&
      end && {
      plannedStartDate: {
        $gte: start,
        $lt: new Date(end.setDate(end.getDate() + 1)),
      },
    }),
    ...(campaignId && { _id: campaignId }),
    ...(parentProgram && tacticSubType && { parentProgram, tacticSubType }),
    ...(parentProgram && { parentProgram }),
    ...(primaryCampaign && { primaryCampaign }),
    ...(topic && { topic }),
    ...(tactic && { tactic }),
    ...(tacticSubTypeFilter && { tacticSubType: tacticSubTypeFilter }),
    ...(regionFilter && { 'location.region': regionFilter }),
    ...(countryFilter && { 'location.country': countryFilter }),
  };

  const options = {
    page: parseInt(page as string),
    limit: parseInt(limit as string) || 20,
    sort: { createdAt: -1 }, // Sorting by creation date
  };

  return {
    filter,
    options,
  };
};

export const generateCampaignName = async (campaign: Record<string, any>): Promise<Record<string, any>> => {
  const {
    primaryCampaign,
    topic,
    parentProgramDescriptor,
    additionalCampaignDescriptor,
    tacticSubType,
    country,
    region,
    fiscalYear,
    offerType,
  } = campaign;

  const campaignMetaNames = await campaignMetaDetailsModel
    .find()
    .select({ field: 1, campaignValues: 1, _id: 0 })
    .lean();

  const maps: Record<string, Record<string, any>> = {};

  for (const meta of campaignMetaNames) {
    maps[meta.field] = meta.campaignValues;
  }
  const mappedPrimary = maps['Primary Campaign']?.[primaryCampaign!] ?? formatDescriptor(primaryCampaign!);
  const mappedTopic = maps['Topic']?.[topic!] ?? formatDescriptor(topic!);
  const mappedTactics = maps['Tactic Subtype']?.[tacticSubType]?.name ?? formatDescriptor(tacticSubType);
  const mappedCountryString = maps['Country']?.[country!] ?? formatDescriptor(country!);
  const mappedOfferType = maps['Offer Type']?.[offerType!] ?? formatDescriptor(offerType!);

  const baseParts = [
    fiscalYear,
    mappedPrimary,
    mappedTopic,
    formatDescriptor(parentProgramDescriptor!),
    ...(additionalCampaignDescriptor ? [formatDescriptor(additionalCampaignDescriptor)] : ['*']),
    region,
    mappedCountryString,
    ...(offerType ? [mappedOfferType] : ['*']),
    mappedTactics,
    'CMP',
  ];

  let index: number = 4;

  return {
    parentProgram: baseParts.slice(0, index).filter(Boolean).join('_').toUpperCase(),
    campaignName: baseParts.filter(Boolean).join('_').toUpperCase(),
    maps,
  };
};


export const getFiscalYear = (tactic: string, campaign: any): string => {
  const dateField = (EVENT_TACTICS.includes(tactic.trim()) ? campaign.eventStartDate : campaign.plannedStartDate) || new Date();
  const date = new Date(dateField);
  const year = date.getFullYear();
  const month = date.getMonth() + 1; // 0-indexed

  // Fiscal year starts in October
  const fiscalYear = month >= 10 ? year + 1 : year;
  const shortYear = String(fiscalYear).slice(-2); // Get last 2 digits
  return `FY${shortYear}`;
};

export const formatDescriptor = (data: string) => {
  return data
    ? data
      .toUpperCase()
      .replace(/\s*-\s*/g, '-')
      .replace(/\s+/g, '-')
    : '';
};

export const aggregationPipeline = (filter: any) => {
  let groupStage: any;
  let projectData: any;

  if (filter.parentProgram && filter.tacticSubType) {
    groupStage = {
      _id: '$_id',
      draftId: { $first: '$draftId' },
      campaignName: { $first: '$campaignName' },
      region: { $first: '$location.region' },
      status: { $first: '$status' },
      startDate: { $min: '$plannedStartDate' },
      endDate: { $max: '$campaignEndDate' },
      campaignEloquaId: { $first: '$campaignEloquaId' },
      emailGroup: { $first: '$emailGroup' },
      createdAt: { $max: '$createdAt' },
    };
    projectData = {
      _id: 1,
      draftId: 1,
      campaignName: 1,
      region: 1,
      startDate: 1,
      endDate: 1,
      campaignEloquaId: 1,
      status: 1,
      emailGroup: 1,
    };
  } else if (filter.parentProgram) {
    groupStage = {
      _id: {
        tactic: '$tactic',
        tacticSubType: '$tacticSubType',
      },
      tactic: { $first: '$tactic' },
      tacticSubType: { $first: '$tacticSubType' },
      numberOfTouches: { $first: '$numberOfTouches' },
      startDate: { $min: '$plannedStartDate' },
      endDate: { $max: '$campaignEndDate' },
      createdAt: { $max: '$createdAt' },
    };
    projectData = {
      _id: 0,
      tactic: 1,
      tacticSubType: 1,
      numberOfTouches: 1,
      startDate: 1,
      endDate: 1,
    };
  } else {
    groupStage = {
      _id: '$parentProgram',
      primaryCampaign: { $first: '$primaryCampaign' },
      topic: { $first: '$topic' },
      status: { $first: '$status' },
      startDate: { $min: '$plannedStartDate' },
      endDate: { $max: '$campaignEndDate' },
      createdAt: { $max: '$createdAt' },
    };
    projectData = {
      _id: 0,
      parentProgram: '$_id',
      primaryCampaign: 1,
      topic: 1,
      status: 1,
      startDate: 1,
      endDate: 1,
    };
  }

  return {
    groupStage,
    projectData,
  };
};

export const searchQueryPipeline = (searchQuery: string): any[] => {
  if (!searchQuery) return [];

  const searchRegex = new RegExp(searchQuery.replace(/\*/g, '.*'), 'i');
  return [
    {
      $match: {
        $or: [
          { primaryCampaign: { $regex: searchRegex } },
          // { campaignName: { $regex: searchRegex } },
          // { tactic: { $regex: searchRegex } },
          { topic: { $regex: searchRegex } },
          { parentProgram: { $regex: searchRegex } },
          // { tacticSubType: { $regex: searchRegex } },
          // { 'location.region': { $regex: searchRegex } },
          // { 'location.country': { $regex: searchRegex } },
          // { emailGroup: { $regex: searchRegex } },
        ],
      },
    },
  ];
};

export const campaignTacticSubtypeExist = async (campaignDependency: string, fieldValue: string): Promise<any> => {
  return campaignMetaField.findOne({
    field: campaignDependency,
    $expr: {
      $gt: [
        {
          $size: {
            $filter: {
              input: { $objectToArray: "$campaignValues" },  // level 1
              cond: {
                $gt: [
                  {
                    $size: {
                      $filter: {
                        input: { $objectToArray: "$$this.v" }, // level 2
                        cond: { $eq: ["$$this.k", fieldValue] }
                      }
                    }
                  },
                  0
                ]
              }
            }
          }
        },
        0
      ]
    }
  });
}