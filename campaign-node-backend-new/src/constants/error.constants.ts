import { StatusCodes } from "http-status-codes";

const ROUTE_NOT_FOUND = {
  customErrorCode: 4041,
  message: "API route not found",
  httpCode: StatusCodes.NOT_FOUND,
};

const RESOURCE_NOT_FOUND = {
  customErrorCode: 4041,
  message: "Resource not found",
  httpCode: StatusCodes.NOT_FOUND,
};

const BAD_REQUEST = {
  customErrorCode: 400,
  message: "Bad request",
  httpCode: StatusCodes.BAD_REQUEST,
};

const USER_NOT_FOUND = {
  customErrorCode: 4042,
  message: "User with this email address does not exists.",
  httpCode: StatusCodes.NOT_FOUND,
};

const TOKEN_EXPIRED = {
  message: "token has expired",
  httpCode: StatusCodes.UNAUTHORIZED,
  customErrorCode: 4015,
};

const INVALID_REFRESH_TOKEN = {
  message: "Invalid refresh token",
  httpCode: StatusCodes.UNAUTHORIZED,
  customErrorCode: 4016,
};

const INVALID_EMAIL = {
  message: "Invalid email or password",
  httpCode: StatusCodes.BAD_REQUEST,
  customErrorCode: 400,
};


const PASSWORD_NOT_MATCHED = {
  customErrorCode: 400,
  message: "password not correct",
  httpCode: StatusCodes.BAD_REQUEST,
};

const CONFLICT = {
  customErrorCode: 409,
  message: "Conflict - Resource already exists",
  httpCode: StatusCodes.CONFLICT,
};

const UNPROCESSABLE_RESOURCE = {
  customErrorCode: 422,
  message: "Cannot process the resource",
  httpCode: StatusCodes.UNPROCESSABLE_ENTITY,
};

const INTERNAL_SERVER_ERROR = {
  customErrorCode: 500,
  message: "Something went wrong",
  httpCode: StatusCodes.INTERNAL_SERVER_ERROR,
};

const NOT_AUTHORIZED = {
  message: "User not Authorized",
  httpCode: StatusCodes.UNAUTHORIZED,
  customErrorCode: 401,
};
const AUTH_HEADER_REQUIRED = {
  message: "Authentication Header is required",
  httpCode: StatusCodes.UNAUTHORIZED,
  customErrorCode: 402,
};
const INVALID_OTP = {
  message: "The OTP entered is invalid.",
  httpCode: StatusCodes.UNAUTHORIZED,
  customErrorCode: 4013,
};
const REFRESH_TOKEN_VERFICATION_FAIL = {
  message: "Verification failed",
  httpCode: StatusCodes.UNAUTHORIZED,
  customErrorCode: 4014,
};

export const MANAGER_CREATE_RESTRICTION = {
  message: "Managers can only create users with the employee role.",
  httpCode: StatusCodes.FORBIDDEN,
  customErrorCode: 4031,
};

export const FORBIDDEN_ADMIN_ROLE_UPDATE = {
  message: "Managers are not allowed to update the user with admin role.",
  httpCode: StatusCodes.FORBIDDEN,
  customErrorCode: 4031,
};
// const PAYMENT_PENDING = {
//   message: "Payment is pending",
//   httpCode: StatusCodes.PAYMENT_REQUIRED,
//   customErrorCode: 4015,
// };

// const INVALID_TOKEN = {
//   message: "Invalid token",
//   httpCode: StatusCodes.UNAUTHORIZED,
//   customErrorCode: 4016,
// };

// const RETRY_LIMIT = {
//   message: "Try after 30sec ",
//   httpCode: StatusCodes.TOO_MANY_REQUESTS,
//   customErrorCode: 4017,
// };

// const IVALID_CANCEL = {
//   message: "Invalid cancel request",
//   httpCode: StatusCodes.BAD_REQUEST,
//   customErrorCode: 4018,
// };
const CAMPAIGN_ALREADY_EXISTS = {
  message: "Campaign with this name already exist",
  httpCode: StatusCodes.CONFLICT,
  customErrorCode: 409,
};

export const CAMPAIGN_FIELD_NOT_FOUND = {
  message: "Campaign field not found",
  httpCode: StatusCodes.NOT_FOUND,
  customErrorCode: 4041,
};

export const CAMPAIGN_KEY_NOT_FOUND = {
  message: "Key does not exist in campaignValues",
  httpCode: StatusCodes.NOT_FOUND,
  customErrorCode: 4041,
};

