import { Schema, model, Document } from 'mongoose';

export interface IAdmin extends Document {
  syncStatus: String;
  lastTriggeredAt: Date;
  lastSyncAt: Date
}

const adminSchema = new Schema<IAdmin>({
  syncStatus: { type: String, default: 'completed', enum: ['completed', 'in-progress', 'failed'] },
  lastTriggeredAt: { type: Date, default: null },
  lastSyncAt: { type: Date, default: null }
}, { timestamps: true });

export const admin = model<IAdmin>('Admin', adminSchema);
