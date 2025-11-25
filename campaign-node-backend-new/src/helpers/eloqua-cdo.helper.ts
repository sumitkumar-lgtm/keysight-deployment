import config from '../configs/config';
import { eloquaCdoDetails as eloquaCdoDetailsModel } from '../models/eloquaCdo.model';
import axios from 'axios';
import AppError from '../utils/appError.utils';
import { StatusCodes } from 'http-status-codes';

export const createEloquaCampaignWithCDO = async (
	campaign: any,
	reviewer: string,
	configDetails?: any,
	eloquaCampaignId?: string,
	newCampaign?: any
) => {
	try {
		const eloquaCdoField = await eloquaCdoDetailsModel.findOne({}).select("fields customDataObjectId");

		if (!eloquaCdoField) {
			throw new Error("Eloqua CDO configuration not found");
		}
		const cdoDetails: Record<string, string> = {
			"Campaign ReviewBy": reviewer,
			"Campaign CreatedBy": campaign.userId?.email,
			Status: newCampaign.status,
			"Campaign Name": campaign.campaignName,
			"Campaign Id": eloquaCampaignId,
			Tactics: campaign.tacticSubType,
			"Campaign Summary": campaign?.campaignSummary,
			Topics: campaign?.topic,
			"Primary Campaign": campaign?.primaryCampaign,
			Region: campaign?.region,
			Country: campaign?.country,
			"Parent Program Descriptor": campaign?.parentProgramDescriptor,
			"Additional Campaign Descriptor": campaign?.additionalCampaignDescriptor,
			"Offer Type": campaign?.offerType,
			"Program Family": campaign?.programFamily,
			"Product Sub-Type": campaign?.campaignProductSubtype,
			"Offer Sub-Type": campaign?.offerSubType,
			"Product Type": campaign?.campaignProduct,
			"Primary Sales Channel": campaign?.primarySalesChannel,
			"Program Implementation": campaign?.programImplementation,
			"Product": campaign.product,
			Audience: campaign?.audience,
			"Marcom/Implementation Lead": campaign?.marcomLead,
			"MIM User": campaign?.mimUser,
			"Email Group": campaign?.emailGroup,
			"Funnel Type": campaign?.funnelType,
			"Campaign:Services": campaign?.campaignServices,
			"Campaign:Software": campaign?.campaignSoftware,
			"Number of Touches": campaign?.numberOfTouches ?? "",
			"Translation": campaign?.isTranslationRequired ?? "",
			"Language Used": campaign?.languageUsed,
			"Routing Instructions": campaign?.routingInstructions,
			"Planned Start Date": campaign?.plannedStartDate,
			"Event Start Date": campaign?.eventStartDate,
			"Event End Date": campaign?.eventEndDate,
			"Customer Viewable Campaign Name": campaign?.customerViewableCampName,
			"Parent Program": campaign?.parentProgram,
			...(campaign?.webSiteLink && { "Campaign End Date": new Date(campaign?.campaignEndDate) }),
			...(campaign?.webSiteLink && { "Website Link": campaign.webSiteLink }),
			...(campaign?.eventLocation && { "Event Location": campaign.eventLocation }),
			...(campaign?.campaignEloquaId && { "Campaign ID": campaign.campaignEloquaId }),
		};
		const fieldValues = eloquaCdoField?.fields
			.map((field: any) => ({
				id: field.eloquaFieldId,
				value: cdoDetails[field.key],
			}))
			.filter((fv) => fv.value !== undefined);
		console.log('fieldValues12', fieldValues);
		const transformedField = transformFieldValues(fieldValues);
		console.log('dartat', transformedField);
		await axios.post(
			`${config.eloqua_site}/data/customObject/${eloquaCdoField?.customDataObjectId}/instance`,
			{
				fieldValues: transformedField,
			},
			configDetails,
		);
	} catch (err: any) {
		throw new AppError({
			message: err.message,
			customErrorCode: 500,
			httpCode: StatusCodes.INTERNAL_SERVER_ERROR,
		});
	}
};

function transformFieldValues(fieldValues: any[]) {
	return fieldValues
		.map((f) => {
			let value = f.value;

			if (value instanceof Date) {
				value.setUTCHours(12, 0, 0, 0);
				value = Math.floor(value.getTime() / 1000).toString();
			}

			return { ...f, value };
		})
		.filter((f) => f.value !== ""); // Remove fields with empty string values
}
