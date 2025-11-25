import mongoose, { Schema } from 'mongoose';
import { ICampaignField } from '../interfaces/field.interface';

const campaignFieldSchema: Schema = new Schema<ICampaignField>(
  {
    campaignFieldId: { type: Number, required: true },
    campaignFieldName: { type: String, required: true },
    isAdminSelected: { type: Boolean, default: false },
    metadata: { type: Schema.Types.Mixed },
    optionList: { type: Schema.Types.Mixed },
    teamDetails: { type: [String], required: false }
  },
  { timestamps: true }
);

export const campaigField = mongoose.model<ICampaignField>('campaignField', campaignFieldSchema);