import { generateToken } from '../utils/jwt';
import sendEmail from '../utils/sendMail.utils';
import { User as userModel } from '../models/user.model';
import { IUser } from '../interfaces/user.interface';
import AppError from '../utils/appError.utils';
import { ROLES } from '../constants/roles';
import error, { MANAGER_CREATE_RESTRICTION } from '../constants/error.constants';
import { AuthenticatedRequest, InviteRequest } from '../interfaces/auth.interface';
import { tokenType } from '../constants/token.type';
import config from '../configs/config';

const handleExistingUser = async (email: string) => {
  const existingUser: IUser | null = await userModel.findOne({ email });
  if (existingUser) {
    if (!existingUser.isDeleted && existingUser.isAccepted) {
      throw new AppError(error.USER_ALREADY_EXISTS);
    }

    if (!existingUser.isDeleted && !existingUser.isAccepted && existingUser.createdAt) {
      const createdAt = new Date(existingUser.createdAt);
      const daysSinceCreation = (Date.now() - createdAt.getTime()) / (1000 * 60 * 60 * 24);
      if (daysSinceCreation > 7) {
        await userModel.deleteOne({ email });
      } else {
        throw new AppError(error.USER_ALREADY_EXISTS);
      }
    }
  }
};

const buildUserRequestObj = async (requestBody: any): Promise<Record<string, string | boolean>> => {
  const { email, role, firstName, lastName, ssoEnabled, regionalTacticsDetails, isExportEnabled, isPasswordEnabled } = requestBody;

  const requestObj: Record<string, string | boolean> = {
    email,
    role,
    isAccepted: !!ssoEnabled,
    firstName,
    lastName,
    ssoEnabled,
    regionalTacticsDetails,
    isExportEnabled,
    isPasswordEnabled
  };

  return requestObj;
};

export const sendInvite = async (req: AuthenticatedRequest): Promise<any> => {
  const requestBody = req.body;
  const { role: userRole, email } = req.user as IUser;

  if (userRole === ROLES.MANAGER && requestBody.role !== ROLES.EMPLOYEE) {
    throw new AppError(MANAGER_CREATE_RESTRICTION);
  }

  await handleExistingUser(requestBody.email);

  const expiresAt = new Date(Date.now() + 7 * 24 * 60 * 60 * 1000); // & days
  const requestObj = await buildUserRequestObj(requestBody);

  const expiresAtFormatted = expiresAt.toLocaleString('en-US', {
    month: '2-digit',
    day: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
    hour12: true,
  });

  const payload = {
    email: requestBody.email,
    role: requestBody.role,
    action: 'accept-invite',
  };
  const accessToken = generateToken(payload, tokenType.ACCESS_TOKEN); // 60 seconds or set your duration
  const refreshToken = generateToken(payload,  tokenType.REFRESH_TOKEN); // Customize this duration

  await userModel.updateOne({ email: requestBody.email }, { $set: { ...requestObj, isDeleted: false, refreshToken, tokenExpiry: expiresAt, invitedBy: email, isPasswordCreated: false } }, { upsert: true });

  if (requestBody.isPasswordEnabled) {
    const inviteLink = `${config.frontendBaseUrl}/#/accept-invite-route?token=${accessToken}`;
    await sendEmail({
      name: `${requestBody.firstName} ${requestBody.lastName}`,
      email: requestBody.email,
      subject: `Welcome to KGM Campaign Wizard Tool - Access granted to ${requestBody.firstName} ${requestBody.lastName}`,
      role: requestBody.role,
      inviteLink,
      expiresAtFormatted,
      HTMLtemplate: 'invite.ejs.html',
    });
  }

  return {
    message: requestBody.isPasswordEnabled ? 'Invite sent successfully.' : 'User saved successfully.',
    token: {
      accessToken,
      refreshToken,
    },
  };
};

