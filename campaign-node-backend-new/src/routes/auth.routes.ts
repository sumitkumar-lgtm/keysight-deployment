import { Router } from 'express';
import { 
    login, 
    createPassword, 
    forgotPassword, 
    resetPassword,
    logout,
    refreshToken,
    microsoftLogin
 } from '../controller/auth.controller';
import { authenticate } from '../middleware/authenticate';
import validate from '../middleware/validation.middleware';
import { userChangePassword, userCreatePassword, userforgotPassword, userlogin, userMicrosoftLogin} from '../validations/auth.validator';

const router = Router();

router.post("/login/microsoft", validate({ b: userMicrosoftLogin }), microsoftLogin)
router.post('/login', validate({b: userlogin}), login);
router.post('/logout', authenticate(), logout);
router.put("/refresh-token", refreshToken)
router.post('/forgot-password', validate({b: userforgotPassword}), forgotPassword);
router.post('/reset-password', authenticate('reset-password'), validate({b: userChangePassword}), resetPassword);
router.post('/create-password', authenticate('create-password'), validate({b: userCreatePassword}), createPassword);

// router.post('/create-user', validate({b: userCreated}), createUser);
// router.get('/users', getAllUsers);
// router.put('/users/:userId', updateUser);
// router.delete('/users/:userId', deleteUser);


export default router;