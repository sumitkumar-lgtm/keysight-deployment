import { ConfidentialClientApplication } from '@azure/msal-node';

import { StatusCodes } from "http-status-codes";
import errorConstants from "../constants/error.constants";
import {
  AuthenticatedRequest,
  AuthenticatedUser,
} from "../interfaces/auth.interface";
import AppError from "./appError.utils";
import jwt from "jsonwebtoken";

export const getToken = async () => {
  const config = {
    auth: {
    clientId: process.env.MICROSOFT_CLIENT_ID!,
    authority: `https://login.microsoftonline.com/${process.env.TENANT_ID}`,
    clientSecret: process.env.MICROSOFT_CLIENT_SECRET!.trim(),
    },
  }

  const app = new ConfidentialClientApplication(config);

  const result = await app.acquireTokenByClientCredential({
    scopes: ['https://graph.microsoft.com/.default'],
  });

  return result?.accessToken;
};


export const extractToken = (req: AuthenticatedRequest): any => {
  const authHeader = req.headers["authorization"] as string;
  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    throw new AppError(errorConstants.TOKEN_MISSING);
  }
  const token = authHeader?.split(" ")[1];
  if (!token) {
    throw new AppError(errorConstants.TOKEN_MISSING);
  }
  try {
    const decoded = jwt.verify(
      token,
      process.env.JWT_SECRET_KEY!,
    ) as AuthenticatedUser;
    return { decoded, token };
  } catch (err: any) {
    throw new AppError({
      message: err.message,
      httpCode: StatusCodes.UNAUTHORIZED,
      customErrorCode: 401,
    });
  }
};
