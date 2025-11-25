import { Router } from "express";
import { authenticate } from "../middleware/authenticate";
import {
  createCampaign,
  updateCampaign,
  // addTacticsToCampaign,
  fetchCampaign,
  fetchCampaignDetails,
  removeCampaign,
  addCampaignField,
  fetchCampaignField,
  fetchCampaignFieldByAdmin,
  getCampaignFieldKey,
  fetchCampaignsByTemplateId,
  exportCampaignCSV,
  insertCampaignfields,
  fetchReviewCampaign,
  reviewCampaign,
  bulkCampaignReview,
  fetchCampaignByFilter,
  addAdditionalField,
  bulkAdditionalField,
  runCdoScript,
  generateDescriptor,
  fetchManagerCampaignByFilter,
  fetchAdminCampaignByFilter,
  exportManagerCampaignCSV,
  exportAdminCampaignCSV,
  editCampaignOnParentProgram,
  fetchCampaignFieldValues,
  addKeyToField,
  updateKeyInField,
  deleteKeyInField,
  addCampaignTemplate,
  fetchCampaignTemplate,
  removeCampaignRegionalTemplate,
  syncEloquaCampaign,
  updateCampaignTemplate,
  fetchParentProgramTactics,
  fetchDuplicateCampaign,
  updateFieldDescription
} from "../controller/compaign.controller";
import {
  createCampaignValidation,
  updateCampaignValidation,
  fetchCampaignValidation,
  fetchCampaignDetailsValidation,
  removeCampaignValidation,
  updateCampaignField,
  fetchCampaignFields,
  exportCampaignsCSV,
  fetchCampaignByFilterValidation,
  additionalFieldSchemaValidation,
  paramAdditionalFieldValidation,
  reviewCampaignValidation,
  bulkReviewCampaignValidation,
  bulkAdditionalFieldalidation,
  getCampaignValidation,
  generateDescriptorValidator,
  editCampaignValidation,
  getCampaignFilterKey,
  fieldNameValidator,
  addNewKeyValidator,
  updateKeyValidator,
  deleteKeyValidator,
  addCampaignTemplateValidator,
  removeCampaignTemplateValidator,
  fetchCampaignTemplateValidator,
  updateCampaignTemplateValidator,
  updateFieldDescriptionValidator,
  fetchParentProgramCampaignValidator,
  fetchDuplicateCampaignValidator
} from "../validations/campaign.validator";


import validate from "../middleware/validation.middleware";
import { authorizeRoles } from "../middleware/authorizeRole";

const router = Router();

// create campaign with status draft means campaign has been created but it still need to be reviewed by the employee;
router.post('/create', authenticate(), validate({b: createCampaignValidation}), createCampaign); 
router.put('/update', authenticate(), authorizeRoles('manager', 'admin'), validate({ b: updateCampaignValidation }), updateCampaign);     // campaign approved or rejected by manager or admin;

// router.put('/add-tactics', authenticate(), validate({ b: addTacticsValidation }), addTacticsToCampaign);    // add tactics and create a new campaign through existing campaign;
router.get('/fetchCampaign', authenticate(),authorizeRoles('manager', 'admin'), validate({ q: fetchCampaignValidation }), fetchCampaign);

router.get('/fetchReviewCampaign', authenticate(), validate({ q: getCampaignValidation }), fetchReviewCampaign);    // fetch campaign which is in draft;
router.put('/reviewCampaign', authenticate(), validate({ b: reviewCampaignValidation }), reviewCampaign);    // review campaign by employee for their created campaign before sending for approval
router.put('/bulkCampaignReview', authenticate(), validate({ q: bulkReviewCampaignValidation }), bulkCampaignReview);  // review campaign by employee for their created campaign before sending for approval

router.patch('/addAdditionalField/:campaignId', authenticate(), validate({ b: additionalFieldSchemaValidation, p: paramAdditionalFieldValidation }), addAdditionalField);    // review campaign by employee for their created campaign before sending for approval
router.patch('/bulkAdditionalField', authenticate(), validate({ b: bulkAdditionalFieldalidation }), bulkAdditionalField);  // review campaign by employee for their created campaign before sending for approval

