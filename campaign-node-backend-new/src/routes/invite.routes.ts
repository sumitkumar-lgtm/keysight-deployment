import { Router } from 'express';
import { acceptInvite, resendInvite, sendInvite } from '../controller/invite.controller';
import { authenticate } from '../middleware/authenticate';
import { authorizeRoles } from '../middleware/authorizeRole';
import validate from '../middleware/validation.middleware';
import { acceptEmployeeInvitation, employeeInvitation } from '../validations/invite.validator';
import { verifyInviteToken } from '../middleware/invite-token.middleware';

const router = Router();

router.post('/send-invite', authenticate(), authorizeRoles('manager', 'admin'), validate({b: employeeInvitation}), sendInvite);
router.post('/resend-invite', authenticate(), authorizeRoles('manager', 'admin'), validate({b: employeeInvitation}), resendInvite);
router.put('/accept-invite', verifyInviteToken('accept-invite'), validate({q: acceptEmployeeInvitation}), acceptInvite);

export default router;