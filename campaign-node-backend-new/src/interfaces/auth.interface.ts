import { Request } from 'express';

export type Role = 'employee' | 'manager' | 'admin';

export interface IAuth {
  firstName?: string;
  lastName?: string;
  email: string;
  password: string;
  role: Role;
  isActive?: boolean;
  action?: string;
}

export interface AuthenticatedUser {
  _id: string;
  email: string;
  role: Role;
  action?: string;
}

export interface AuthenticatedRequest extends Omit<Request, 'user'> {
  user?: AuthenticatedUser;
}

export interface InviteRequest extends Request {
  invitedUser?: {
    email: string;
    role?: string;
    action?: string;
  };
}
