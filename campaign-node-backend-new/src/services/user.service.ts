import bcrypt from 'bcrypt';
import { generateToken } from '../utils/jwt';
import sendEmail from '../utils/sendMail.utils';
import AppError from '../utils/appError.utils';
import { User as userModel } from '../models/user.model';
import { IUser, User } from '../interfaces/user.interface';
import error from '../constants/error.constants';
import { ROLES } from '../constants/roles';
import { AuthenticatedRequest } from '../interfaces/auth.interface';
import { extractToken } from '../utils/token.helper';
import { tokenType } from '../constants/token.type';
import config from '../configs/config';
import { campaign as campaignModel } from '../models/campaign.model';
import { campaignMetaField as campaignMetaDetailsModel } from '../models/campaignMetadataValues.model';
import { Response } from 'express';
import { format } from 'date-fns';
// import { Parser } from 'json2csv';
import fs from 'fs';
import path from 'path';
// import { USER_CSV_FIELDS } from '../constants/campaign.constant';
import { logger } from '../shared/logger';
import ExcelJS from "exceljs";
import { StatusCodes } from 'http-status-codes';

export const loginUser = async (email: string, password: string) => {
  const user: User = await userModel.findOne({ email });
  if (!user || user.isDeleted) {
    throw new AppError(error.USER_NOT_FOUND);
  }

  if (!user.isAccepted) {
    throw new AppError(error.CREATE_PASSWORD);
  }

  const isPasswordMatch = await bcrypt.compare(password, user.password!);
  if (!isPasswordMatch) {
    throw new AppError(error.INVALID_EMAIL);
  }

  const payload = { email: user.email, role: user.role };
  const accessToken = generateToken(payload, tokenType.ACCESS_TOKEN);
  const refreshToken = generateToken(payload, tokenType.REFRESH_TOKEN);

  await userModel.findOneAndUpdate(
    { email },
    {
      $set: { refreshToken, tokenExpiry: new Date(Date.now() + 20000 * 60000), lastloginTime: new Date() },
    },
    { new: true },
  );

  return {
    _id: user._id,
    token: {
      accessToken,
      refreshToken,
    },
    email: user.email,
    firstName: user.firstName,
    lastName: user.lastName,
    role: user.role,
    regionalTacticsDetails: user.regionalTacticsDetails ?? [],
    ssoEnabled: user.ssoEnabled,
    isPasswordCreated: user.isPasswordCreated,
    isPasswordEnabled: user.isPasswordEnabled,
    isPolicyAccepted: user.isPolicyAccepted,
    isExportEnabled: user.isExportEnabled,
    lastloginTime: user.lastloginTime,
    message: `Login successful as ${user.role}`,
  };
};

export const logoutUser = async (email: string) => {
  // Remove the refresh token field from the user's document
  const result = await userModel.updateOne({ email }, { $set: { refreshToken: null } });

  return result;
};
export const createUser = async (userData: any) => {
  const user = await userModel.findOne({ email: userData.email, isDeleted: false });
  if (user) throw new AppError(error.USER_ALREADY_EXISTS);

  // if (userData.role === ROLES.MANAGER) {
  //   if (!userData.tactic || !Array.isArray(userData.tactic)) {
  //     throw new AppError('Tactic field is required and must be an array for managers.', 400);
  //   }
  // }

  const password = await bcrypt.hash(userData.password, 10);
  const payload = { email: userData.email, role: userData.role };
  const accessToken = generateToken(payload,  tokenType.ACCESS_TOKEN);
  const refreshToken = generateToken(payload, tokenType.REFRESH_TOKEN);

  const userPayload: Partial<IUser> = {
    email: userData.email,
    password,
    refreshToken,
    role: userData.role,
    firstName: userData.firstName,
    lastName: userData.lastName,
    isAccepted: true,
    tokenExpiry: new Date(Date.now() + 20000 * 60000),
  };

  if (userData.role === ROLES.MANAGER) {
    userPayload.regionalTacticsDetails = userData.regionalTacticsDetails;
  }

  const userDetails: IUser = await userModel.create(userPayload);

  return {
    success: true,
    token: {
      accessToken,
      refreshToken,
    },
    firstName: userDetails.firstName,
    lastName: userDetails.lastName,
    email: userDetails.email,
    password: userDetails.password,
    role: userDetails.role,
    createdAt: userDetails.createdAt,
    _id: userDetails._id,
    regionalTacticsDetails: userDetails.regionalTacticsDetails ?? [],
  };
};

