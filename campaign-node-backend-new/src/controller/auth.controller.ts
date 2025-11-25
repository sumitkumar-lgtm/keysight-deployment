import { Request, Response } from "express";
import { userService } from "../services";
import { AuthenticatedRequest } from "../interfaces/auth.interface";
import { asyncHandler } from "../utils/async-handler.utils";
import { StatusCodes } from "http-status-codes";
import { IUser } from "../interfaces/user.interface";
import jwt, { JwtPayload } from "jsonwebtoken";
import jwksClient from "jwks-rsa";
import config from "../configs/config";

const CLIENT_ID = config.client_id;
const TENANT_ID = config.tenant_id;
const ISSUER = `https://login.microsoftonline.com/${TENANT_ID}/v2.0`;
const JWKS_URI = `https://login.microsoftonline.com/common/discovery/v2.0/keys`;

const client = jwksClient({ jwksUri: JWKS_URI });

const getKey = (header: any, callback: any) => {
  client.getSigningKey(header.kid, function (_err: any, key: any) {
    const signingKey = key?.getPublicKey();
    callback(null, signingKey);
  });
};

// Async-friendly Microsoft token verification
const verifyMicrosoftToken = (token: string): Promise<JwtPayload> =>
  new Promise((resolve, reject) => {
    jwt.verify(
      token,
      getKey,
      { issuer: ISSUER, audience: CLIENT_ID },
      (err, decoded) => {
        if (err || !decoded) return reject(err);
        resolve(decoded as JwtPayload);
      },
    );
  });

export const microsoftLogin = asyncHandler(
  async (req: Request, res: Response): Promise<any> => {
    const { microsoftIdToken } = req.body;

    const decoded = await verifyMicrosoftToken(microsoftIdToken);
    const name = decoded.name;
    const email = decoded.preferred_username || decoded.email;
    const fullName = name;
    const firstName = fullName.split(" ")[0];
    const lastName = fullName.split(" ")[1];

    const userData = {
      email,
      firstName,
      lastName,
    };

    const result = await userService.findOrCreateMicrosoftUser(userData);

    return res.status(StatusCodes.OK).json({
      result,
      success: true,
    });
  },
);

export const login = asyncHandler(
  async (req: Request, res: Response): Promise<any> => {
    const { email, password } = req.body;
    const result = await userService.loginUser(email, password);
    return res.status(200).json({ result, success: true });
  },
);

export const logout = asyncHandler(
  async (req: AuthenticatedRequest, res: Response): Promise<any> => {
    const user = req.user!;

    await userService.logoutUser(user.email);

    return res.status(StatusCodes.OK).json({
      message: "Logout successful.",
      success: true,
    });
  },
);

export const refreshToken = asyncHandler(
  async (req: AuthenticatedRequest, res: Response): Promise<Response> => {
    const { accessToken, refreshToken } = await userService.refreshToken(req);
    return res.status(StatusCodes.OK).json({
      success: true,
      token: { accessToken, refreshToken },
    });
  },
);

export const createPassword = asyncHandler(
  async (req: AuthenticatedRequest, res: Response) => {
    const result = await userService.createPassword(req.body);
    return res.status(200).json({ result, success: true });
  },
);

export const forgotPassword = asyncHandler(
  async (req: AuthenticatedRequest, res: Response): Promise<any> => {
    const { email } = req.body;
    const result = await userService.forgotPassword(email);

    return res.status(200).json(result);
  },
);

export const resetPassword = asyncHandler(
  async (req: AuthenticatedRequest, res: Response): Promise<any> => {
    const user = req.user as IUser;

    const { password, confirmPassword } = req.body;
    await userService.resetPassword(
      user,
      password,
      confirmPassword,
    );

    return res.status(StatusCodes.OK).json({ message: "Password has been successfully reset.", success: true });
  },
);
