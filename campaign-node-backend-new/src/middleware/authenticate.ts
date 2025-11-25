import { Response, NextFunction } from 'express';
import { AuthenticatedRequest } from '../interfaces/auth.interface';
import { User as userModel } from '../models/user.model';
// import { IUser } from '../interfaces/user.interface';
import AppError from '../utils/appError.utils';
import error from "../constants/error.constants";
import { tokenType } from '../constants/token.type';
import { extractToken } from '../utils/token.helper';

export const authenticate = (allowedAction?: string) => {
  return async (req: AuthenticatedRequest, _res: Response, next: NextFunction): Promise<any> => {
    try {
      const { decoded } = extractToken(req)
      if (decoded.tokenType !== tokenType.ACCESS_TOKEN) {
        throw new AppError(error.INVALID_TOKEN_TYPE);
      }
      if (allowedAction && allowedAction !== decoded?.action) {
        throw new AppError(error.TOKEN_ACTION);
      }
      const user = await userModel.findOne({ email: decoded.email, isDeleted: false })
      if (!user) {
        throw new AppError(error.USER_NOT_FOUND);
      };
      // if (!user?.isAccepted) {
      //   throw new AppError(error.CREATE_PASSWORD);
      // }

      req.user = user
      next()
    } catch (err: any) {
      next(err)
    }
  }
}