export const refreshToken = async (req: AuthenticatedRequest) => {
  const { decoded, token } = extractToken(req);
  if (decoded.tokenType !== tokenType.REFRESH_TOKEN) {
    throw new AppError(error.INVALID_TOKEN_TYPE);
  }
  const email = decoded.email;
  const user: IUser | null = await userModel.findOne({ email });

  if (!user || user.refreshToken !== token || user.isDeleted) {
    throw new AppError(error.INVALID_REFRESH_TOKEN);
  }

  const payload = { email: user.email, role: user.role };
  const accessToken = generateToken(payload,  tokenType.ACCESS_TOKEN);
  const newRefreshToken = generateToken(payload, tokenType.REFRESH_TOKEN);

  user.refreshToken = newRefreshToken;
  user.tokenExpiry = new Date(Date.now() + 20000 * 60000);
  await user.save();

  return {
    accessToken,
    refreshToken: newRefreshToken,
  };
};

export const createPassword = async (userData: any) => {
  const user = await userModel.findOne({ email: userData.email });
  if (!user || user.isDeleted) {
    throw new AppError(error.USER_NOT_FOUND);
  }

  const hashedPassword = await bcrypt.hash(userData.password, 10);
  user.password = hashedPassword;

  const payload = { email: user.email, role: user.role };
  const accessToken = generateToken(payload,  tokenType.ACCESS_TOKEN);
  const refreshToken = generateToken(payload, tokenType.REFRESH_TOKEN);

  user.refreshToken = refreshToken;
  user.tokenExpiry = new Date(Date.now() + 20000 * 60000);
  user.isAccepted = true;
  user.isPasswordCreated = true;
  await user.save();

  return {
    success: true,
    firstName: user.firstName,
    lastName: user.lastName,
    token: {
      accessToken,
      refreshToken,
    },
    email: user.email,
    accessToken,
    refreshToken,
    role: user.role,
    message: `Password created successfully as ${user.role}`,
  };
};

export const forgotPassword = async (email: string) => {
  const user = await userModel.findOne({ email });
  if (!user || user.isDeleted) {
    throw new AppError(error.USER_NOT_FOUND);
  }

  // Create token with expiration (optional - default in your JWT utility)
  const token = generateToken({ email, action: 'reset-password' },  tokenType.ACCESS_TOKEN);
  const resetLink = `${config.frontendBaseUrl}/#/reset-password-route?token=${token}`;

  // Send reset email with the reset-password link
  await sendEmail({
    name: `${user.firstName} ${user.lastName}` || user.email.split('@')[0],
    email: user.email,
    subject: 'Reset Your Password',
    link: resetLink,
    HTMLtemplate: 'forgotPassword.ejs.html',
    logo: 'cid:logo'

  });

  return {
    success: true,
    message: 'Reset link sent successfully to your email address.',
  };
};

export const resetPassword = async (userDetails: IUser, password: string, confirmPassword: string) => {
  if (password !== confirmPassword) {
    throw new AppError(error.PASSWORD_NOT_MATCHED);
  }

  const user = await userModel.findById(userDetails._id);
  if (!user || user.isDeleted) {
    throw new AppError(error.USER_NOT_FOUND);
  }

  user.password = await bcrypt.hash(password, 10);
  user.isAccepted = true; // Optional: update only for invite flow
  await user.save();
};

