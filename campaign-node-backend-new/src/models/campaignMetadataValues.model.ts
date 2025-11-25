import mongoose, { Schema } from 'mongoose';
import { ICampaignMetaField } from '../interfaces/field.interface';

const campaignMetaDetailsSchema: Schema = new Schema<ICampaignMetaField>(
  {
    field: { type: String, required: true },
    campaignValues: { type: Schema.Types.Mixed, required: true },
    displayCampaignValues: { type: Schema.Types.Mixed, required: true },
    fieldType: { type: String, required: false },
    useBy: { type: String, required: false },
    isInclude: { type: Boolean, default: false },
    isRequired: {type: Boolean, default: false},
    fieldColumn: { type: String, required: false },
    isAdminUsed: { type: Boolean, default: false },
    isFieldNameUpdatable: { type: Boolean, default: true },
    dependency: { type: String, required: false },
    description: { type: String, required: false },
    valuesDependOn: { type: String, required: false },
  },
  { timestamps: true }
);

export const campaignMetaField = mongoose.model<ICampaignMetaField>('campaignMetaDetails', campaignMetaDetailsSchema);



