import joi from "joi";
import { stringRequired, emailWithAllowedDomains } from "./validator";
import { allowedDomains } from '../constants/token.type';
import { ROLES } from "../constants/roles";

export const userlogin = joi.object({
  email: emailWithAllowedDomains(allowedDomains),
  password: stringRequired,
});

export const userCreatePassword = joi.object({
  email: emailWithAllowedDomains(allowedDomains),
  password: joi
    .string()
    .pattern(/^(?=.*[0-9])(?=.*[a-z])(?=.*[A-Z])(?=.*\W)(?!.* ).{8,16}$/)
    .required()
    .messages({
      "string.pattern.base":
        "Password must be 8-16 characters, include uppercase, lowercase, number, special character, and no spaces.",
    }),
});

export const userMicrosoftLogin = joi.object({
  microsoftIdToken: stringRequired,
});

export const userforgotPassword = joi.object({
  email: emailWithAllowedDomains(allowedDomains),
});

export const userCreated = joi.object({
  email: emailWithAllowedDomains(allowedDomains),
  password: joi
    .string()
    .pattern(/^(?=.*[0-9])(?=.*[a-z])(?=.*[A-Z])(?=.*\W)(?!.* ).{8,16}$/)
    .required()
    .messages({
      "string.pattern.base":
        "Password must be 8-16 characters, include uppercase, lowercase, number, special character, and no spaces.",
    }),
  role: stringRequired.valid(ROLES.ADMIN, ROLES.MANAGER, ROLES.EMPLOYEE),
  firstName: stringRequired,
  lastName: stringRequired,
  regionalTacticsDetails: joi.array().items(), 
});

export const userChangePassword = joi.object({
  password: joi
    .string()
    .pattern(/^(?=.*\d)(?=.*[a-z])(?=.*[A-Z])(?=.*\W)(?!.*\s).{8,16}$/)
    .required()
    .messages({
      'string.pattern.base': 'Password must be 8-16 characters and include uppercase, lowercase, number, special character, and no spaces.',
      'string.empty': 'Password is required.',
    }),

  confirmPassword: joi.string().valid(joi.ref('password')).required().messages({
    'any.only': 'Passwords do not match.',
    'any.required': 'Confirm password is required.',
  }),
});