import { Router } from 'express';
import {
  fetchCampaignMetaDetails,
  updateCampaignMetaField,
} from '../controller/admin.controller';
import { authenticate } from '../middleware/authenticate';
import { authorizeRoles } from '../middleware/authorizeRole';
// import validate from '../middleware/validation.middleware';

const router = Router();

router.get('/fetchCampaignMetaFields', authenticate(), authorizeRoles('admin'), fetchCampaignMetaDetails); 
router.patch("/updateField",authenticate(),authorizeRoles("admin"), updateCampaignMetaField);


export default router;
