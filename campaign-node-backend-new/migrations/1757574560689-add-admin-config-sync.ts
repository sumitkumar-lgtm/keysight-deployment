import type { Connection } from "mongoose";

export async function up(connection: Connection): Promise<void> {
  await connection.collection("admins").updateMany(
    {},
    { $set: { syncStatus: 'completed', lastTriggeredAt: new Date(), lastSyncAt: new Date()} }   
  );
}

export async function down(connection: Connection): Promise<void> {
    await connection.collection("admins").updateMany(
    {},
    { $set: { syncStatus: 'completed', lastTriggeredAt: new Date(), lastSyncAt: new Date()} }   
  );
}