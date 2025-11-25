import mongoose, { Schema } from "mongoose";

export interface ICanvas extends Document {
  campaignIds: string[];
  count: number;
  tacticSubType: string;
  draftId: string;
  touchIndex: number;
};

const canvasSchema = new Schema<ICanvas>(
  {
    campaignIds: { type: [String], required: true },
    count: { type: Number, required: true, default: 0 },
    tacticSubType: { type: String, required: false },
    draftId: { type: String, required: false },
    touchIndex: { type: Number, required: false, default: 0 },
  },
  {
    timestamps: true,
  },
);

export const canvas = mongoose.model<ICanvas>("Canvas", canvasSchema);
