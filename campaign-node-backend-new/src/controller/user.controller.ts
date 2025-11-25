import { Request, Response } from 'express';
import { userService } from '../services';
import { asyncHandler } from '../utils/async-handler.utils';
import { StatusCodes } from 'http-status-codes';
import { AuthenticatedRequest } from '../interfaces/auth.interface';

export const createUser = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const userCreated = await userService.createUser(req.body);
  res.status(StatusCodes.CREATED).json({ userCreated, success: true });
});

export const getAllUsers = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const search = req.query.search as string;
  const page = parseInt(req.query.page as string);
  const limit = parseInt(req.query.limit as string) || 20;

  const users = await userService.getAllUsers({ search, page, limit });

  return res.status(StatusCodes.OK).json({
    message: 'Users fetched successfully.',
    success: true,
    ...users,
  });
});

export const getUser = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const user = req.user!;
  const userDetail = await userService.getUser(user._id);
  return res.status(StatusCodes.OK).json({
    success: true,
    message: 'User fetched successfully',
    data: userDetail,
  });
});

export const fetchUser = asyncHandler(async (req: Request, res: Response) => {
  const { userId } = req.params;
  const userDetail = await userService.fetchUser(userId);

  return res.status(StatusCodes.OK).json({
    success: true,
    message: 'User fetched successfully',
    data: userDetail,
  });
});

export const updateUser = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const { userId } = req.params;
  const userRole = req.user?.role;
  const updates = req.body;

  const updatedUser = await userService.updateUser(userId, userRole, updates);

  return res.status(StatusCodes.OK).json({
    message: 'User updated successfully.',
    success: true,
    user: updatedUser,
  });
});

export const userUpdate = asyncHandler(async (req: AuthenticatedRequest, res: Response) => {
  const updates = req.body;
  const user = req.user!;

  const updatedUser = await userService.userUpdate(user._id, updates);

  return res.status(StatusCodes.OK).json({
    message: 'User updated successfully.',
    success: true,
    user: updatedUser,
  });
});

export const deleteUser = asyncHandler(async (req: Request, res: Response) => {
  const userId = req.params.userId;
  await userService.deleteUser(userId);

  return res.status(StatusCodes.OK).json({
    message: 'User deleted successfully.',
    success: true,
  });
});

export const getManagerTacticsList = asyncHandler(async (_req: Request, res: Response) => {
  const getManager = await userService.getManagerTacticsList();
  return res.status(StatusCodes.OK).json({
    getManager,
    success: true,
  });
});

export const exportUsers = asyncHandler(async (_req: AuthenticatedRequest, res: Response): Promise<void> => {
  await userService.exportUsersToCSV(res);
});