export const resendInvite = async (req: AuthenticatedRequest): Promise<any> => {
  const requestBody = req.body;
  const { role: userRole, email } = req.user as IUser;

  if (userRole === ROLES.MANAGER && requestBody.role !== ROLES.EMPLOYEE) {
    throw new AppError(MANAGER_CREATE_RESTRICTION);
  }

  const existingUser = await userModel.findOne({ email: requestBody.email });

  if (!existingUser) {
    throw new AppError(error.USER_NOT_FOUND);
  }

  if (existingUser.isDeleted) {
    throw new AppError(error.USER_NOT_FOUND);
  }

  if (existingUser.isAccepted) {
    throw new AppError(error.INVITATION_ALREADY_ACCEPTED);
  }

  const expiresAt = new Date(Date.now() + 7 * 24 * 60 * 60 * 1000); // & days
  const requestObj = await buildUserRequestObj(requestBody);

  const expiresAtFormatted = expiresAt.toLocaleString('en-US', {
    month: '2-digit',
    day: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
    hour12: true,
  });

  const payload = {
    email: requestBody.email,
    role: requestBody.role,
    action: 'accept-invite',
  };

  const accessToken = generateToken(payload,  tokenType.ACCESS_TOKEN); // 60 seconds or set your duration
  const refreshToken = generateToken(payload,  tokenType.REFRESH_TOKEN); // Customize this duration

  await userModel.updateOne({ email: requestBody.email }, { $set: { ...requestObj, isDeleted: false, refreshToken, tokenExpiry: expiresAt, invitedBy: email } }, { upsert: true });

  const inviteLink = `${config.frontendBaseUrl}/#/accept-invite-route?token=${accessToken}`;
  await sendEmail({
    name: `${requestBody.firstName} ${requestBody.lastName}`,
    email: requestBody.email,
    subject: `Welcome to KGM Campaign Wizard Tool - Access granted to ${requestBody.firstName} ${requestBody.lastName}`,
    role: requestBody.role,
    inviteLink,
    expiresAtFormatted,
    HTMLtemplate: 'invite.ejs.html',
    // attachments: [
    //   {
    //     filename: "logo.png",
    //     path: path.join(__dirname, "../assets/logo.png"),
    //     cid: "logo",
    //   },
    // ],
  });

  return {
    message: 'Invite resent successfully.',
    token: {
      accessToken,
      refreshToken,
    },
  };
};

export const acceptInvite = async (req: InviteRequest) => {
  const invitedUser = req.invitedUser;
  if (!invitedUser?.email) {
    throw new AppError(error.USER_NOT_FOUND);
  }

  const existingUser = await userModel.findOne({ email: invitedUser.email });

  if (!existingUser) {
    throw new AppError(error.USER_NOT_FOUND);
  }

  if (existingUser.isAccepted && !existingUser.isPasswordEnabled) {
    throw new AppError(error.INVITATION_ALREADY_ACCEPTED);
  }

  if (existingUser.isPasswordCreated) {
    throw new AppError(error.PASSWORD_ALREADY_CREATED)
  }

  const payload = {
    email: invitedUser.email,
    role: invitedUser.role,
    action: 'create-password',
  };

  const accessToken = generateToken(payload,  tokenType.ACCESS_TOKEN);
  const refreshToken = generateToken(payload,  tokenType.REFRESH_TOKEN);

  const updateQuery = existingUser.ssoEnabled ? { refreshToken, isAccepted: true } : { refreshToken };

  const updatedUser = await userModel.findOneAndUpdate(
    { email: invitedUser.email },
    { $set: updateQuery },
    { new: true },
  );

  return {
    message: 'Invitation accepted successfully',
    token: {
      accessToken,
      refreshToken,
    },
    email: updatedUser!.email,
    role: updatedUser!.role,
    isAccepted: updatedUser!.isAccepted,
    firstName: updatedUser!.firstName,
    lastName: updatedUser!.lastName,
    ssoEnabled: updatedUser!.ssoEnabled,
    isPasswordEnabled: updatedUser?.isPasswordEnabled,
    isPasswordCreated: updatedUser?.isPasswordCreated
  };
};
