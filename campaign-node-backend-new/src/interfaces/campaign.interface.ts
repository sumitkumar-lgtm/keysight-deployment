import { ObjectId } from 'mongoose';
export interface ICampaign {
  product: string;
  userId?: ObjectId;
  _id?: ObjectId;
  createdAt?: Date;
  updatedAt?: Date;
  primaryCampaign: string;
  touchIndex?: number,
  topic: string; // target audience
  parentProgramDescriptor: string; // link to web
  additionalCampaignDescriptor: string; // target start date
  isDuplicateCampaignName: boolean;
  offerType?: string;
  // assetType: string;
  programFamily: string;
  campaignProduct?: string;
  offerSubType?: string;
  campaignProductSubtype: string;
  primarySalesChannel?: string;
  programImplementation: string;
  audience: string;
  marcomLead: string;
  mimUser: string;
  emailGroup: string;
  funnelType?: string;
  campaignServices?: string;
  campaignSoftware?: string;
  numberOfTouches: number;
  campaignSummary?: string;
  campaignEloquaId?: string;
  isTranslationRequired: boolean;
  languageUsed?: string;
  routingInstructions?: string;
  plannedStartDate?: Date;
  customerViewableCampName?: string;
  webSiteLink?: string;
  eventLocation?: string;
  eventStartDate?: Date;
  eventEndDate?: Date;
  location: {
    region?: string;
    country?: string;
  };
  campaignName: string;
  tactic: string;
  tacticSubType: string;
  status: string;
  reason?: string; // campaign rejection reason
  reviewBy?: string;
  fiscalYear?: string;
  draftId?: string;
  parentProgram: string;
  assetType: string;
  isAdditionalFieldAdded?: boolean;
  canvasId: ObjectId;
  campaignEndDate?: Date;
  emailSpecialist?: string;
  webinarSpecialist?: string;
  assignedReviewers?: ObjectId;
  canvasType?: string;
  campaignPreview?: string;
  allowParentEdit?: boolean;
  sourceTemplateId?: string;
  eloquaFolderId?: string;
  campaignEloquaStatus?: string;
}

export interface CampaignInputDTO {
  // From ICampaign
  fiscalYear: string,
  oldTacticSubType: string;
  tacticsInfo: [
    {
      tacticSubType: string;
      numberOfTouches: number;
      emailGroup?: string;
      location: [
        {
          region: string;
          country: string;
          isTranslationRequired: boolean;
          languageUsed?: string;
        },
      ];
    },
  ];
  campaignSummary?: string;
  topic?: string;
  primaryCampaign?: string;
  parentProgramDescriptor?: string;
  additionalCampaignDescriptor?: string;
  offerType?: string;
  // assetType?: string;
  programFamily: string;
  product?: string;
  campaignProduct?: string;
  offerSubType?: string;
  campaignProductSubtype?: string;
  primarySalesChannel?: string;
  programImplementation: string;
  audience: string;
  marcomLead: string;
  mimUser: string;
  funnelType?: string;
  campaignServices?: string;
  campaignSoftware?: string;
  routingInstructions?: string;
  plannedStartDate?: Date;
  customerViewableCampName?: string;
  webSiteLink?: string;
  eventLocation?: string;
  eventStartDate?: Date;
  eventEndDate?: Date;
  emailSpecialist?: string;
  webinarSpecialist?: string;
  draftId?: string;
  prevTactics?: string;
  campaignPreview?: string;
}

export type Campaign = ICampaign | null;
