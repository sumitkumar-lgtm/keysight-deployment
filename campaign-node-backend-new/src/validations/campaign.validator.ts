import joi from 'joi';
import { stringRequired, string, number, boolean, dateValidation, numberRequired } from './validator';
import Joi from 'joi';

export const createCampaignValidation = Joi.object({
  fiscalYear: stringRequired,

  tacticsInfo: Joi.array()
    .items(
      Joi.object({
        tacticSubType: stringRequired,
        numberOfTouches: number.integer().min(1).max(10).required(),
        emailGroup: string,
        location: Joi.array()
          .items(
            Joi.object({
              region: stringRequired,
              country: stringRequired,
              isTranslationRequired: boolean,
              languageUsed: string,
            }),
          )
          .min(1)
          .required(),
      }),
    )
    .min(1)
    .required(),

  topic: stringRequired,
  primaryCampaign: stringRequired,
  parentProgramDescriptor: string.max(28),
  programFamily: string,
  programImplementation: string,
  audience: string,
  marcomLead: string,
  mimUser: string,
});

export const additionalFieldSchemaValidation = Joi.object({
  campaignName: stringRequired.max(80),
  product: string,
  offerType: stringRequired,
  campaignProduct: stringRequired,
  offerSubType: string,
  campaignProductSubtype: string,
  primarySalesChannel: stringRequired,
  emailGroup: stringRequired,
  funnelType: stringRequired,
  campaignServices: stringRequired,
  campaignSoftware: stringRequired,
  routingInstructions: string,
  plannedStartDate: dateValidation,
  customerViewableCampName: string,
  webSiteLink: string.uri(),
  eventLocation: string,
  eventStartDate: dateValidation,
  eventEndDate: dateValidation,
  additionalCampaignDescriptor: stringRequired,
  campaignSummary: string,
  campaignEndDate: dateValidation,
});

export const paramAdditionalFieldValidation = Joi.object({
  campaignId: stringRequired,
});

export const bulkAdditionalFieldalidation = Joi.object({
  campaignsInfo: Joi.array()
    .items(
      Joi.object({
        _id: stringRequired,
        campaignName: stringRequired.max(80),
        product: string,
        offerType: stringRequired,
        campaignProduct: stringRequired,
        offerSubType: string,
        campaignProductSubtype: string,
        primarySalesChannel: stringRequired,
        emailGroup: stringRequired,
        funnelType: string,
        campaignServices: stringRequired,
        campaignSoftware: stringRequired,
        routingInstructions: string,
        plannedStartDate: dateValidation,
        customerViewableCampName: string,
        webSiteLink: string.uri(),
        eventLocation: string,
        eventStartDate: dateValidation,
        eventEndDate: dateValidation,
        additionalCampaignDescriptor: stringRequired,
        campaignSummary: string,
        campaignEndDate: dateValidation,
      }),
    )
    .min(1)
    .required(),
});

export const editCampaignValidation = Joi.object({
  fiscalYear: stringRequired,
  oldTacticSubType: string,
  tacticsInfo: Joi.array()
    .items(
      Joi.object({
        tacticSubType: stringRequired,
        numberOfTouches: Joi.number().integer().min(1).max(10).required(),
        emailGroup: string,
        location: Joi.array()
          .items(
            Joi.object({
              region: stringRequired,
              country: stringRequired,
              isTranslationRequired: Joi.boolean().required(),
              languageUsed: string,
            })
          )
          .min(1)
          .required(),
      })
    )
    .min(1)
    .required(),
  topic: string,
  primaryCampaign: string,
  parentProgramDescriptor: string,
  programFamily: string,
  programImplementation: string,
  audience: string,
  marcomLead: string,
  mimUser: string,
  draftId: stringRequired,
  prevTactics: string
});



export const reviewCampaignValidation = Joi.object({
  campaign: Joi.object({
    _id: stringRequired, // if it's a MongoDB ObjectId string
    fiscalYear: stringRequired,
    primaryCampaign: stringRequired,
    topic: stringRequired,
    parentProgramDescriptor: Joi.string().max(28).required(),
    additionalCampaignDescriptor: Joi.string().optional(),

    offerType: stringRequired,
    programFamily: stringRequired,

    campaignProduct: string,
    product: string,
    offerSubType: string,
    campaignProductSubtype: string,
    primarySalesChannel: string,
    programImplementation: stringRequired,

    audience: string,
    marcomLead: string,
    mimUser: stringRequired,

    emailGroup: Joi.string().required(),

    funnelType: stringRequired,
    campaignServices: string,
    campaignSoftware: string,

    numberOfTouches: Joi.number().integer().min(1).max(10).required(),
    campaignSummary: Joi.string().max(1000),

    isTranslationRequired: Joi.boolean().optional(),
    languageUsed: string,

    routingInstructions: Joi.string().max(1000).optional(),

    plannedStartDate: Joi.date().iso(),

    customerViewableCampName: Joi.string().max(200).optional(),
    webSiteLink: Joi.string().uri().optional(),

    eventLocation: string,
    eventStartDate: Joi.date().iso().optional(),
    eventEndDate: Joi.date().iso().optional(),

    location: Joi.object({
      region: stringRequired,
      country: stringRequired,
      isTranslationRequired: boolean.required(),
      languageUsed: string,
    }).required(),

    campaignName: Joi.string().max(255).required(),
    tacticSubType: stringRequired,

    status: Joi.string().valid('draft', 'in-review', 'approved', 'rejected', 'completed').required(),

    draftId: stringRequired,
  }).required(),
});

