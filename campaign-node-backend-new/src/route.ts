import { Router } from "express";

const router = Router();

import authRoute from './routes/auth.routes';
import inviteRoute from './routes/invite.routes';
import campaignRoute from './routes/campaign.route';
import userRoutes from './routes/user.routes';
import adminRoutes from './routes/admin.routes';



router.use('/admin', adminRoutes);
router.use('/user', userRoutes);
router.use("/auth", authRoute);
router.use("/campaign", campaignRoute);
router.use("/invite", inviteRoute);


export default router;