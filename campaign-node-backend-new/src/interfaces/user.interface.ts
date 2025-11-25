import { Role } from "../constants/roles";
import { Document } from "mongoose";
export interface IUser extends Document {
  firstName?: string;
  lastName?: string;
  email: string;
  password?: string;
  tempPassword?: string;
  role: Role;
  regionalTacticsDetails?: [{
    tactic: string[],
    region: string
  }];
  isAccepted?: boolean;
  refreshToken?: string;
  tokenExpiry?: Date;
  createdAt?: Date;
  updatedAt?: Date;
  _id: string;
  ssoEnabled?: boolean;
  isPolicyAccepted?: boolean;
  isExportEnabled?: boolean;
  lastloginTime?: Date;
  isDeleted?: boolean;
  muteNotification?: boolean;
  invitedBy: string;
  isPasswordCreated?: boolean;
  isPasswordEnabled?:boolean;
}

export type User = IUser | null;