export const getAllUsers = async ({ search, page, limit }: { search: string; page: number; limit: number }) => {
  // Base query: accepted users or newly invited within 24h
  let query: any = {
    $or: [{ isAccepted: true, isDeleted: false }, { isAccepted: false, isDeleted: false }],
  };
  if (search) {
    const escapeRegExp = (value: string) => value.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
    const trimmed = search.trim();
    const normalizedSearch = escapeRegExp(trimmed).replace(/\s+/g, '\\s*');
    let extraCondition: any = {};

    if (search.includes('@') || search.includes('.')) {
      // For email searches, use a strictly escaped regex so special characters like '+' are treated literally
      const emailPattern = escapeRegExp(trimmed);
      extraCondition = { email: { $regex: emailPattern, $options: 'i' } };
    } else {
      extraCondition = {
        $or: [
          { firstName: { $regex: normalizedSearch, $options: 'i' } },
          { lastName: { $regex: normalizedSearch, $options: 'i' } },
          { role: { $regex: normalizedSearch, $options: 'i' } },
          { email: { $regex: normalizedSearch, $options: 'i' } },
          {
            $expr: {
              $regexMatch: {
                input: { $concat: ['$firstName', ' ', '$lastName'] },
                regex: normalizedSearch,
                options: 'i',
              },
            },
          },
        ],
      };
    }

    query = { $and: [{ $or: query.$or }, extraCondition] };
  }

  const options = {
    page,
    limit,
    sort: { updatedAt: -1 },
    select: '-password -refreshToken -tokenExpiry',
    lean: true
  };

  const result = await userModel.paginate(query, options);
  return {
    data: result.docs,
    totalItems: result.totalDocs,
    currentPage: result.page,
    totalPages: result.totalPages,
  };
};

export const getUser = async (userId: string) => {
  const user = await userModel.findById(userId).select('-password -refreshToken -tokenExpiry');
  if (!user) {
    throw new AppError(error.USER_NOT_FOUND);
  }
  return user;
};

export const fetchUser = async (userId: string) => {
  const user = await userModel.findById(userId).select('-password -refreshToken -tokenExpiry');
  if (!user) {
    throw new AppError(error.USER_NOT_FOUND);
  }
  const campaignCount = await campaignModel.countDocuments({ userId, status: { $in: ['draft', 'in-review', 'rejected'] } });
  let response: Record<string, any> = { user };
  response.associatedCampaignCount = campaignCount || 0;
  response.isUserDeletable = campaignCount === 0;

  return response;
};

export const updateUser = async (userId: string, userRole: any, updates: any) => {
  if (userRole === ROLES.MANAGER && updates.role === ROLES.ADMIN) {
    throw new AppError(error.FORBIDDEN_ADMIN_ROLE_UPDATE);
  }
  const userDetail = await userModel.findByIdAndUpdate(userId, { $set: updates }, { new: true });

  if (!userDetail) {
    throw new AppError({
      message: "User not found",
      httpCode: StatusCodes.NOT_FOUND,
      customErrorCode: 4042,
    })
  };

  return userDetail;
};

export const userUpdate = async (userId: string, updates: object) => {
  const userDetail = await userModel.findByIdAndUpdate(userId, { $set: updates }, { new: true });

  if (!userDetail) {
    throw new AppError({
      message: "User not found",
      httpCode: StatusCodes.NOT_FOUND,
      customErrorCode: 4042,
    })
  };

  return userDetail;
};

export const deleteUser = async (userId: string) => {
  const user: User = await userModel.findById(userId);
  if (!user || user.isDeleted) {
    throw new AppError(error.USER_NOT_FOUND);
  };

  let updateValues: any = { isDeleted: true, isAccepted: false, isPolicyAccepted: false, refreshToken: null, tokenExpiry: null, lastloginTime: null, isPasswordCreated: false };
  const hasCampaignDetails = await campaignModel.exists({ userId, status: { $in: ['draft', 'in-review'] } });
  if (hasCampaignDetails) {
    updateValues.isUserDeletable = false
  };

  if (user?.role === 'manager') {
    updateValues = {
      ...updateValues,
      regionalTacticsDetails: []
    }
  };
  return userModel.findOneAndUpdate({ _id: userId }, { $set: updateValues }, { new: true });
};

