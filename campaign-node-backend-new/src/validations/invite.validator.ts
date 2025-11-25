import joi from 'joi';
import {
  stringRequired,
  boolean,
  emailWithAllowedDomains,
} from './validator';
import { allowedDomains } from '../constants/token.type';
import { ROLES } from '../constants/roles';

export const employeeInvitation = joi.object({
  email: emailWithAllowedDomains(allowedDomains),
  firstName: stringRequired,
  lastName: stringRequired,
  role: stringRequired.valid(ROLES.ADMIN, ROLES.MANAGER, ROLES.EMPLOYEE),
  ssoEnabled: boolean,
  regionalTacticsDetails: joi.array().items(
    joi.object({
      region: joi.string(),
      tactic: joi.array().items(joi.string())
    })
  ).optional(),
  isPasswordEnabled: boolean,
  isExportEnabled: boolean
});

export const acceptEmployeeInvitation = joi.object({
  token: stringRequired
});
