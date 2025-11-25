import { Request, Response, NextFunction } from "express";
import jwt from "jsonwebtoken";
import { InviteRequest } from "../interfaces/auth.interface";

export const verifyInviteToken = (allowedAction: string) => {
  return (req: Request, res: Response, next: NextFunction) => {
    const token = req.query.token as string;

    if (!token) {
      return res.status(400).json({ success: false, message: "Missing invite token" });
    }

    try {
      const decoded = jwt.verify(
        token,
        process.env.JWT_SECRET_KEY!,
      ) as InviteRequest["invitedUser"];

      if (allowedAction !== decoded?.action) {
        return res.status(403).json({ success: false, message: 'Forbidden: Invalid token action' });
      };

      (req as InviteRequest).invitedUser = decoded; // Attach decoded info to request
      return next();
    } catch (err) {
      return res
        .status(401)
        .json({ message: "Invalid or expired invite token" });
    }
  };
};
