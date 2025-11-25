import { emailQueue } from "../queues/email.queue";
import { IUser } from "../interfaces/user.interface";
import { generateTableHtml } from "../helpers/campaign.helper";
import { v4 as uuidv4 } from 'uuid';
// import { ICampaign } from "../interfaces/campaign.interface";
import config from "../configs/config";
import { User as userModel } from '../models/user.model';
// import { logger } from "../shared/logger";
import { formatReadableDateTime, generateCampaignSpreadsheet } from "./campaign.service";
import { eloquaResposeMessage } from "../utils/eloqua.error.utils";


export const sendCampaignStatusMail = async (campaign: any, reviewer: IUser) => {
  const submitter = campaign.userId;
  const tableHtml = generateTableHtml([campaign]);
  const buffer = await generateCampaignSpreadsheet([campaign]);

  const currentDate = new Date();
  const formattedTime = formatReadableDateTime(currentDate);
  const timezone = Intl.DateTimeFormat().resolvedOptions().timeZone;

  const dashboardUrl = `${config.frontendBaseUrl}/#/dashboard-route`;
  const eloquaLink = "https://login.eloqua.com/?ReturnUrl=%2FMain.aspx#my_eloqua"
  const reviewLinkForManager = `${config.frontendBaseUrl}/#/campaign-name-route?parentProgram=${campaign?.parentProgram}&tacticSubType=${campaign?.tacticSubType}`
  const reviewLinkForUser = `${config.frontendBaseUrl}/#/campaign-name-route?parentProgram=${campaign?.parentProgram}&tacticSubType=${campaign?.tacticSubType}`
  const mailDataForManager = {
    email: reviewer.email,
    campaignName: campaign.campaignName,
    managerResponse: campaign.status,
    justification: campaign.reason || '',
    userName: `${submitter.firstName} ${submitter.lastName}`,
    managerName: `${reviewer.firstName} ${reviewer.lastName}`,
    tableHtml,
    currentDate: `${formattedTime} (${timezone})`, //  formatted with timezone
    dashboardUrl,
    eloquaLink,
    reviewLinkForManager,
    rejectionReason: campaign.reason
  };

  const mailDataForUser = {
    email: submitter.email,
    userName: `${submitter.firstName} ${submitter.lastName}`,
    managerName: `${reviewer.firstName} ${reviewer.lastName}`,
    campaignName: campaign.campaignName,
    managerResponse: campaign.status,
    justification: campaign.reason || '',
    tableHtml,
    reviewLinkForUser
  };

  // send email to manager
  const managerCampaignApproval = `Approval Recorded for ${campaign.campaignName}`
  const managerCampaignRejection = `Rejection Recorded for ${campaign.campaignName}`;
  const managerApprovalTemplate = 'manager-response-approval.ejs.html';
  const managerRejectTemplate = 'manager-response-rejection.ejs.html'

  await emailQueue.add('send-email', {
    email: mailDataForManager.email,
    subject: campaign.status == "accepted" ? managerCampaignApproval : managerCampaignRejection,
    HTMLtemplate: campaign.status == "accepted" ? managerApprovalTemplate : managerRejectTemplate,
    data: mailDataForManager,
    attachments: [
      {
        filename: 'Campaign_metadata.xlsx',
        content: buffer,
        contentType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      },
    ]
  });

  const userCampaignApproval = "Your Campaign Request Has Been Approved";
  const userCampaignNotApprove = "Campaign Request Not Approved";
  const userApprovalTemplate = "user-notification-approval.ejs.html";
  const userRejectTemplate = 'user-notification_rejection.ejs.html'

  await emailQueue.add('send-email', {
    email: mailDataForUser.email,
    subject: campaign.status == 'accepted' ? userCampaignApproval : userCampaignNotApprove,
    HTMLtemplate: campaign.status == 'accepted' ? userApprovalTemplate : userRejectTemplate,
    data: mailDataForUser,
    attachments: [
      {
        filename: 'Campaign_metadata.xlsx',
        content: buffer,
        contentType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      },
    ],
  });
};

