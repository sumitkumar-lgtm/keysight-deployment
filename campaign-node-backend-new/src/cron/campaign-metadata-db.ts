import { campaignAdditionalFieldData, campaignMetaData, displayCampaignMetaDetails } from '../constants/campaign.constant';
import { campaignMetaField as campaignMetaDetailsModel } from '../models/campaignMetadataValues.model';
import { campaigField as campaignFieldModel } from '../models/campaignField.model';
import { logger } from '../shared/logger';
// import connectDB from "../configs/db.config";

export async function insertMetadata() {
  try {
    logger.info(`Metadata fields insert start:`);
    const keys = new Set([...Object.keys(campaignMetaData), ...Object.keys(campaignAdditionalFieldData)]);
    const insertOperations = await Promise.all(
      Array.from(keys).map(async (key) => {
        const fieldDoc = await campaignFieldModel.findOne({ campaignFieldName: key }).exec();
        const isRequiredKey = (fieldDoc?.metadata as { isRequired?: string })?.isRequired;
        const isRequired = typeof isRequiredKey === 'string' ? isRequiredKey.toLowerCase() === 'true' : false;
        const additionalData = campaignAdditionalFieldData[key];
        const hasAdditionalData = !!additionalData;
        const hasMetaData = key in campaignMetaData;
        const updateSet: Record<string, any> = {
          field: key,
          isAdminUsed: hasAdditionalData,
        };

        if (hasMetaData) {
          updateSet.campaignValues = campaignMetaData[key];
          updateSet.displayCampaignValues = displayCampaignMetaDetails[key];
        };

        if (hasAdditionalData) {
          updateSet.isInclude = true
          updateSet.isRequired = additionalData.isRequired ?? isRequired;
          updateSet.fieldType = additionalData.fieldType;
          updateSet.fieldColumn = additionalData.fieldColumn;
          updateSet.useBy = additionalData.use;
          updateSet.isFieldNameUpdatable = !(additionalData.isRequired ?? isRequired);
          updateSet.dependency = additionalData.dependency;
          updateSet.description = (fieldDoc?.metadata as { description: string })?.description;
          updateSet.valuesDependOn = additionalData.valuesDependOn
        };

        return {
          updateOne: {
            filter: { field: updateSet.field },
            update: {
              $set: updateSet,
            },
            upsert: true,
          },
        };
      }),
    );

    const result = await campaignMetaDetailsModel.bulkWrite(insertOperations);
    logger.info(`Metadata inserted/updated. Results: ${result}`);
  } catch (error: any) {
    logger.error(`Error inserting metadata: ${error.message}`);
  }
  // finally {
  //   logger.info("Inserted Metadata Successflly");
  //   await mongoose.disconnect();
  //   process.exit(0);
  // }
}

// insertMetadata();
