import type { Connection } from "mongoose";
import folderToInsert from '../src/shared/campaignEloquaCampaignfolders.json'

export async function up(connection: Connection): Promise<void> {
  // Insert or update the two specific users
  await connection.collection("eloquacampaignfolders").insertMany(folderToInsert, { ordered: false });
};


export async function down(connection: Connection): Promise<void> {
  const folderIds = folderToInsert.map((folder: any) => folder.folderId);

  await connection
    .collection("eloquacampaignfolders")
    .deleteMany({ folderId: { $in: folderIds } });
}