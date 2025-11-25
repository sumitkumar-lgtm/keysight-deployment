import mongoose, { Schema } from 'mongoose';
import mongoosePaginate from 'mongoose-paginate-v2';
import { IUser } from '../interfaces/user.interface';
import { ROLES } from '../constants/roles';

const userSchema = new Schema<IUser>(
  {
    firstName: { type: String, required: true },
    lastName: { type: String, required: true },
    email: { type: String, required: true },
    password: { type: String, required: false },
    role: {
      type: String,
      enum: Object.values(ROLES),
      default: ROLES.EMPLOYEE,
    },
    regionalTacticsDetails: [{
      region: {
        type: String,
        required: false,
      },
      tactic: {
        type: [String],
        required: false,
      }
    }],
    isAccepted: { type: Boolean, default: false },
    refreshToken: { type: String },
    tokenExpiry: { type: Date },
    ssoEnabled: { type: Boolean, default: false },
    isPolicyAccepted: { type: Boolean, default: false },
    isExportEnabled: { type: Boolean, default: false },
    lastloginTime: { type: Date, required: false },
    isDeleted: { type: Boolean, default: false },
    muteNotification: { type: Boolean, default: false },
    invitedBy: { type: String, required: false },
    isPasswordCreated: { type: Boolean, required: false },
    isPasswordEnabled:{type:Boolean, require: false}
  },
  {
    timestamps: true,
  },
);

// Apply mongoose-paginate-v2 plugin
userSchema.plugin(mongoosePaginate);

// Export model with pagination type support
export const User = mongoose.model<IUser, mongoose.PaginateModel<IUser>>('User', userSchema);
