import joi from 'joi';
import { stringRequired, boolean, string, emailWithAllowedDomains } from './validator';
import { allowedDomains } from '../constants/token.type';
import { ROLES } from '../constants/roles';

export const roleUpdateSchema = joi.object({
  firstName: string,
  lastName: string,
  email: emailWithAllowedDomains(allowedDomains),
  role: string.valid(ROLES.ADMIN, ROLES.MANAGER, ROLES.EMPLOYEE),
  ssoEnabled: boolean,
  isAccepted: boolean,
  regionalTacticsDetails: joi.array().items(
    joi.object({
      region: joi.string(),
      tactic: joi.array().items(joi.string())
    })
  ).optional(),
  isExportEnabled: boolean
});

export const userUpdateSchema = joi.object({
  firstName: string,
  lastName: string,
  isPolicyAccepted: boolean,
});

export const userIdParam = joi.object({
  userId: stringRequired,
});