export const ADD_CAMPAIGN_FIELD_VALUE_ERROR = {
  message: "Something went wrong while adding campaign field value",
  httpCode: StatusCodes.INTERNAL_SERVER_ERROR,
  customErrorCode: 5001,
};

export const CAMPAIGN_ID_NOT_EXISTS = {
  message: "campaign from this id does not exist",
  httpCode: StatusCodes.NOT_FOUND,
  customErrorCode: 4041,
};


export const CAMPAIGN_TEMPLATE_EXISTS = {
  message: "campaign template already exist",
  httpCode: StatusCodes.CONFLICT,
  customErrorCode: 409,
};

const INVITATION_ALREADY_ACCEPTED = {
  message: "Invitation already accepted",
  httpCode: StatusCodes.CONFLICT,
  customErrorCode: 409,
};

const SYNC_INPROGRESS = {
  message: 'sync already in progress',
  httpCode: StatusCodes.BAD_REQUEST,
  customErrorCode: 400,
};

const SYNC_TRIGGERED_BEFORE_TEN_MINUTES = {
  message: 'A sync has already been performed in the past 10 minutes.',
  httpCode: StatusCodes.BAD_REQUEST,
  customErrorCode: 400,
};

const INVITATION_INVALID = {
  message: "Invitation invalid",
  httpCode: StatusCodes.BAD_REQUEST,
  customErrorCode: 400,
};

const USER_ALREADY_EXISTS = {
  message: "User with this email address already exists.",
  httpCode: StatusCodes.CONFLICT,
  customErrorCode: 409,
};

const CAMPAIGN_NOT_EXISTS = {
  message: "campaign does not exists",
  httpCode: StatusCodes.NOT_FOUND,
  customErrorCode: 4041,
}


const CAMPAIGN_NOT_EXISTS_REQUEST = {
  message: "campaign does not exists within your request",
  httpCode: StatusCodes.NOT_FOUND,
  customErrorCode: 4041,
}

const CAMPAIGN_ALREADY_APPROVED = {
  message: "campaign already approved",
  httpCode: StatusCodes.BAD_REQUEST,
  customErrorCode: 400,
};

const CAMPAIGN_ALREADY_REJECTED = {
  message: "campaign already rejected",
  httpCode: StatusCodes.BAD_REQUEST,
  customErrorCode: 400,
};

export const TACTIC_REQUIRED_FOR_MANAGER = {
  customErrorCode: 400,
  httpCode: StatusCodes.BAD_REQUEST,
  message: "Tactic field is required and must be an array for manager.",
};

const PATH_NOT_REGISTERED = {
  message: "Path not registered",
  httpCode: StatusCodes.INTERNAL_SERVER_ERROR,
  customErrorCode: 5011,
};
const SECRET_NOT_FOUND = {
  message: "Secret not found on AWS",
  httpCode: StatusCodes.INTERNAL_SERVER_ERROR,
  customErrorCode: 5012,
};

const SECRET_NOT_FOUND_FOR_SERVICE = {
  message: "Secret not found for requested service",
  httpCode: StatusCodes.INTERNAL_SERVER_ERROR,
  customErrorCode: 5012,
};
export const RESPONSE = {
  EMAIL_NOT_EXIST: { error: 'Email does not exist.' },
  INVALID_CREDENTIALS: { error: 'Email/password is incorrect.' },
  INVALID_ROLE: { error: 'INVALID_ROLE', message: 'Role mismatch. Access denied.' },
  PASSWORD_NOT_CREATED: { error: 'Password not created. Please create password first.' },
  PASSWORD_CREATED: { message: 'Password created successfully..' },
  LOGIN_SUCCESS: (role: string) => ({
    message: `Login successful as ${role}`,
  }),
  PASSWORD_RESET_EMAIL_SENT: { message: 'Password reset email sent successfully.' },
};

const SSO_NOT_ENABLED = {
  message: "sso not enabled",
  httpCode: StatusCodes.BAD_REQUEST,
  customErrorCode: 400,
};

const INVALID_TOKEN_TYPE = {
  message: "Invalid Token Type",
  httpCode: StatusCodes.UNAUTHORIZED,
  customErrorCode: 401,
};

const TOKEN_ACTION = {
  message: "Forbidden: Invalid token action",
  httpCode: StatusCodes.FORBIDDEN,
  customErrorCode: 403,
};

const TOKEN_MISSING = {
  message: "Authorization token missing or malformed",
  httpCode: StatusCodes.UNAUTHORIZED,
  customErrorCode: 401,
};

const INVALID_TOKEN = {
  message: "Invalid token",
  httpCode: StatusCodes.UNAUTHORIZED,
  customErrorCode: 4016,
};

