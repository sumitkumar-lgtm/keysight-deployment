import { Router } from 'express';
import {
  getAllUsers,
  getUser,
  updateUser,
  deleteUser,
  getManagerTacticsList,
  userUpdate,
  fetchUser,
  exportUsers,
} from '../controller/user.controller';
import validate from '../middleware/validation.middleware';
import { authenticate } from '../middleware/authenticate';
import { roleUpdateSchema, userIdParam,  userUpdateSchema } from '../validations/user.validator';
import { authorizeRoles } from '../middleware/authorizeRole';

const router = Router();

router.get('/export-all-users', authenticate(), authorizeRoles('admin'), exportUsers);
router.get('/', authenticate(), authorizeRoles('admin'), getAllUsers);
router.get('/fetchUser', authenticate(), getUser);
router.put('/:userId', authenticate(), authorizeRoles('manager', 'admin'), validate({ p: userIdParam, b: roleUpdateSchema }), updateUser);
router.get('/:userId', authenticate(), authorizeRoles('manager', 'admin'), validate({ p: userIdParam}), fetchUser);
router.put('/', authenticate(), validate({ b: userUpdateSchema }), userUpdate);
router.delete('/:userId', authenticate(), authorizeRoles('manager', 'admin'), validate({ p: userIdParam }), deleteUser);
router.get('/getManagerTacticsList', authenticate(), authorizeRoles('admin'), getManagerTacticsList);

export default router;