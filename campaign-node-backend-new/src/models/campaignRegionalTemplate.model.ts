import mongoose, { Schema } from "mongoose";

export interface ICampaignRegionalTemplate extends Document {
  campaignId: string;
  campaignTemplate: string;
  description: string;
  region: string;
  numberOfTouches: number;
  isEnabled: boolean
}

const campaignRegionalTemplate = new Schema<ICampaignRegionalTemplate>(
  {
    campaignId: { type: String, required: true },
    campaignTemplate: { type: String, required: true },
    description: { type: String, required: true },
    region: { type: String, required: true },
    numberOfTouches: { type: Number, required: true, default: 1 },
    isEnabled: { type: Boolean, default: true },
  },
  {
    timestamps: true,
  },
);

export const campaignTemplate = mongoose.model<ICampaignRegionalTemplate>("CamapignRegionalTemplate", campaignRegionalTemplate);