const NO_CDO_EXISTED = {
  customErrorCode: 400,
  message: "cdo does not exists",
  httpCode: StatusCodes.BAD_REQUEST,
};

const CREATE_PASSWORD = {
  message: "password not created yet",
  httpCode: StatusCodes.BAD_REQUEST,
  customErrorCode: 400,
};

const CAMPAIGN_LENGTH = {
  message: "Campaign name can't be exceed 80 characters",
  httpCode: StatusCodes.BAD_REQUEST,
  customErrorCode: 400,
};

const CAMAPAIGN_FIELD_VALUE_EXISTS = {
  message: "Campaign Field Value Already Exists",
  httpCode: StatusCodes.BAD_REQUEST,
  customErrorCode: 304,
};

const CAMAPAIGN_FIELD_VALUE_NOT_EXISTS = {
  message: "Campaign Field Value does not Exists",
  httpCode: StatusCodes.BAD_REQUEST,
  customErrorCode: 400,
};

const USER_CANNOT_BE_DELETED = {
  message: "This user cannot be deleted because they have campaigns that are currently in Draft or In-Review status.",
  httpCode: StatusCodes.BAD_REQUEST,
  customErrorCode: 400,
};

const CAMPAIGN_TEMPLATE_NOT_EXISTS = {
  message: "No Campaign Template Exists For this Region & Touches",
  httpCode: StatusCodes.BAD_REQUEST,
  customErrorCode: 400,
};

const TOKEN_REQUIRED = {
  message: "Failed to get access token.",
  httpCode: StatusCodes.UNAUTHORIZED,
  customErrorCode: 401,
};

const CAMPAIGN_NOT_REVIEWED = {
  message: "Campaign yet to be reviewed",
  httpCode: StatusCodes.BAD_REQUEST,
  customErrorCode: 400,
};

export const PASSWORD_ALREADY_CREATED = {
  message: 'Password has already been created.',
  httpCode: StatusCodes.CONFLICT,
  customErrorCode: 409,
};



const errorConstants = {
  ROUTE_NOT_FOUND,
  RESOURCE_NOT_FOUND,
  BAD_REQUEST,
  CONFLICT,
  UNPROCESSABLE_RESOURCE,
  INTERNAL_SERVER_ERROR,
  NOT_AUTHORIZED,
  AUTH_HEADER_REQUIRED,
  PATH_NOT_REGISTERED,
  SECRET_NOT_FOUND,
  SECRET_NOT_FOUND_FOR_SERVICE,
  INVALID_OTP,
  REFRESH_TOKEN_VERFICATION_FAIL,
  RESPONSE,
  CAMPAIGN_ALREADY_EXISTS,
  CAMPAIGN_ID_NOT_EXISTS,
  CAMPAIGN_NOT_EXISTS,
  CAMPAIGN_FIELD_NOT_FOUND,
  CAMPAIGN_KEY_NOT_FOUND,
  ADD_CAMPAIGN_FIELD_VALUE_ERROR,
  CAMPAIGN_TEMPLATE_EXISTS,
  CAMAPAIGN_FIELD_VALUE_EXISTS,
  CAMAPAIGN_FIELD_VALUE_NOT_EXISTS,
  USER_NOT_FOUND,
  PASSWORD_NOT_MATCHED,
  USER_ALREADY_EXISTS,
  INVITATION_ALREADY_ACCEPTED,
  INVITATION_INVALID,
  INVALID_REFRESH_TOKEN,
  TOKEN_EXPIRED,
  TACTIC_REQUIRED_FOR_MANAGER,
  SSO_NOT_ENABLED,
  INVALID_TOKEN_TYPE,
  TOKEN_ACTION,
  TOKEN_MISSING,
  INVALID_TOKEN,
  INVALID_EMAIL,
  CAMPAIGN_ALREADY_APPROVED,
  CAMPAIGN_ALREADY_REJECTED,
  CAMPAIGN_NOT_EXISTS_REQUEST,
  CAMPAIGN_NOT_REVIEWED,
  MANAGER_CREATE_RESTRICTION,
  FORBIDDEN_ADMIN_ROLE_UPDATE,
  USER_CANNOT_BE_DELETED,
  NO_CDO_EXISTED,
  CREATE_PASSWORD,
  CAMPAIGN_LENGTH,
  SYNC_INPROGRESS,
  SYNC_TRIGGERED_BEFORE_TEN_MINUTES,
  CAMPAIGN_TEMPLATE_NOT_EXISTS,
  TOKEN_REQUIRED,
  PASSWORD_ALREADY_CREATED
};

export default errorConstants;
