import axios from "axios";
import config from "../configs/config";
import { getEloquaAxiosConfig } from "../utils/eloqua-auth.utils";
import { EloquaFolderResponse } from "../models/eloquaCampaignFolder.model";
import AppError from "../utils/appError.utils";
import { eloquaCampaignFolder as eloquaCampaignFolderModel } from '../models/eloquaCampaignFolder.model';

// export async function createProgramImplementationCampaignFolder() {
//   try {
//     for (const name of campaignMetaData['Program Implementation']) {
//       const configDetails = getEloquaAxiosConfig(config.eloqua_user, config.eloqua_pass);
//       const response = await axios.post(
//         `${config.eloqua_site}/assets/campaign/folder`,
//         {
//           name,
//           folderId: '89163'
//         },
//         configDetails
//       );

//       // // const response = await axios.get(
//       // //   `${config.eloqua_site}/assets/campaign/folder/89156`,
//       // //   configDetails
//       // // );


//       const folderMapperData = campaignFolderMapper(response.data);
//       await eloquaCampaignFolderModel.create(folderMapperData);
//     }
//     return;
//   } catch (error: any) {
//     throw new AppError({
//       message: error.message,
//       customErrorCode: 500,
//       httpCode: error.statusCode || 500
//     });
//   }
// };

export async function createCampaignFolder(name: string, folderId: string) {
  try {
    const configDetails = getEloquaAxiosConfig(config.eloqua_user, config.eloqua_pass);
    const response = await axios.post(
      `${config.eloqua_site}/assets/campaign/folder`,
      {
        name,
        folderId
      },
      configDetails
    );

    const folderMapperData = campaignFolderMapper(response.data);
    return folderMapperData;
  } catch (error: any) {
    throw new AppError({
      message: error.message,
      customErrorCode: 500,
      httpCode: error.statusCode || 500
    });
  }
};

export const fetchEloquaCampaignFolder = async (parentId: string, name: string): Promise<any> => {
  const configDetails = getEloquaAxiosConfig(config.eloqua_user, config.eloqua_pass);

  // Fetch all folders (you can page with &count=1000&offset=0 if there are many)
  const url = `${config.eloqua_site}/assets/campaign/folder/${parentId}/contents`;
  const res = await axios.get(url, configDetails);
  const folderData = res.data.elements;
  if(!folderData.length) {
    return;
  };

  const mappedData = folderData.filter((folder: any) => folder.name === name);

  return campaignFolderMapper(mappedData);
};

export async function getOrCreateCampaignFolder(
  name: string,
  parentId: string,
  type: string
): Promise<string> {
  const existing = await eloquaCampaignFolderModel.findOne({ folderName: name, parentFolderId: parentId }).select("folderId");
  if (existing) {
    return existing.folderId;
  };

  const folderDetail = await fetchEloquaCampaignFolder(parentId, name);
  console.log('folderDetail12', folderDetail);
  if (hasValues(folderDetail) && type === 'parentProgram') {
    await eloquaCampaignFolderModel.create(folderDetail);
    return folderDetail.folderId;
  }

  const createFolderResponse = await createCampaignFolder(name, parentId)

  const newFolderId: string = createFolderResponse.folderId;
  await eloquaCampaignFolderModel.create(createFolderResponse);

  return newFolderId;
};

function hasValues(obj: Record<string, any>): boolean {
  if(!obj){
   return false;
  }
  return Object.values(obj).some(v => v !== undefined && v !== null);
}

export function campaignFolderMapper(eloquaFolderMapper: EloquaFolderResponse) {
  return {
    type: eloquaFolderMapper.type,
    folderId: eloquaFolderMapper.id,
    parentFolderId: eloquaFolderMapper.folderId,
    createdById: eloquaFolderMapper.createdBy,
    createdByName: eloquaFolderMapper.createdByName,
    folderName: eloquaFolderMapper.name,
    updatedById: eloquaFolderMapper.updatedBy,
    updatedByName: eloquaFolderMapper.updatedByName,
    archive: eloquaFolderMapper.archive,
    isSystem: eloquaFolderMapper.isSystem
  }
};