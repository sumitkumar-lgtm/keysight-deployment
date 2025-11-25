import { Request } from 'express';

export const getUserEmailFromRequest = (req: Request): string => {
  return (req.user as any)?.Email || '';
};