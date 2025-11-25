const joi = require('joi');

export const uuidValidation = joi.string().guid({
  version: ['uuidv4'],
});

export const string = joi.string().raw().allow('');
export const stringRequired = joi.string().required();
export const number = joi.number().allow('');
export const numberRequired = joi.number().required();
export const boolean = joi.boolean().allow('');
export const booleanRequired = joi.boolean().required();

export const objectRequired = joi.object().required();
export const array = (elementValidation: any) =>
  joi.array().items(elementValidation);
export const enumValidation = (enumValidation: any) =>
  joi.string().valid(...enumValidation);

export const idValidator = joi.object({
  id: stringRequired,
});
export const isB2BValidator = joi.object({
  isBusiness: joi.bool(),
});
export const updateProviderQuery = joi.object({
  isBlacklisted: joi.bool().required(),
});
export const updateProviderParams = joi.object({
  providerId: joi.string(),
});
export const emailRequired = joi
  .string()
  .email({ tlds: { allow: false } })
  .required();

export const emailWithAllowedDomains = (domains: string[]) =>
  joi.string()
    .email({ tlds: { allow: false } })
    .custom((value: any, helpers: any) => {
      const domain = value.split('@')[1];
      if (!domains.includes(domain)) {
        return helpers.error('any.invalid');
      }
      return value;
    })
    .required()
    .messages({
      'string.email': 'Please enter a valid email address',
      'any.invalid': `Only ${domains.join(', ')} email addresses are allowed`,
      'any.required': 'Email is required',
});

export const idValidator2 = joi.object({
  _id: string,
});

export const dateValidation = joi.date().allow('');
export const dateRequiredValidation = dateValidation.required();
export const enumRequiredValidation = (enumValidation: any) =>
  joi
    .string()
    .required()
    .valid(...enumValidation);
export const requiredObjectValidation = (objectValidations: object) =>
  joi.object(objectValidations).required();
export const objectValidation = (objectValidations?: object) =>
  joi.object(objectValidations);