export const getManagerTacticsList = async () => {
  const result: Record<string, string[]> = {};
  const campaignMetaNames = await campaignMetaDetailsModel.findOne({ field: 'Tactic' }).lean();

  for (const tactic of Object.keys(campaignMetaNames?.campaignValues)) {
    const managers = await userModel.find({
      role: 'manager',
      regionalTacticsDetails: {
        $elemMatch: {
          tactic
        }
      }
    }).select('firstName');

    if (managers.length > 0) {
      result[tactic] = managers.map((m: any) => m.firstName);
    }
  }
  return result;
};

export const findOrCreateMicrosoftUser = async (userData: Partial<IUser>) => {
  let user: User = await userModel.findOne({ email: userData.email });
  if (!user || user.isDeleted) {
    throw new AppError(error.USER_NOT_FOUND);
  }
  if (!user.ssoEnabled) throw new AppError(error.SSO_NOT_ENABLED);

  const accessToken = generateToken({ email: userData.email },  tokenType.ACCESS_TOKEN);
  const refreshToken = generateToken({ email: userData.email }, tokenType.REFRESH_TOKEN);

  user.refreshToken = refreshToken!;
  user.tokenExpiry = new Date(Date.now() + 20000 * 60 * 1000)!;
  await user.save();

  return {
    firstName: user.firstName,
    lastName: user.lastName,
    email: user.email,
    role: user.role,
    _id: user._id,
    regionalTacticsDetails: user.regionalTacticsDetails ?? [],
    message: `Login successful as ${user.role}`,
    ssoEnabled: user.ssoEnabled,
    isPasswordCreated: user.isPasswordCreated,
    isPasswordEnabled: user.isPasswordEnabled,
    isPolicyAccepted: user.isPolicyAccepted,
    token: {
      accessToken,
      refreshToken,
    },
  };
};

export const exportUsersToCSV = async (res: Response): Promise<void> => {
  const users = await userModel.find({ isDeleted: false }).lean();

  const csvMapper = userCSVDataMapper(users);

  const workbook = new ExcelJS.Workbook();
  const worksheet = workbook.addWorksheet("Users");

  const allKeys = Array.from(
    new Set(csvMapper.flatMap((record) => Object.keys(record)))
  );

  worksheet.columns = allKeys.map((key) => ({
    header: key,
    key,
    width: 20,
  }));
  worksheet.addRows(csvMapper);

  const reportsDir = path.join(__dirname, "../reports");

  if (!fs.existsSync(reportsDir)) {
    fs.mkdirSync(reportsDir, { recursive: true });
  }

  const fileName = `Users.xlsx`;
  const filePath = path.join(reportsDir, fileName);

  await workbook.xlsx.writeFile(filePath);

  res.download(filePath, fileName, (err?: Error) => {
    if (err) {
      if (!res.headersSent) {
        res.status(500).send("Failed to download file.");
      }
    } else {
      fs.unlink(filePath, (unlinkErr) => {
        if (unlinkErr) {
          logger.info("Error deleting file after download:", unlinkErr);
        }
      });
    }
  });
};

export const userCSVDataMapper = (users: IUser[]): any[] => {
  return users.map((user) => {
    return {
      'First Name': user.firstName,
      'Last Name': user.lastName,
      'Email Address': user.email,
      Role: user.role,
      Tactic: user.regionalTacticsDetails && user.regionalTacticsDetails.length ? [...new Set(user.regionalTacticsDetails.flatMap((tacticdetails: any) => tacticdetails.tactic))].join('') : '',
      Accepted: user.isAccepted ? 'Yes' : 'No',
      'SSO Enabled': user.ssoEnabled ? 'Yes' : 'No',
      'Export Enabled': user.isExportEnabled ? 'Yes' : 'No',
      'Last Login': user.lastloginTime ? format(new Date(user.lastloginTime), 'dd/MM/yyyy HH:mm:ss') : '',
      'Created At': user.createdAt ? format(new Date(user.createdAt), 'dd/MM/yyyy') : '',
      "Deleted": user.isDeleted ? "Yes" : "No",
      "Notification Mute": user?.muteNotification ? 'Yes' : 'No'
    };
  });
};