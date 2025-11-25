import mongoose, { Document, Schema } from "mongoose";

export interface IEloquaField {
  key: string;
  eloquaFieldId: string;
}

export interface IEloquaFieldMapping extends Document {
  customDataObjectId: number;
  fields: IEloquaField[];
}

const EloquaFieldSchema = new Schema<IEloquaField>(
  {
    key: { type: String, required: true },
    eloquaFieldId: { type: String, required: true },
  },
  { _id: false }
);

const EloquaFieldMappingSchema = new Schema<IEloquaFieldMapping>(
  {
    customDataObjectId: { type: Number, required: true, unique: true },
    fields: { type: [EloquaFieldSchema], default: [] },
  },
  { timestamps: true }
);

export const eloquaCdoDetails = mongoose.model<IEloquaFieldMapping>('EloquaCdoDetails', EloquaFieldMappingSchema);