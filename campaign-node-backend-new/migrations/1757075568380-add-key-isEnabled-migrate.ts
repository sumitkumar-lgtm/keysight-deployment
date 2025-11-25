import type { Connection } from "mongoose";

export async function up(connection: Connection): Promise<void> {
  //Update all template (who don’t already have the field)
  await connection.collection("camapignregionaltemplates").updateMany(
    {},
    { $set: { isEnabled: true } }   
  );
}

export async function down(connection: Connection): Promise<void> {
    await connection.collection("camapignregionaltemplates").updateMany(
    {},
    { $set: { isEnabled: false } }   
  );
}