import ejs from 'ejs';
import fs from 'fs';
import path from 'path';
import { logger } from '../shared/logger';
import axios from 'axios';
import AppError from './appError.utils';
import errorConstants from '../constants/error.constants';
import { getToken } from './token.helper';

const sendEmail = async (mailData: any) => {
  try {
    if (!mailData?.email) return;

    const templatePath = path.resolve("src/templates", mailData.HTMLtemplate);
    const template = fs.readFileSync(templatePath, { encoding: "utf8" });
    const html = ejs.render(template, {
      ...mailData,
      tableContent: mailData.tableHtml || "",
    });

    const accessToken = await getToken();
    if (!accessToken) throw new AppError(errorConstants.TOKEN_REQUIRED);

    // Read logo in base64
    const logoPath = path.join(__dirname, "../assets/logo.png");
    const logoBase64 = fs.readFileSync(logoPath).toString("base64");

    // Convert Nodemailer-style attachments to Graph API format
    const attachments = [
      {
        "@odata.type": "#microsoft.graph.fileAttachment",
        name: "logo.png",
        contentType: "image/png",
        isInline: true,
        contentId: "logo", // must match cid in HTML
        contentBytes: logoBase64,
      },
      ...(mailData.attachments || []).map((att: any) => {
        const base64 =
          att.path && fs.existsSync(att.path)
            ? fs.readFileSync(att.path).toString("base64")
            : Buffer.from(att.content).toString("base64");

        return {
          "@odata.type": "#microsoft.graph.fileAttachment",
          name: att.filename,
          contentType: att.contentType || "application/octet-stream",
          isInline: !!att.cid,
          contentId: att.cid,
          contentBytes: base64,
        };
      }),
    ];
    const response = await axios.post(
      `https://graph.microsoft.com/v1.0/users/${process.env.EMAIL_USER}/sendMail`,
      
      {
        message: {
          subject: mailData.subject,
          body: {
            contentType: "HTML",
            content: html,
          },
          toRecipients: [{ emailAddress: { address: mailData.email } }],
          attachments,
        },
        saveToSentItems: true,
      },
      {
        headers: {
          Authorization: `Bearer ${accessToken}`,
          "Content-Type": "application/json",
        },
      }
    );
    logger.info(`Mail sent successfully: ${response.data}`);
  } catch (err: any) {
    logger.error("Graph sendMail error:", err.response?.data || err.message);
  }
};


export default sendEmail;
