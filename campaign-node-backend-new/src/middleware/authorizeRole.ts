import { Response, NextFunction } from 'express';
import { AuthenticatedRequest } from '../interfaces/auth.interface'; // Make sure this is the correct path

export const authorizeRoles = (...roles: string[]) => {
  return (req: AuthenticatedRequest, res: Response, next: NextFunction): void => {
    const userRole = req.user?.role;

    if (!userRole || !roles.includes(userRole)) {
      res.status(403).json({ message: 'Forbidden: Insufficient role' });
      return; // ✅ explicitly return here to avoid warning
    }

    return next(); // ✅ return next() for completeness
  };
};
