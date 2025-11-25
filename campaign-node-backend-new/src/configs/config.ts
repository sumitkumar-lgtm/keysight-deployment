import 'dotenv/config';
import Joi from 'joi';

const envVarsSchema = Joi.object()
  .keys({
    NODE_ENV: Joi.string().required(),
    PORT: Joi.number(),
    DB_URI: Joi.string().required().description('Mongo DB url'),
    JWT_SECRET_KEY: Joi.string().required().description('Jwt Secret'),
    EMAIL_USER: Joi.string().required(),
    EMAIL_PASS: Joi.string().required(),
    ELOQUA_SITE: Joi.string().required(),
    ELOQUA_USER: Joi.string().required(),
    ELOQUA_PASS: Joi.string().required(),
    REDIS_HOST: Joi.string().optional(),
    REDIS_PORT: Joi.number().optional(),
    ELOQUA_CDO_NAME: Joi.string().optional(),
    GEMINI_API_KEY: Joi.string().optional(),
    PARENT_FOLDER_ID: Joi.string().optional(),
    CAMPAIGN_PROFILE_PWD: Joi.string().optional(),
    CAMPAIGN_PROFILE_USER: Joi.string().optional(),
    ACCESS_TOKEN_VALUE: Joi.number().required(),
    REFRESH_TOKEN_VALUE: Joi.number().required(),
    ALLOWED_ORIGINS: Joi.string().required()
  })
  .unknown();

const { value: envVars, error } = envVarsSchema.prefs({ errors: { label: 'key' } }).validate(process.env);

if (error) {
  throw new Error(`Config validation error: ${error.message}`);
}

const config = {
  env: envVars.NODE_ENV,
  port: envVars.PORT,
  mongoose: {
    url: envVars.DB_URI,
    // options: {
    //   useCreateIndex: true,
    //   useNewUrlParser: true,
    //   useUnifiedTopology: true,
    // },
  },
  client_id: envVars.MICROSOFT_CLIENT_ID,
  tenant_id: envVars.TENANT_ID,
  jwt_secret_key: envVars.JWT_SECRET,
  issuer: envVars.ISSUER,
  audience: envVars.AUDIENCE,
  eloqua_user: envVars.ELOQUA_USER,
  eloqua_site: envVars.ELOQUA_SITE,
  eloqua_pass: envVars.ELOQUA_PASS,
  redis_host: envVars.REDIS_HOST,
  redis_port: envVars.REDIS_PORT,
  eloqua_cdo_name: envVars.ELOQUA_CDO_NAME,
  geminiApiUrl: 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent',
  geminiApiSecret: envVars.GEMINI_API_KEY,
  frontendBaseUrl: envVars.FRONTEND_BASE_URl,
  parentFolderId: envVars.PARENT_FOLDER_ID,
  campaign_profile_pwd: envVars.CAMPAIGN_PROFILE_PWD,
  campaign_profile_user: envVars.CAMPAIGN_PROFILE_USER,
  accessTokenValue: envVars.ACCESS_TOKEN_VALUE,
  refreshTokenValue: envVars.REFRESH_TOKEN_VALUE,
  allowedOrigin: envVars.ALLOWED_ORIGINS
};

export default config;
