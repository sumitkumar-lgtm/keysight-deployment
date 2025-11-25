import { Response } from "express";
import { inviteService } from "../services";
import { asyncHandler } from "../utils/async-handler.utils";
import { AuthenticatedRequest, InviteRequest } from "../interfaces/auth.interface";

export const sendInvite = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const result = await inviteService.sendInvite(req);
  return res.status(200).json({ result, success: true });
});

export const resendInvite = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const result = await inviteService.resendInvite(req);
  return res.status(200).json({ result, success: true });
});

export const acceptInvite = asyncHandler(
  async (req: InviteRequest, res: Response) => {
    const result = await inviteService.acceptInvite(req);
    return res.status(200).json({ result, success: true });
  },
);
