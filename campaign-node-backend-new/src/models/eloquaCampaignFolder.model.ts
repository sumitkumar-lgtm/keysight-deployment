import mongoose, { Schema } from "mongoose";

export interface IEloquaCampaignFolder extends Document {
  type: string;
  folderId: string;
  createdById: string;
  createdByName: string;
  folderName: string;
  updatedById?: string;
  updatedByName: string;
  archive: string;
  isSystem: string;
  parentFolderId: string;
};

export interface EloquaFolderResponse {
  type: string;
  id: string;
  folderId?: string;
  createdAt: string;
  createdBy: string;
  createdByName: string;
  depth: string;
  name: string;
  updatedAt: string;
  updatedBy: string;
  updatedByName: string;
  archive: string;
  isSystem: string;
}

const eloquaCampaignFolderSchema = new Schema<IEloquaCampaignFolder>(
  {
    type: { type: String, required: false },
    folderId: { type: String, required: false, },
    parentFolderId: { type: String, required: false, },
    createdById: { type: String, required: false },
    createdByName: { type: String, required: false },
    folderName: { type: String, required: false },
    updatedById: { type: String, required: false },
    updatedByName: { type: String, required: false },
    archive: { type: String, required: false },
    isSystem: { type: String, required: false },
  },
  {
    timestamps: true,
  },
);

export const eloquaCampaignFolder = mongoose.model<IEloquaCampaignFolder>("EloquaCampaignFolder", eloquaCampaignFolderSchema);
