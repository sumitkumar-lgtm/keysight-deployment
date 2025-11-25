import mongoose, { Schema } from "mongoose";
import mongoosePaginate from "mongoose-paginate-v2";
import { ICampaign } from "../interfaces/campaign.interface";

const campaignSchema = new Schema<ICampaign>(
  {
    fiscalYear: { type: String, required: false }, // campaign name created basis of fields related to campaign
    userId: { type: mongoose.Schema.Types.ObjectId, required: true, ref: 'User' },
    primaryCampaign: { type: String, required: true },
    topic: { type: String, required: true }, // target audience
    parentProgramDescriptor: { type: String, required: true }, // link to web
    additionalCampaignDescriptor: { type: String, required: false }, // target start date
    offerType: { type: String, required: false },
    touchIndex: { type: Number, required: false },
    // assetType: { type: String, required: true },
    programFamily: { type: String, required: false },
    campaignProduct: { type: String, required: false },
    product: { type: String, required: false },
    offerSubType: { type: String, required: false },
    campaignProductSubtype: { type: String, required: false },
    primarySalesChannel: { type: String, required: false },
    programImplementation: { type: String, required: false },
    audience: { type: String, required: false }, // update segment based
    marcomLead: { type: String, required: false },
    mimUser: { type: String, required: false },
    emailGroup: { type: String, required: true },
    funnelType: { type: String, required: false },
    campaignServices: { type: String, required: false },
    campaignSoftware: { type: String, required: false },
    numberOfTouches: { type: Number, required: true },
    campaignSummary: { type: String, required: false },
    campaignEloquaId: { type: String, required: false },
    isTranslationRequired: { type: Boolean, required: false },
    languageUsed: { type: String, required: false },
    routingInstructions: { type: String, required: false },
    plannedStartDate: { type: Date, required: false },
    customerViewableCampName: { type: String, required: false },
    webSiteLink: { type: String, required: false },
    eventLocation: { type: String, required: false },
    eventStartDate: { type: Date, required: false },
    eventEndDate: { type: Date, required: false },
    location: {
      region: { type: String, required: true },
      country: { type: String, required: true },
    },
    campaignName: { type: String, required: true },
    tactic: { type: String, required: true },
    tacticSubType: { type: String, required: true },
    status: {
      type: String,
      enum: ["draft", "in-review", "accepetd", "rejected"],
      default: "draft",
    },
    reviewBy: { type: String, required: false },
    reason: { type: String, required: false },
    draftId: { type: String, required: false },
    parentProgram: { type: String, required: true },
    assetType: { type: String, default: 'Campaign' },
    isAdditionalFieldAdded: { type: Boolean, default: false },
    canvasId: { type: mongoose.Schema.Types.ObjectId, required: false, ref: 'Canvas' },
    campaignEndDate: { type: Date, required: false },
    emailSpecialist: { type: String, required: false },
    webinarSpecialist: { type: String, required: false },
    assignedReviewers: [{ type: mongoose.Schema.Types.ObjectId, ref: 'User', required: false }],
    canvasType: { type: String, required: false },
    campaignPreview: { type: String, required: false },
    allowParentEdit: { type: Boolean, default: true },
    sourceTemplateId: { type: String, required: false },
    eloquaFolderId: { type: String, required: false },
    isDuplicateCampaignName: { type: Boolean, default: false },
    campaignEloquaStatus: { type: String, required: false },
  },
  {
    timestamps: true,
  },
);

campaignSchema.index({ userId: 1, status: 1 });
campaignSchema.index({ campaignEloquaId: 1 });

campaignSchema.plugin(mongoosePaginate);

export const campaign = mongoose.model<ICampaign, mongoose.PaginateModel<ICampaign>>("Campaign", campaignSchema);