export const bulkReviewCampaignValidation = Joi.object({
  draftId: stringRequired,
  tacticSubtype: string
});

export const updateCampaignValidation = joi.object({
  status: string,
  _id: string,
  reason: string,
  emailSpecialist: string,
  webinarSpecialist: string,
  campaignEndDate: dateValidation,
  plannedStartDate: dateValidation,
});

export const addTacticsValidation = joi.object({
  tacticSubType: Joi.array().required(),
  camapaignId: string,
});

export const fetchCampaignValidation = joi.object({
  status: joi.string().valid('draft', 'in-review', 'accepted', 'rejected').required(),
  page: joi.number().integer().min(1).optional(),
  limit: joi.number().integer().min(1).optional(),
});

export const fetchCampaignDetailsValidation = joi.object({
  campaignId: string,
});

export const fetchCampaignByFilterValidation = joi.object({
  status: joi.string().valid('draft', 'in-review', 'accepted', 'rejected').optional(),
  startDate: joi.date().optional(),
  endDate: joi.date().optional(),
  parentProgram: joi.string().optional(),
  tacticSubType: joi.string().optional(),
  campaignId: joi.string().optional(),
  page: joi.number().optional(),
  limit: joi.number().optional(),
  searchQuery: joi.string().optional(),
  primaryCampaign: joi.string().optional(),
  regionFilter: joi.string().optional(),
  topic: joi.string().optional(),
  tactic: joi.string().optional(),
  tacticSubTypeFilter: joi.string().optional(),
  countryFilter: joi.string().optional(),
});

export const removeCampaignValidation = joi.object({
  campaignId: string,
});

export const getCampaignValidation = joi.object({
  draftId: stringRequired,
  tacticSubType: string
});

export const campaignName = joi.object({
  fiscalYear: stringRequired,
  primaryCampaign: stringRequired,
  region: stringRequired,
});

export const updateCampaignField = joi.object({
  campaignFields: joi.array().required(),
  campaignTeam: stringRequired,
});

export const fetchCampaignFields = joi.object({
  teamDetail: stringRequired,
});

export const getCampaignFilterKey = joi.object({
  filterQuery: string,
});

export const getCampaignKey = joi.object({
  filter: stringRequired,
});

export const exportCampaignsCSV = joi.object({
  status: joi.string().valid('draft', 'in-review', 'accepted', 'rejected').optional(),
  startDate: joi.date().optional(),
  endDate: joi.date().optional(),
  tacticSubType: joi.string().optional(),
  searchQuery: joi.string().optional(),
  draftId: joi.string().optional(),
  campaignId: joi.string().optional(),
  primaryCampaign: joi.string().optional(),
  parentProgram: joi.string().optional(),
  regionFilter: joi.string().optional(),
  topic: joi.string().optional(),
  tactic: joi.string().optional(),
  tacticSubTypeFilter: joi.string().optional(),
  countryFilter: joi.string().optional(),
});

export const generateDescriptorValidator = joi.object({
  prompt: stringRequired,
  charLimit: numberRequired,
});

export const fieldNameValidator = Joi.object({
  fieldName: stringRequired,
});

export const addNewKeyValidator = Joi.object({
  fieldValue: string,
  backendValue: string,
  dependentField: string,
  displayName: string,
  canvasObj: joi.array().items({
    type: string,
    count: number,
    emailGroup: string
  })
});

export const updateKeyValidator = Joi.object({
  oldFieldValue: string,
  newFieldValue: string,
  backendValue: string,
  dependentField: string,
  displayName: string,
  canvasObj: joi.array().items({
    oldTypeField: string,
    type: string,
    count: number,
    emailGroup: string
  })
});

export const updateFieldDescriptionValidator = Joi.object({
  fieldName: stringRequired,
  description: stringRequired,
});

export const deleteKeyValidator = Joi.
  object({
    fieldValue: string,
    dependentField: string,
    canvasType: string,
    backendValue: string,
    isCanvasOnlyDeleted: boolean
  });

export const addTacticCanvasValidator = Joi.object({
  tacticSubType: stringRequired,
  canvasObj: {
    type: string,
    count: number,
    emailGroup: string
  }
});

export const updateTacticCanvasValidator = Joi.object({
  tacticSubType: stringRequired,
  canvasObj: {
    oldTypeField: string,
    type: string,
    count: number,
    emailGroup: string
  }
});

export const deleteTacticCanvasValidator = Joi.object({
  tacticSubType: stringRequired,
  canvasType: stringRequired,
});

export const addCampaignTemplateValidator = Joi.object({
  onBulk: boolean,
  campaignId: string,
  campaignTemplate: string,
  description: string,
  region: string,
  numberOfTouches: number.min(1).max(10),
  isEnabled: boolean
});

export const removeCampaignTemplateValidator = Joi.object({
  templateId: string,
});

export const fetchCampaignTemplateValidator = Joi.object({
  region: string,
  numberOfTouches: number.min(1).max(10),
});

export const updateCampaignTemplateValidator = Joi.object({
  campaignId: string,
  description: string,
  isEnabled: boolean,
  campaignTemplateId: string,
  campaignTemplate: string,
  region: string,
  numberOfTouches: number.min(1).max(10),
});

export const fetchParentProgramCampaignValidator = Joi.object({
  parentProgram: string
});

export const fetchDuplicateCampaignValidator = Joi.object({
  campaignId: stringRequired
});