export const campaignSubmittedRequestMail = async (user: IUser, campaigns: any) => {
  const tableHtml = generateTableHtml(campaigns);
  const buffer = await generateCampaignSpreadsheet(campaigns);
  const emailObject = {
    email: user.email,
    subject: 'Campaign Submission Confirmation',
    HTMLtemplate: 'campaign-confirmation-request.ejs.html',
    submitterName: `${user.firstName} ${user.lastName}`,
    tableHtml,
    attachments: [
      {
        filename: 'Campaign_metadata.xlsx',
        content: buffer,
        contentType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      }
    ],
  };
  await emailQueue.add('send-email', emailObject, {
    jobId: `email-${uuidv4()}`,
    removeOnComplete: true,
    removeOnFail: true,
    attempts: 3,
    backoff: { type: 'exponential', delay: 1000 }, // Better retries
  });
};

export const sendCampaignApprovalMail = async (
  reviewerCampaignDetails: { email: string; campaignDetails: any },
  user: IUser,
  isAdditionalFieldAdded: boolean
) => {
  const buffer = await generateCampaignSpreadsheet(
    isAdditionalFieldAdded ? [reviewerCampaignDetails.campaignDetails] : reviewerCampaignDetails.campaignDetails,
  );
  const tableHtml = generateTableHtml(
    isAdditionalFieldAdded ? [reviewerCampaignDetails.campaignDetails] : reviewerCampaignDetails.campaignDetails,
  );

  const campaign = isAdditionalFieldAdded
    ? reviewerCampaignDetails?.campaignDetails
    : reviewerCampaignDetails?.campaignDetails?.[0];

  const reviewLink = `${config.frontendBaseUrl}/#/campaign-name-route?parentProgram=${campaign?.parentProgram}&tacticSubType=${campaign?.tacticSubType}`;

  const managerName = await userModel.findOne({
    email: reviewerCampaignDetails?.email, isDeleted: false,
    isAccepted: true,
  })
  const emailObject = {
    email: reviewerCampaignDetails.email,
    subject: 'Campaign Approval Request',
    HTMLtemplate: 'approval.ejs.html',
    submitterName: `${user.firstName} ${user.lastName}`,
    managerName: `${managerName?.firstName} ${managerName?.lastName}`,
    reviewLink,
    tableHtml,
    attachments: [
      {
        filename: 'Campaign_metadata.xlsx',
        content: buffer,
        contentType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      },
    ],
  };
  await emailQueue.add('send-email', emailObject, {
    jobId: `email-${uuidv4()}`,
    removeOnComplete: true,
    removeOnFail: true,
    attempts: 3,
    backoff: { type: 'exponential', delay: 1000 }, // Better retries
  });
};

export const sendNewOptionsEmail = async (fieldName: string, newValues: { value: string; displayName: string }[]) => {
  const admins = await userModel.find({
    role: 'admin', isDeleted: false,
    isAccepted: true,
  });
  for (const admin of admins) {
    const emailObject = {
      email: admin.email,
      subject: `New Value Detected in ${fieldName}`,
      HTMLtemplate: "campaign-new-field-sync.ejs.html",
      submitterName: `${admin.firstName} ${admin.lastName}`,
      fieldName,
      newValues,
    };

    await emailQueue.add("send-email", emailObject, {
      jobId: `email-${uuidv4()}`,
      removeOnComplete: true,
      removeOnFail: true,
      attempts: 3,
      backoff: { type: "exponential", delay: 1000 },
    });
  }
};

export const sendEmailWhenSyncFailed = async (errorMessage: any): Promise<void> => {
  const adminDetails = await userModel
    .find({
      role: "admin",
      isDeleted: false,
      isAccepted: true,
    })
    .lean();

  if (!adminDetails.length) {
    return;
  }

  const formattedErrorMessage = eloquaResposeMessage(errorMessage);
  const errorStatus = errorMessage?.response?.status || '';

  const commonPayload = {
    subject: "Server Error Alert: Synchronization Failed",
    errorMessage: formattedErrorMessage,
    errorStatus: errorStatus,
    dashboardLink: `${config.frontendBaseUrl}/#/dashboard-route`,
    loginLink: `${config.frontendBaseUrl}/#/sign-in-route`,
    HTMLtemplate: "sync-failed-notification.ejs.html",
  };

  await Promise.all(
    adminDetails.map(async (user) => {
      const emailPayload = {
        ...commonPayload,
        name: `${user.firstName} ${user.lastName}`,
        email: user.email,
      };

      await emailQueue.add("send-email", emailPayload, {
        jobId: `sync-failed-${uuidv4()}`,
        removeOnComplete: true,
        removeOnFail: true,
        attempts: 3,
        backoff: { type: "exponential", delay: 3000 },
      });

    })
  );
};