router.get('/fetchCampaginsByTemplateId', authenticate(), authorizeRoles('admin'), fetchCampaignsByTemplateId);
router.get('/campaignDetails', authenticate(), validate({ q: fetchCampaignDetailsValidation }), fetchCampaignDetails);
router.get('/fetchCampaignByFilter', authenticate(), validate({ q: fetchCampaignByFilterValidation }), fetchCampaignByFilter);
router.get('/fetchManagerCampaignByFilter', authenticate(), authorizeRoles('manager'), validate({ q: fetchCampaignByFilterValidation }), fetchManagerCampaignByFilter);
router.get('/fetchAdminCampaignByFilter', authenticate(), authorizeRoles('admin'), validate({ q: fetchCampaignByFilterValidation }), fetchAdminCampaignByFilter);

router.delete('/removeCampaign', authenticate(), validate({ q: removeCampaignValidation }), removeCampaign);
// router.post('/campaign-name-generation', authenticate, validate({ b: campaignName }), generateCampaignName);
router.put("/updateCampaignField", authenticate(), authorizeRoles("admin"), validate({ q: updateCampaignField }), addCampaignField);
router.get("/fetchCampaignFieldByAdmin", authenticate(), authorizeRoles("admin"), fetchCampaignFieldByAdmin);
router.get("/fetchCampaignField", authenticate(), validate({ q: fetchCampaignFields }), fetchCampaignField);
router.get("/getCampaignFieldKey", authenticate(), validate({ q: getCampaignFilterKey }), getCampaignFieldKey);
router.get('/export-csv', authenticate(), validate({q: exportCampaignsCSV }), exportCampaignCSV); 
router.get('/export-csv-by-manager', authenticate(), authorizeRoles('manager'), validate({q: exportCampaignsCSV }), exportManagerCampaignCSV); 
router.get('/export-csv-by-admin', authenticate(), authorizeRoles('admin'), validate({q: exportCampaignsCSV }), exportAdminCampaignCSV); 

router.get('/insert-campaign-fields', authenticate(), authorizeRoles('admin'), insertCampaignfields); 
router.get("/runCdoScript", authenticate(), authorizeRoles('admin'), runCdoScript);

// Descriptor generator by AI, route
router.post("/generate-descriptor",  authenticate(), validate({ b: generateDescriptorValidator }), generateDescriptor);
router.put("/edit-campaign",  authenticate(), validate({ b: editCampaignValidation }), editCampaignOnParentProgram);
router.get('/campaign-field-key', authenticate(), validate({q: fieldNameValidator}), fetchCampaignFieldValues);
router.post('/add-new-key', authenticate(), authorizeRoles('admin'), validate({ q: fieldNameValidator, b: addNewKeyValidator}), addKeyToField);
router.put('/update-field-key', authenticate(), authorizeRoles('admin'), validate({q: fieldNameValidator, b: updateKeyValidator}), updateKeyInField);
router.put('/update-field-description', authenticate(), authorizeRoles('admin'), validate({q: updateFieldDescriptionValidator }), updateFieldDescription);

router.delete('/delete-field-key', authenticate(), authorizeRoles('admin'), validate({q: fieldNameValidator, b: deleteKeyValidator}), deleteKeyInField);
// router.put('/add-tactic-canvas', authenticate(), authorizeRoles('admin'), validate({ b: addTacticCanvasValidator}), addTacticCanvas);
// router.put('/update-tactic-canvas', authenticate(), authorizeRoles('admin'), validate({ b: updateTacticCanvasValidator}), updateTacticCanvas);
// router.delete('/delete-tactic-canvas', authenticate(), authorizeRoles('admin'), validate({ q: deleteTacticCanvasValidator}), deleteTacticCanvas);
router.post('/addCampaignTemplate', authenticate(), authorizeRoles('admin'), validate({ b: addCampaignTemplateValidator}),  addCampaignTemplate);
router.get('/fetchCampaignRegionalTemplate', authenticate(), authorizeRoles('admin'), validate({ b: fetchCampaignTemplateValidator}), fetchCampaignTemplate);
router.patch('/updateCampaignRegionalTemplate', authenticate(), authorizeRoles('admin'), validate({ b: updateCampaignTemplateValidator}), updateCampaignTemplate);
router.delete('/removeCampaignRegionalTemplate', authenticate(), authorizeRoles('admin'), validate({ q: removeCampaignTemplateValidator}), removeCampaignRegionalTemplate);
router.get('/sync-campaign-details', authenticate(), authorizeRoles('admin'), syncEloquaCampaign);
router.get('/fetch-parent-program', authenticate(), validate({q: fetchParentProgramCampaignValidator}), fetchParentProgramTactics);
router.get('/fetch-duplicate-campaign', authenticate(), validate({q: fetchDuplicateCampaignValidator}), fetchDuplicateCampaign);

export default router;
